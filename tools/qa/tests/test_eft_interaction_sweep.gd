extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 3000
## The interaction sweep (WP-195, D-263): every interactable in every region is used once the way a player does it.
## For each object in the "interactable" group (the coverage map's things), the player is placed about a metre away
## on an open side and looks at it; then
## - aim: the player's interaction ray must find it from some side (else nobody can use it);
## - prompt: its prompt must come up while looked at;
## - use: each of its actions is pressed through the input (not called directly), and something must happen: a
##   screen or dialogue opens, the inventory changes, the object (or its owner: a lift, a store) changes its
##   state, moves, or is used up;
## - after: Escape and Start must close whatever opened, and the game must be back in play.
## Travel exits are aimed at and prompted but not used (they would leave the region). Each object is printed
## ("SWEEP <path>") before it is tried, so an engine error in the log can be matched to it; the report goes to
## /tmp/interaction_sweep/<region>.json and the totals to the log.
## Set aside, not failed: objects on no physics layer (switched off), not shown (an outpost's map before the outpost),
## moved away by an earlier action (a sliding door's pair, a lift cab sent off), or with every action disabled here.
## An object on a layer the ray does not see fails (the survivors were on the player's layer only).
## Regions: SWEEP_REGIONS=taipei,keelung (default: all five). SWEEP_MAX=<n> tries at most n per region;
## SWEEP_ONLY=<path part> tries only matching objects; SWEEP_DEBUG=1 prints each aim try.
## SWEEP_PLANT=1: the self-check. Three objects are broken first (no interaction, the AI layer, sealed in a box);
## they must be the only failures. The full QA runs it on Songshan.

const REGIONS := {
	"taipei": "res://game/world/regions/taipei/taipei_region.tscn",
	"songshan": "res://game/world/regions/songshan/songshan_region.tscn",
	"keelung": "res://game/world/regions/keelung/keelung_region.tscn",
	"tamsui": "res://game/world/regions/tamsui/tamsui_region.tscn",
	"new_taipei": "res://game/world/regions/new_taipei/new_taipei_landing.tscn",
}
const TOWER_FLOORS := ["P:-1", "P:1", "P:2", "P:3", "P:4", "P:5", "T:-1", "T:1", "T:2", "T:3", "T:35", "T:89",
	"T:91", "K:-2", "K:-3"]
## How far from the object the eye stands, and the directions tried (16 around, the nearest open one first).
const REACH := [1.1, 0.7, 1.5, 0.9, 1.3]
## The body's origin is its middle, this far above its feet (until WP-197 the feet's height was used: the eye was at
## the knees, and settled as the engine pushed the body out of the floor).
const BODY := 0.8
const OUT_DIR := "/tmp/interaction_sweep"

var player : PlayerController
var pic : PlayerInteractionComponent
var results := []
var stats := {}
var _start_xf := {}
var _debugging := false   # SWEEP_DEBUG=1 (every object) or a path part (that object only)


