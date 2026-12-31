extends Node
## WP-193 stage 3: the turntable. Every character variant (Zhen's body, the infected variants, the survivors and
## NPCs, the human enemies, every catalog character), every weapon and held-item model and every vehicle, each alone
## on a neutral floor under a three-point light: 8 angles round it, close-ups (a character's head and hands; a
## weapon's grip and tip; a vehicle's front wheel and nose) and, for characters, its walk, run and attack clips at
## three times each. One contact sheet per kind (a row per subject), one sheet per subject, and a manifest with
## each subject's size, placeholder state and missing clips (what a lineup by eye misses: a model 3 m tall, floating
## or sunk, or the magenta placeholder).
##   godot --path . --resolution 480x480 res://tools/qa/visual/turntable.tscn -- <out_dir> [--tile 480]
##       [--kinds characters,weapons,vehicles] [--only <id substring>] [--no-poses]
## Writes <out_dir>/<kind>/<subject>/<view>.jpg and sheet.jpg (that subject's views), <out_dir>/turntable_<kind>.jpg
## (a row per subject, listed in turntable_<kind>.txt) and manifest.json (sizes, flags, views).

const ANGLES := 8
const POSE_CLIPS := [&"walk", &"run", &"attack_1"]
const POSE_TIMES := [0.2, 0.45, 0.7]   # share of the clip's length

var out := "/tmp/visual_stage3/turntable"
var tile := 480
var kinds := ["characters", "weapons", "vehicles"]
var only := ""
var poses := true
var cam : Camera3D
var label : Label
var manifest := {"subjects": [], "kinds": {}}
var rows := {}   # kind -> Array of [subject, Array[Image]]
var current : Node   # the subject on the turntable


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _args() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		var s : String = a[i]
		match s:
			"--tile": tile = int(a[i + 1]); i += 1
			"--kinds": kinds = Array(a[i + 1].split(",")); i += 1
			"--only": only = a[i + 1]; i += 1
			"--no-poses": poses = false
			_:
				if !s.begins_with("--"):
					out = s
		i += 1


## The stage: a grey floor, a backdrop colour, a key (shadows), a fill and a rim light, and soft ambient.
func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.36, 0.38, 0.41)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.77, 0.8)
	e.ambient_light_energy = 0.3
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.3, 0.3, 0.31)
	fm.roughness = 0.9
	pm.material = fm
	floor.mesh = pm
	add_child(floor)
	for l in [[Vector3(-40, 35, 0), 0.95, true, Color(1.0, 0.97, 0.92)], [Vector3(-20, -60, 0), 0.45, false, Color(0.85, 0.9, 1.0)],
			[Vector3(-25, 165, 0), 0.8, false, Color(1, 1, 1)]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0]
		d.light_energy = l[1]
		d.shadow_enabled = l[2]
		d.light_color = l[3]
		d.directional_shadow_max_distance = 30.0
		add_child(d)
	cam = Camera3D.new()
	cam.fov = 35.0
	cam.near = 0.02
	add_child(cam)
	cam.make_current()
	var cl := CanvasLayer.new()
	cl.layer = 50
	add_child(cl)
	label = Label.new()
	label.position = Vector2(6, 4)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 4)
	cl.add_child(label)