func run() -> void:
	# Free roam: the world as a player meets it, its directors running (turning them off in story mode left the
	# world unlike any game: Tamsui's truck fell through the ground without its director). The story's own objects
	# are the mission bots' (WP-197).
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_sweep_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var want := OS.get_environment("SWEEP_REGIONS")
	var cap := int(OS.get_environment("SWEEP_MAX")) if OS.get_environment("SWEEP_MAX") != "" else 100000
	var total := {}
	for id in REGIONS:
		if want != "" and !want.split(",").has(id):
			continue
		var before := _scene_id()
		CogitoSceneManager.start_new_game(REGIONS[id])
		await wait_until(func(): return _scene_id() != before and find_player() != null, 150.0)
		await seconds(4.0)
		var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
		if streamer:
			for k in TOWER_FLOORS:
				if !streamer.forced.has(k):
					streamer.forced.append(k)
			streamer.load_now(TOWER_FLOORS)
			await frames(30)
		player = find_player()
		pic = player.player_interaction_component
		_eye = player.head.global_position.y - player.global_position.y
		_player_parent = player.get_parent()
		results = []
		_region_path = REGIONS[id]
		var things := _things()
		print("SWEEP region %s: %d interactables" % [id, things.size()])
		var n := 0
		var only_path := OS.get_environment("SWEEP_ONLY")
		var paths := things.map(func(x): return get_tree().current_scene.get_path_to(x))
		var planted : Array = _plant(things) if OS.get_environment("SWEEP_PLANT") != "" else []
		_start_pos = {}
		_start_xf = {}
		for x in things:
			_start_pos[String(get_tree().current_scene.get_path_to(x))] = (x as Node3D).global_position
			_start_xf[String(get_tree().current_scene.get_path_to(x))] = (x as Node3D).global_transform
		# Followed by place, not by node path: after a reload a generated name (@Node3D@3825) is another number.
		var keys := things.map(func(x): return _key(x))
		for ki in keys.size():
			var tp = paths[ki]
			if n >= cap:
				break
			if only_path != "" and !String(tp).contains(only_path):
				continue
			if !_sane():
				await _reload()
			var t := _resolve(keys[ki])
			if t == null or !t.is_inside_tree():
				results.append({"path": String(tp), "skipped": "hidden: not found after a reload", "actions": []})
				continue
			n += 1
			await _try(t)
			var last : Dictionary = results[-1]
			if !last.get("aimed", false) and !last.has("skipped") and planted.is_empty():
				# Out of reach mid-sweep: an earlier action may have left something in the way (a door, a box).
				# Once more in a fresh copy of the region; a real fault fails again. What stood there the first time and not the second is named (KI-074).
				var there := _blockers.duplicate()
				_sane_why = "a retry of %s in a fresh region" % last.path
				await _reload()
				var t2 := _resolve(keys[ki])
				if t2:
					results.pop_back()
					await _try(t2)
					results[-1]["retried"] = "out of reach mid-sweep (%s); tried again after a reload" % last.get("why", "")
					var gone := there.keys().filter(func(b): return !_blockers.has(b))
					results[-1]["in_the_way"] = gone.map(func(b): return "%s (%s)" % [b, there[b]])
					print("SWEEP RETRIED %s: aimed %s now; in the way before and not now: %s" % [last.path, results[-1].get("aimed", false), results[-1].in_the_way])
			if !_sane():
				# The interaction left the player seated, in a scene, or elsewhere: note it, reload, go on.
				results[-1]["after"] = "left the player changed (%s); the region was reloaded" % _sane_why
				await _reload()
		var s := {"retried": results.filter(func(x): return x.has("retried")).size(), "things": results.size(), "set_aside": 0, "aimed": 0, "prompted": 0, "responded": 0, "closed": 0, "tried": 0, "failures": []}
		for r in results:
			var aside : bool = String(r.get("skipped", "")).begins_with("hidden") or String(r.get("skipped", "")).begins_with("moved")
			if aside:
				s.set_aside += 1
				continue
			for k in ["aimed", "prompted", "responded", "closed", "tried"]:
				if r.get(k, false):
					s[k] += 1
			var bad : bool = !r.get("aimed", false) or !r.get("prompted", false) or (r.get("tried", false) and (!r.get("responded", false) or !r.get("closed", false)))
			if bad:
				s.failures.append("%s (%s)" % [r.path, r.get("why", "not closed")])
		for k in s:
			if k != "failures":
				total[k] = int(total.get(k, 0)) + s[k]
		if !planted.is_empty():
			# The self-check: each planted fault must be among the failures, and nothing else may fail.
			var caught : Array = planted.filter(func(pp): return s.failures.any(func(fl): return String(fl).begins_with(pp + " ")))
			var extra : Array = s.failures.filter(func(fl): return !planted.any(func(pp): return String(fl).begins_with(pp + " ")))
			print("SWEEP PLANT caught %d of %d planted faults, %d other failures" % [caught.size(), planted.size(), extra.size()])
			check(caught.size() == planted.size() and extra.is_empty(), "the sweep catches every planted fault (%d of %d: no prompt, wrong layer, sealed in) and nothing else" % [caught.size(), planted.size()])
			s.failures = extra
		stats[id] = s
		var f := FileAccess.open(OUT_DIR.path_join(id + ".json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"region": id, "stats": s, "results": results}, "  "))
		f.close()
		print("SWEEP %s: %s" % [id, JSON.stringify(s)])
	CogitoSceneManager.saving_enabled = true
	var lines := []
	var nfail := 0
	for id in stats:
		var st : Dictionary = stats[id]
		nfail += st.failures.size()
		lines.append("%s: %d things (%d set aside), %d failing" % [id, st.things, st.set_aside, st.failures.size()])
		for f2 in st.failures:
			print("SWEEP FAIL ", id, " ", f2)
	print("SWEEP TOTAL ", JSON.stringify(total))
	check(total.get("things", 0) > 0 and nfail == 0,
		"every interactable in the world can be aimed at, shows its prompt, responds when used and lets the game go on (%s)" % "; ".join(lines))

## An object's place: its path under the region, each generated name replaced by its kind and index.
func _key(n: Node) -> String:
	var parts := PackedStringArray()
	var x := n
	var root := get_tree().current_scene
	while x and x != root:
		var nm := String(x.name)
		parts.insert(0, ("#%s#%d" % [x.get_class(), x.get_index()]) if nm.begins_with("@") else nm)
		x = x.get_parent()
	return "/".join(parts)


func _resolve(key: String) -> Node3D:
	var x : Node = get_tree().current_scene
	for part in key.split("/"):
		if x == null:
			return null
		if part.begins_with("#"):
			var i := int(part.get_slice("#", 2))
			x = x.get_child(i) if i < x.get_child_count() and x.get_child(i).get_class() == part.get_slice("#", 1) else null
		else:
			x = x.get_node_or_null(NodePath(part))
	return x as Node3D


## SWEEP_PLANT=1: break three objects the way real bugs did, to prove the sweep notices. One loses its interaction
## (the store shelves' missing component), one goes on the AI layer (the survivors' layer), one is sealed in a box
## (the note under the furniture). Returns their paths.
func _plant(things: Array) -> Array:
	var ok := things.filter(func(x): return x.is_visible_in_tree() and (x as CollisionObject3D).collision_layer != 0)
	var out := []
	if ok.size() < 3:
		return out
	var a : Node3D = ok[0]
	for c in PlayerInteractionComponent.get_interaction_nodes_of(a):
		c.queue_free()
	a.interaction_nodes.clear()
	(ok[1] as CollisionObject3D).collision_layer = 8
	var b : Node3D = ok[2]
	var box := StaticBody3D.new()
	box.collision_layer = 1
	var sh := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4, 4, 4)
	sh.shape = bs
	box.add_child(sh)
	get_tree().current_scene.add_child(box)
	box.global_position = _centre(b)
	for x in [a, ok[1], b]:
		out.append(String(get_tree().current_scene.get_path_to(x)))
	print("SWEEP PLANT ", out)
	return out

## The interactables: bodies in the group, under the region, not the player's own.
func _things() -> Array:
	var out := []
	for n in get_tree().get_nodes_in_group("interactable"):
		if n is CollisionObject3D and n.is_inside_tree() and !player.is_ancestor_of(n) and get_tree().current_scene.is_ancestor_of(n):
			out.append(n)
	out.sort_custom(func(a, b): return String(a.get_path()) < String(b.get_path()))
	return out


func _centre(t: Node3D) -> Vector3:
	var ab := AABB()
	var first := true
	for c in t.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape:
			var cs := c as CollisionShape3D
			var box := AABB(-Vector3.ONE * 0.05, Vector3.ONE * 0.1)
			var sh := cs.shape
			if sh is BoxShape3D:
				box = AABB(-(sh as BoxShape3D).size * 0.5, (sh as BoxShape3D).size)
			elif sh is SphereShape3D:
				var r := (sh as SphereShape3D).radius
				box = AABB(-Vector3.ONE * r, Vector3.ONE * r * 2)
			elif sh is CylinderShape3D or sh is CapsuleShape3D:
				var r2 : float = sh.radius
				var h : float = sh.height
				box = AABB(Vector3(-r2, -h * 0.5, -r2), Vector3(r2 * 2, h, r2 * 2))
			box = cs.global_transform * box
			ab = box if first else ab.merge(box)
			first = false
	return ab.get_center() if !first else t.global_position


## Half the wider side of [param t]'s boxes, on the ground plan.
func _half_width(t: Node3D) -> float:
	var out := 0.0
	for c in t.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			var s := ((c as CollisionShape3D).shape as BoxShape3D).size
			out = maxf(out, maxf(s.x, s.z) * 0.5)
	return out


## Primitive state of an object's script variables (and its components'): what "something happened" compares.
func _vars(o: Object) -> Dictionary:
	var d := {}
	if o == null or !is_instance_valid(o):
		return d
	for p in o.get_property_list():
		if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.type in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME, TYPE_VECTOR3]:
			d[p.name] = o.get(p.name)
	return d


func _snapshot(t: Node3D) -> Dictionary:
	var s := {}
	s["ui"] = bool(player.is_showing_ui)
	s["paused"] = get_tree().paused
	s["dialogue"] = DialogueBox.current(get_tree()) != null
	s["carrying"] = pic.is_carrying
	s["player"] = "%.1f %s %s %s" % [player.head.global_position.y - player.global_position.y, player.visible, player.process_mode, player.get_parent().name]
	var inv := []
	if player.inventory_data:
		for slot in player.inventory_data.inventory_slots:
			if slot and slot.inventory_item:
				inv.append("%s x%d" % [slot.inventory_item.resource_path.get_file(), slot.quantity])
	s["inventory"] = str(inv)
	s["alive"] = is_instance_valid(t) and t.is_inside_tree()
	if s.alive:
		s["xform"] = str(t.global_transform.origin.snapped(Vector3.ONE * 0.01)) + str(t.global_rotation.snapped(Vector3.ONE * 0.01))
		var kids := []
		for c in t.find_children("*", "Node3D", true, false).slice(0, 40):
			kids.append(str((c as Node3D).transform.origin.snapped(Vector3.ONE * 0.01)) + str((c as Node3D).rotation.snapped(Vector3.ONE * 0.01)) + str((c as Node3D).visible))
		s["kids"] = str(kids)
		# A lamp that lights (a lift button) changes its material, not a variable.
		var mats := []
		for m in t.find_children("*", "MeshInstance3D", true, false).slice(0, 20):
			mats.append(str((m as MeshInstance3D).material_override))
		s["mats"] = str(mats)
		s["self"] = str(_vars(t))
		var owners := []
		var p := t.get_parent()
		for i in 3:
			if p == null:
				break
			owners.append(_vars(p))
			p = p.get_parent()
		s["owners"] = str(owners)
		var comps := []
		for c in PlayerInteractionComponent.get_interaction_nodes_of(t):
			comps.append([String(c.interaction_text), bool(c.is_disabled), _vars(c)])
		s["components"] = str(comps)
		if t.has_method("save"):
			var sv = t.save()
			if sv is Dictionary:
				sv.erase("pos_x"); sv.erase("pos_y"); sv.erase("pos_z")
				s["save"] = str(sv)
	s["scene"] = _scene_id()
	return s