func _run() -> void:
	_args()
	DirAccess.make_dir_recursive_absolute(out)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(tile, tile)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	_stage()
	await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	for kind in kinds:
		rows[kind] = []
		for s in _subjects(kind):
			if only != "" and !String(s.id).contains(only):
				continue
			await _subject(kind, s)
		_kind_sheet(kind)
	var f := FileAccess.open(out.path_join("manifest.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(manifest, "  "))
	f = null
	var flagged := 0
	for s in manifest.subjects:
		if !(s.flags as Array).is_empty():
			flagged += 1
	print("TURNTABLE %d subjects (%d flagged) in %.0f s -> %s" % [manifest.subjects.size(), flagged, (Time.get_ticks_msec() - t0) / 1000.0, out])
	get_tree().quit()


## [id, how it is made] per kind. Characters: the game's own scenes first (as play puts them in the world), then
## every catalog character as the bare model.
func _subjects(kind: String) -> Array:
	var v := []
	match kind:
		"characters":
			v.append({"id": "player_zhen_body", "make": "player"})
			v.append({"id": "infected_walker", "make": "infected", "settings": "res://game/characters/infected/walker.tres"})
			for f in DirAccess.get_files_at("res://game/characters/infected/variants"):
				if f.ends_with(".tres"):
					v.append({"id": "infected_" + f.get_basename(), "make": "infected", "settings": "res://game/characters/infected/variants/" + f})
			v.append({"id": "survivor_npc", "make": "scene", "path": "res://game/characters/survivor/survivor.tscn"})
			v.append({"id": "penglai_guard", "make": "scene", "path": "res://game/characters/penglai/penglai_guard.tscn"})
			v.append({"id": "humanoid_npc", "make": "scene", "path": "res://game/characters/humanoid/humanoid_npc.tscn"})
			for id in _catalog("character"):
				v.append({"id": id, "make": "humanoid", "catalog": id})
		"weapons":
			for id in _catalog("weapon"):
				v.append({"id": id, "make": "catalog", "catalog": id, "scene": "res://game/assets/weapon_visual.tscn"})
			for id in _catalog("arms"):
				v.append({"id": id, "make": "catalog", "catalog": id, "scene": "res://game/assets/fp_arms_visual.tscn"})
			for f in DirAccess.get_files_at("res://modules/wieldables/pickups"):
				if f.ends_with(".tscn"):
					v.append({"id": "pickup." + f.get_basename(), "make": "scene", "path": "res://modules/wieldables/pickups/" + f})
		"vehicles":
			for k in ["sedan", "delivery", "scooter"]:
				v.append({"id": "drivable." + k, "make": "car", "body": k})
			for f in DirAccess.get_files_at(VehicleModels.DIR):
				if f.ends_with(".gltf") and !f.begins_with("wheel"):
					v.append({"id": "vehicle." + f.get_basename(), "make": "vehicle", "model": f.get_basename()})
	return v


func _catalog(kind: String) -> Array:
	var ids := []
	for k in AssetCatalog.shared().entries:
		if String(AssetCatalog.shared().entries[k].get("kind", "")) == kind:
			ids.append(k)
	ids.sort()
	return ids


## Builds the subject under a holder at the origin. Returns [holder, the HumanoidVisual if any, source].
func _make(s: Dictionary) -> Array:
	var holder := Node3D.new()
	holder.name = "Subject"
	add_child(holder)
	var hv : HumanoidVisual = null
	var src := ""
	match s.make:
		"player":
			src = "res://game/player/eft_player.tscn"
			var p := (load(src) as PackedScene).instantiate() as CharacterBody3D
			holder.add_child(p)
			p.global_position = Vector3(0, 0.82, 0)
			for i in 6:
				await get_tree().process_frame
			for hud in get_tree().root.find_children("Player_HUD", "", true, false):
				(hud as CanvasItem).visible = false
			p.set_physics_process(false)
			var cc := p.get_node_or_null("CameraController")
			if cc and cc.has_method("set_mode"):
				cc.set_mode(PlayerCameraController.CameraMode.THIRD_PERSON)
			cam.make_current()
			var body = p.get("body")
			hv = body.visual if body else null
		"infected":
			src = "res://game/characters/infected/infected.tscn"
			var inf := (load(src) as PackedScene).instantiate()
			inf.settings = load(s.settings)
			holder.add_child(inf)
			inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
			inf.perception.set_active(false)
			src += " + " + String(s.settings)
		"scene":
			src = s.path
			var n := (load(src) as PackedScene).instantiate()
			if n is RigidBody3D:
				(n as RigidBody3D).freeze = true
			holder.add_child(n)
			var sm := n.get_node_or_null("StateMachine")
			if sm:
				sm.process_mode = Node.PROCESS_MODE_DISABLED
		"humanoid":
			src = String(AssetCatalog.entry(s.catalog).get("path", ""))
			hv = (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
			hv.catalog_id = s.catalog
			holder.add_child(hv)
		"catalog":
			src = String(AssetCatalog.entry(s.catalog).get("path", ""))
			var w := (load(s.scene) as PackedScene).instantiate() as Node3D
			w.set("catalog_id", StringName(s.catalog))
			holder.add_child(w)
		"car":
			src = "DrivableCar body_kind " + String(s.body)
			var car := DrivableCar.new()
			car.body_kind = StringName(s.body)
			car.freeze = true
			holder.add_child(car)
		"vehicle":
			src = VehicleModels.DIR + String(s.model) + ".gltf"
			var mi := MeshInstance3D.new()
			mi.mesh = VehicleModels.mesh(String(s.model))
			holder.add_child(mi)
	for i in 8:
		await get_tree().process_frame
	if hv == null:
		var f := holder.find_children("*", "HumanoidVisual", true, false)
		hv = f[0] if !f.is_empty() else null
	# A game scene stands where its body's origin is (physics puts it on the ground in play): put the model's own
	# origin (its feet) on the floor, so the checks below measure the model against its wrapper.
	if hv and s.make != "humanoid":
		holder.global_position.y -= hv.global_position.y
	# Hold still: AI, physics and animation stop; poses are set by seeking.
	for c in holder.get_children():
		c.process_mode = Node.PROCESS_MODE_DISABLED
	return [holder, hv, src]


## World AABB of what is drawn (visible geometry under [param n]).
func _aabb(n: Node) -> AABB:
	var box := AABB()
	var first := true
	for g in n.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		if !gi.is_visible_in_tree():
			continue
		var b := gi.global_transform * gi.get_aabb()
		if b.size.length() > 60.0:
			continue
		box = b if first else box.merge(b)
		first = false
	return box


## Where a socket's bone is now (from the skeleton's pose: the sockets' followers do not move while processing
## is off), or null.
func _bone_point(hv: HumanoidVisual, socket: String):
	var sk := hv.skeleton()
	var bone := String((hv.entry().get("sockets", {}) as Dictionary).get(socket, ""))
	if sk == null or bone == "":
		return null
	var i := sk.find_bone(bone)
	if i < 0:
		return null
	var p := sk.global_transform * sk.get_bone_global_pose(i).origin
	# The catalog maps the hands to the lower arms: the hand is past the bone's end, toward its child.
	if socket.begins_with("hand"):
		var kids := sk.get_bone_children(i)
		if !kids.is_empty():
			p = sk.global_transform * sk.get_bone_global_pose(kids[0]).origin
	return p


func _placeholder(n: Node) -> bool:
	for c in n.find_children("*", "", true, false):
		if c.has_meta(AssetCatalog.PLACEHOLDER_META):
			return true
	for c in n.find_children("*", "CatalogVisual", true, false):
		if (c as CatalogVisual).is_placeholder:
			return true
	return false


## Props carried on bones (BoneFollow, WP-175) follow in _process, which is off on the turntable: moved here.
func _sync_bones() -> void:
	if current == null:
		return
	for n in current.find_children("*", "", true, false):
		if n.has_method("update") and "followers" in n:
			n.call("update")


func _shot(text: String) -> Image:
	_sync_bones()
	label.text = text
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


## Camera at distance to fit a sphere of [param r] about [param c], from yaw (degrees) and pitch.
func _frame(c: Vector3, r: float, yaw: float, pitch := 14.0, fit := 1.12) -> void:
	var d := r / sin(deg_to_rad(cam.fov * 0.5)) * fit
	var dir := Vector3(sin(deg_to_rad(yaw)), 0, -cos(deg_to_rad(yaw)))   # 0 degrees: from -Z (a character's front)
	dir = (dir * cos(deg_to_rad(pitch)) + Vector3.UP * sin(deg_to_rad(pitch))).normalized()
	cam.global_position = c + dir * d
	cam.look_at(c, Vector3.UP)


func _close(at: Vector3, from_dir: Vector3, dist: float) -> void:
	cam.global_position = at + from_dir.normalized() * dist
	cam.look_at(at, Vector3.UP if absf(from_dir.normalized().y) < 0.95 else Vector3.FORWARD)


func _subject(kind: String, s: Dictionary) -> void:
	var made : Array = await _make(s)
	var holder : Node3D = made[0]
	current = holder
	var hv : HumanoidVisual = made[1]
	var box := _aabb(holder)
	# Weapons and held items float just above the floor (their origin is the grip, not their base).
	if kind == "weapons" and box.size != Vector3.ZERO:
		holder.global_position.y += 0.05 - box.position.y + 0.6
		box = _aabb(holder)
	var dir := out.path_join(kind).path_join(String(s.id).replace(".", "_"))
	DirAccess.make_dir_recursive_absolute(dir)
	var tiles : Array = []
	var names : Array = []
	var flags : Array = []
	var placeholder := _placeholder(holder)
	if placeholder:
		flags.append("placeholder model")
	if box.size == Vector3.ZERO:
		flags.append("nothing drawn")
	if hv and hv.animation_player and hv.has_clip(&"idle"):
		hv.play(&"idle", 0.0)
		hv.animation_player.seek(0.3, true)
		hv.animation_player.pause()
		_sync_bones()
		box = _aabb(holder)
	# A drivable vehicle's origin is its physics body's (it rides on its suspension in play): stood on the floor.
	if s.make == "car" and box.size != Vector3.ZERO:
		holder.global_position.y -= box.position.y
		box = _aabb(holder)
	if kind == "characters" and box.size != Vector3.ZERO:
		var h := box.size.y
		if String(s.id).contains("crawler"):
			if h > 1.9:
				flags.append("crawler %.2f m tall" % h)
		elif h < 1.45 or h > 2.3:
			flags.append("height %.2f m (expected 1.45-2.3)" % h)
		if absf(box.position.y) > 0.08:
			flags.append("feet at %.2f m (floating or sunk)" % box.position.y)
		var off := Vector2(box.get_center().x, box.get_center().z).length()
		if off > 0.5:
			flags.append("model centre %.2f m from its origin" % off)
	if kind == "vehicles" and box.size != Vector3.ZERO and absf(box.position.y) > 0.15:
		flags.append("lowest point at %.2f m (floating or sunk)" % box.position.y)
	var c := box.get_center()
	var r := maxf(0.15, box.size.length() * 0.5)
	for k in ANGLES:
		var yaw := 360.0 / ANGLES * k
		_frame(c, r, yaw)
		var img : Image = await _shot("%s  %d°" % [s.id, int(yaw)])
		tiles.append(img)
		names.append("angle_%03d" % int(yaw))
	# Close-ups.
	var close : Array = []   # [name, point, from, distance]
	if hv:
		var head = _bone_point(hv, "head")
		var hand = _bone_point(hv, "hand_r")
		var fwd := Vector3(0, 0, -1)   # the subjects face -Z (the wrappers' forward, D-041): the 0-degree view
		if head != null:
			close.append(["head", head + Vector3(0, 0.1, 0), fwd + Vector3(0.35, 0.1, 0), 1.1])
		if hand != null:
			close.append(["hand_r", hand, fwd + Vector3(-0.8, 0.2, 0), 0.85])
		var handl = _bone_point(hv, "hand_l")
		if handl != null:
			close.append(["hand_l", handl, fwd + Vector3(0.8, 0.2, 0), 0.85])
		if head == null:
			close.append(["upper", c + Vector3(0, box.size.y * 0.3, 0), Vector3(0.3, 0.1, 1), box.size.y * 0.55])
	elif box.size != Vector3.ZERO:
		# Each end at twice the size, from outside the subject (framed like the angles, on half the radius).
		var long := box.size.x >= box.size.z
		var axis := Vector3.RIGHT if long else Vector3.BACK
		var half := (box.size.x if long else box.size.z) * 0.5
		close.append(["end_a", c - axis * half * 0.5, 0.0, r * 0.5])
		close.append(["end_b", c + axis * half * 0.5, 180.0, r * 0.5])
	for cl in close:
		if cl[2] is float:
			_frame(cl[1], cl[3], (cl[2] as float) + (45.0 if kind != "vehicles" else 30.0), 20.0)
		else:
			_close(cl[1], cl[2], cl[3])
		tiles.append(await _shot("%s  %s" % [s.id, cl[0]]))
		names.append("close_" + String(cl[0]))
	# Animation poses.
	var missing : Array = []
	if hv and hv.animation_player:
		for clip in AssetCatalog.REQUIRED_CLIPS:
			if !hv.has_clip(clip):
				missing.append(String(clip))
		if !missing.is_empty():
			flags.append("missing clips " + ", ".join(missing))
		if poses:
			for clip in POSE_CLIPS:
				if !hv.has_clip(clip):
					continue
				hv.play(clip, 0.0)
				var length := hv.animation_player.current_animation_length
				for t in POSE_TIMES:
					hv.animation_player.seek(t * length, true)
					hv.animation_player.pause()
					_frame(c, r, 35.0, 10.0)
					tiles.append(await _shot("%s  %s %.2fs" % [s.id, clip, t * length]))
					names.append("%s_%02d" % [clip, int(t * 100)])
	for i in tiles.size():
		(tiles[i] as Image).save_jpg(dir.path_join(names[i] + ".jpg"), 0.88)
	_subject_sheet(dir.path_join("sheet.jpg"), tiles)
	rows[kind].append([s.id, tiles])
	manifest.subjects.append({"id": s.id, "kind": kind, "source": made[2], "make": s.make, "placeholder": placeholder,
		"size_m": [snappedf(box.size.x, 0.01), snappedf(box.size.y, 0.01), snappedf(box.size.z, 0.01)],
		"lowest_y": snappedf(box.position.y, 0.01), "views": names, "dir": dir.trim_prefix(out + "/"), "missing_clips": missing,
		"flags": flags})
	print("turntable %s: %d views%s" % [s.id, tiles.size(), (" FLAGS " + "; ".join(flags)) if !flags.is_empty() else ""])
	holder.queue_free()
	for i in 3:
		await get_tree().process_frame


func _grid(tiles: Array, cols: int, w: int) -> Image:
	var rows_n := (tiles.size() + cols - 1) / cols
	var sheet := Image.create(cols * w, rows_n * w, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	for k in tiles.size():
		var t := (tiles[k] as Image).duplicate() as Image
		t.convert(Image.FORMAT_RGB8)
		t.resize(w, w)
		sheet.blit_rect(t, Rect2i(0, 0, w, w), Vector2i((k % cols) * w, (k / cols) * w))
	return sheet


func _subject_sheet(path: String, tiles: Array) -> void:
	_grid(tiles, ANGLES, tile / 2).save_jpg(path, 0.85)


## One sheet per kind: a row per subject (its angles, close-ups and poses), each tile small.
func _kind_sheet(kind: String) -> void:
	var list : Array = rows[kind]
	if list.is_empty():
		return
	var w := 128
	var cols := 0
	for r in list:
		cols = maxi(cols, (r[1] as Array).size())
	var sheet := Image.create(cols * w, list.size() * w, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	var txt := FileAccess.open(out.path_join("turntable_%s.txt" % kind), FileAccess.WRITE)
	for ri in list.size():
		var tiles : Array = list[ri][1]
		for k in tiles.size():
			var t := (tiles[k] as Image).duplicate() as Image
			t.convert(Image.FORMAT_RGB8)
			t.resize(w, w)
			sheet.blit_rect(t, Rect2i(0, 0, w, w), Vector2i(k * w, ri * w))
		txt.store_line("row %d: %s (%d views)" % [ri + 1, list[ri][0], tiles.size()])
	sheet.save_jpg(out.path_join("turntable_%s.jpg" % kind), 0.85)
	manifest.kinds[kind] = {"sheet": "turntable_%s.jpg" % kind, "rows": list.map(func(r): return r[0])}