func _changed(a: Dictionary, b: Dictionary) -> Array:
	var out := []
	for k in a:
		if b.get(k) != a[k]:
			out.append(k)
	for k in b:
		if !a.has(k):
			out.append(k)
	return out


## Places the player so that its interaction ray hits [param t]; true if it does.
func _aim(t: Node3D) -> bool:
	var dbg := OS.get_environment("SWEEP_DEBUG")
	_debugging = dbg != "" and (dbg == "1" or String(t.get_path()).contains(dbg))
	_blockers = {}
	var c := _centre(t)
	var space := (t as Node3D).get_world_3d().direct_space_state
	var dirs := []
	# Sixteen sides: a spot in a corner (the safehouse's rain collector, between a wall and a cupboard) has only a
	# narrow way in.
	for i in 16:
		var a := TAU * i / 16.0
		dirs.append(Vector3(sin(a), 0, cos(a)))
	# The open side first: the one facing away from the object's own basis back (a door's or a cabinet's front).
	var fwd := t.global_transform.basis.z.normalized()
	dirs.sort_custom(func(x, y): return (x as Vector3).dot(fwd) > (y as Vector3).dot(fwd))
	# A big thing (a caged shelf, a truck to push) is stood beside, not inside: its half width, and an arm's length.
	var reaches := REACH.duplicate()
	var big := _half_width(t)
	if big > 0.8:
		for r in [0.7, 1.0]:
			reaches.append(big + r)
			reaches.append(minf(big, 1.3) + r)
	for reach in reaches:
		for d in dirs:
			var eye : Vector3 = c + (d as Vector3) * reach
			# Stand on what is under the eye spot (a floor within 2.5 m), eye at the player's height.
			var q := PhysicsRayQueryParameters3D.create(eye + Vector3(0, 0.6, 0), eye + Vector3(0, -2.5, 0))
			q.exclude = [player.get_rid(), (t as CollisionObject3D).get_rid()]
			var hit := space.intersect_ray(q)
			var feet : Vector3 = hit.position if !hit.is_empty() else eye - Vector3(0, 1.0, 0)
			# Only where a player fits: a spot inside a car or a wall is no place to stand (a player put inside the
			# Tamsui truck shoved it through the ground).
			if !_fits(space, feet + Vector3(0, 0.05, 0)):
				continue
			# Standing up first: a low car or shelf left the player crouched (its head lerps back slowly), and a
			# crouched eye at the floor sees only thresholds. A spot with something overhead crouches it again.
			player.is_crouching = false
			player.head.position.y = 0.0
			place_player(player, feet + Vector3(0, BODY + 0.02, 0), c)
			await get_tree().physics_frame
			await get_tree().physics_frame
			place_player(player, feet + Vector3(0, BODY + 0.02, 0), c)
			_look(c)
			await get_tree().physics_frame
			_look(c)
			pic.interaction_raycast.force_raycast_update()
			if pic.interaction_raycast.is_colliding() and pic.interaction_raycast.get_collider() == t:
				# Still on it once the player has settled (under something low the player crouches, and the eye sinks).
				var last := INF
				for i in 60:
					await get_tree().physics_frame
					if i > 3 and absf(player.head.position.y - last) < 0.0005:
						break
					last = player.head.position.y
				_look(c)
				await get_tree().physics_frame
				pic.interaction_raycast.force_raycast_update()
				if pic.interaction_raycast.is_colliding() and pic.interaction_raycast.get_collider() == t:
					return true
			var other = pic.interaction_raycast.get_collider() if pic.interaction_raycast.is_colliding() else null
			if _debugging:
				var dq := PhysicsRayQueryParameters3D.create(pic.interaction_raycast.global_position, pic.interaction_raycast.to_global(pic.interaction_raycast.target_position))
				dq.collision_mask = pic.interaction_raycast.collision_mask
				dq.exclude = [player.get_rid()]
				var dh := space.intersect_ray(dq)
				var pst : Transform3D = PhysicsServer3D.body_get_state((t as CollisionObject3D).get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM)
				print("SWEEP aim direct ray hits %s; target layer %d visible %s physics at %s parent layer %s stowed %s" % [dh.get("collider"), (t as CollisionObject3D).collision_layer, t.is_visible_in_tree(), pst.origin, t.get_parent().get("collision_layer"), t.get_parent().get("stowed")])
				print("SWEEP aim try reach %.1f dir %s eye %s pitch %.1f raydir %s target %s hit %s at %s" % [reach, d, player.head.global_position, rad_to_deg(player.head.rotation.x), (pic.interaction_raycast.global_transform.basis * pic.interaction_raycast.target_position).normalized(), c, other.name if other else "-", pic.interaction_raycast.get_collision_point() if other else Vector3.ZERO])
			if other and other != t:
				_blocks(other, "before the ray")
			_last_miss = "ray hit %s at reach %.1f (ray %.1f m)" % [String(other.name) if other else "nothing", reach, pic.interaction_raycast.target_position.length()]
	return false


var _blockers := {}      # what kept the player from the object last aimed at: place -> how


func _blocks(what: Object, how: String) -> void:
	if what is Node3D and (what as Node3D).is_inside_tree():
		_blockers["%s at %s" % [get_tree().current_scene.get_path_to(what), (what as Node3D).global_position.snapped(Vector3.ONE * 0.1)]] = how


var _last_miss := ""
var _region_path := ""
var _sane_why := ""
var _eye := 0.7
var _player_parent : Node = null
var _start_pos := {}


func _in_group_up(n: Node, g: StringName) -> bool:
	var p := n
	for i in 5:
		if p == null:
			return false
		if p.is_in_group(g):
			return true
		p = p.get_parent()
	return false


func _sane() -> bool:
	_sane_why = ""
	if !is_instance_valid(player) or !player.is_inside_tree():
		_sane_why = "no player"
	elif get_viewport().get_camera_3d() == null or !player.is_ancestor_of(get_viewport().get_camera_3d()):
		_sane_why = "the camera is not the player's (a cut-scene, a seat)"
	elif player.has_meta(&"in_vehicle"):
		_sane_why = "still in a car"
	elif player.get_parent() != _player_parent:
		_sane_why = "the player was moved under %s" % player.get_parent().name
	elif !player.visible or get_tree().paused or bool(player.is_showing_ui):
		_sane_why = "hidden, paused or behind a screen"
	elif get_tree().current_scene == null or get_tree().current_scene.scene_file_path != _region_path:
		_sane_why = "another scene (%s)" % (get_tree().current_scene.scene_file_path if get_tree().current_scene else "none")
	return _sane_why == ""


func _reload() -> void:
	print("SWEEP reload: ", _sane_why)
	var before := _scene_id()
	CogitoSceneManager.start_new_game(_region_path)
	await wait_until(func(): return _scene_id() != before and find_player() != null, 150.0)
	await seconds(3.0)
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
	if streamer:
		for k in TOWER_FLOORS:
			if !streamer.forced.has(k):
				streamer.forced.append(k)
		streamer.load_now(TOWER_FLOORS)
		await frames(30)
	player = find_player()
	pic = player.player_interaction_component
	_player_parent = player.get_parent()


## Points the interaction ray itself at [param target] (yaw on the body, pitch on the head), measured from the ray's
## own origin (the camera sits on the eyes, away from the head's pivot).
func _look(target: Vector3) -> void:
	player.neck.rotation = Vector3.ZERO
	for i in 3:
		var o := pic.interaction_raycast.global_position
		var flat := Vector3(target.x, player.global_position.y, target.z)
		if flat.distance_to(player.global_position) > 0.01:
			player.look_at(flat, Vector3.UP)
		var to := target - o
		player.head.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())


## Whether the player's standing shape fits at [param feet] (nothing solid overlapping it).
func _fits(space: PhysicsDirectSpaceState3D, feet: Vector3) -> bool:
	var cs : CollisionShape3D = player.standing_collision_shape
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cs.shape
	var half := 0.9
	if cs.shape is BoxShape3D:
		half = (cs.shape as BoxShape3D).size.y * 0.5
	elif cs.shape is CapsuleShape3D:
		half = (cs.shape as CapsuleShape3D).height * 0.5
	# The body's origin is its middle: the shape stands on the feet, a little clear of the floor.
	q.transform = Transform3D(Basis(), feet + Vector3(0, half + 0.08, 0) + Vector3(cs.position.x, 0, cs.position.z))
	q.collision_mask = 1
	q.exclude = [player.get_rid()]
	q.margin = -0.02
	var hits := space.intersect_shape(q, 4)
	for h in hits:
		_blocks(h.collider, "where one would stand")
	if !hits.is_empty() and _debugging:
		print("SWEEP fits no at %s: %s" % [feet, hits.map(func(h): return str(h.collider.get_path()) if h.collider else "?")])
	return hits.is_empty()


func _close_all() -> bool:
	if pic.is_carrying:
		pic.stop_carrying()
	# (KI-074: "in_vehicle" is a note on the player, not a property: the sweep never got out of a car, and whatever came next was out of reach until a reload)
	if player.has_meta(&"in_vehicle"):
		var car = player.get_meta(&"in_vehicle")
		if is_instance_valid(car) and car.has_method("exit"):
			car.exit()
			for i in 6:
				await get_tree().physics_frame
	for i in 6:
		if !bool(player.is_showing_ui) and !get_tree().paused and DialogueBox.current(get_tree()) == null:
			return true
		var dlg := DialogueBox.current(get_tree())
		if dlg and dlg.get("dialogue") and i >= 2:
			dlg.dialogue.end()
		for down in [true, false]:
			var k := InputEventKey.new()
			k.keycode = KEY_ESCAPE
			k.physical_keycode = KEY_ESCAPE
			k.pressed = down
			Input.parse_input_event(k)
			send(k)
			await frames(2)
		await frames(8)
	return !bool(player.is_showing_ui) and !get_tree().paused and DialogueBox.current(get_tree()) == null


func _try(t: Node3D) -> void:
	var path := String(get_tree().current_scene.get_path_to(t))
	print("SWEEP ", path)
	var r := {"path": path, "class": t.get_script().resource_path.get_file() if t.get_script() else t.get_class(),
		"position": str(t.global_position.snapped(Vector3.ONE * 0.1)), "actions": []}
	var comps := PlayerInteractionComponent.get_interaction_nodes_of(t)
	r["prompts"] = comps.map(func(c): return String(c.interaction_text))
	var layer := (t as CollisionObject3D).collision_layer
	if layer == 0:
		r["skipped"] = "hidden: on no physics layer (switched off, or its action moved to another object)"
		results.append(r)
		return
	if (layer & pic.interaction_raycast.collision_mask) == 0:
		# On a layer, but not one the ray sees: the player can never use it (the survivors were on layer 3 only).
		r["aimed"] = false
		r["why"] = "on layer bits %d, none of which the interaction ray (mask %d) sees" % [layer, pic.interaction_raycast.collision_mask]
		results.append(r)
		return
	if !t.is_visible_in_tree():
		# Taipei 101's lifts and floors show only with the player near or inside: go there first and look again.
		await _aim(t)
		await frames(10)
	if !t.is_visible_in_tree():
		# Not shown yet (an outpost's map before the outpost is set up, a stowed car's boot): nothing to use.
		r["skipped"] = "hidden: not in the world yet"
		results.append(r)
		return
	var home := player.global_position
	r["aimed"] = await _aim(t)
	if !r.aimed:
		r["why"] = "the interaction ray finds it from no side (0.7 to 1.5 m, 16 directions); last: " + _last_miss
		var p0 : Vector3 = _start_pos.get(path, t.global_position)
		if p0.distance_to(t.global_position) > 0.2:
			r["skipped"] = "moved since the start by an earlier action (a sliding door opened with its pair): not counted"
		results.append(r)
		return
	# The prompt: the component list the player's HUD gets when it looks at the object.
	var got := [false]
	var on_detect := func(_nodes): got[0] = true
	pic.interactive_object_detected.connect(on_detect)
	pic.interactive_object_exit()
	pic.object_detected = false
	for i in 4:
		await frames(1)
	pic.interactive_object_detected.disconnect(on_detect)
	# The HUD lists each component's text while the object is looked at: a prompt needs a component with a text.
	r["prompted"] = !comps.is_empty() and comps.any(func(c): return String(c.interaction_text).strip_edges() != "")
	r["detected"] = got[0]
	if comps.is_empty():
		r["why"] = "in the interactable group with no interaction on it: no prompt, nothing to press"
		results.append(r)
		return
	if t is TravelExit or t.get_parent() is TravelExit or path.contains("Exit") or _in_group_up(t, &"route_departure"):
		r["skipped"] = "a travel exit or a departure (the plane, the boat): aimed and prompted, not used"
		r["responded"] = false
		results.append(r)
		return
	r["tried"] = true
	var responded := false
	var acts := []
	for c in comps:
		if c.is_disabled or acts.has(c.input_map_action):
			continue
		acts.append(c.input_map_action)
	if acts.is_empty():
		r["why"] = "every interaction on it is disabled"
		r["skipped"] = "hidden: every interaction on it is off here (shown in the story)"
	for a in acts:
		if !is_instance_valid(t) or !t.is_inside_tree():
			break
		await _aim(t)
		var s0 := _snapshot(t)
		var hints := []
		var on_hint := func(_icon, text): hints.append(String(text))
		pic.hint_prompt.connect(on_hint)
		press(a)
		await frames(2)
		release(a)
		await seconds(0.7)
		# A timed action (a container's search) runs to its end first: the inventory opens when it is done.
		if is_instance_valid(t) and t.get("is_searching") == true:
			await wait_until(func(): return !is_instance_valid(t) or t.get("is_searching") != true, 8.0)
			await frames(10)
			r["searched"] = is_instance_valid(t) and t.get("searched") == true
		pic.hint_prompt.disconnect(on_hint)
		var s1 := _snapshot(t) if is_instance_valid(t) else {"alive": false}
		var ch := _changed(s0, s1)
		if OS.get_environment("SWEEP_DEBUG") != "" and ch.has("player"):
			print("SWEEP player before ", s0.player, " after ", s1.player)
		if !hints.is_empty():
			ch.append("hint: " + hints[0])   # a message ("locked", "not yet") is a response
		var talk := get_tree().get_first_node_in_group(&"story_sequence") as StorySequence
		if talk and !talk.played.is_empty():
			ch.append("said: " + talk.played[-1])   # somebody answers (WP-211: their words are spoken, not a message)
			talk.stop()
		r.actions.append({"action": a, "changed": ch})
		if !ch.is_empty():
			responded = true
		var closed := await _close_all()
		r["closed"] = closed and r.get("closed", true)
		if s1.get("scene", s0.scene) != s0.scene:
			break
	if acts.is_empty():
		r["closed"] = true
	r["responded"] = responded
	if !responded and r.get("why", "") == "":
		r["why"] = "pressed; nothing changed (no screen, no inventory change, no state change on it or its owners)"
	if is_instance_valid(player) and player.is_inside_tree():
		player.global_position = home
	# A carried box is dropped wherever the player stood: put it back, so it does not block the next object's
	# approach (the safehouse's rain collector failed after a box was left beside it).
	if t is RigidBody3D and is_instance_valid(t) and _start_xf.has(path):
		(t as RigidBody3D).linear_velocity = Vector3.ZERO
		(t as RigidBody3D).angular_velocity = Vector3.ZERO
		t.global_transform = _start_xf[path]
	results.append(r)
