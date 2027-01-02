extends "res://tools/qa/tests/test_eft_region_routes.gd"
## QA_TIMEOUT: 9000
## QA_ARGS: --fixed-fps 60
## The movement sweep, the world's part (WP-196, D-268), per region:
## - the infected: PACK of them spread over the region, each sent from place to place (the investigate state, as a
##   noise would) for SOAK_S seconds. Reported: one that falls out of the world, one that keeps to one spot for HELD_S seconds with
##   somewhere to go, one that leaves the walkable ground by more than OFF_M;
## - the roads: is there a way for a car from end to end of every road (its body fitted at every metre, between
##   the wrecks and kerbs), and does the real car, steered along it, get there? Reported: a road with no way through, a
##   car held, turned over or off the world.
## The runners pass it --fixed-fps 60 (QA_ARGS): a constant step, as fast as the machine can (QA_TIMEOUT is then in
## the game's own seconds).
## Options: SWEEP_REGIONS; WORLD_PARTS=infected,roads; SOAK_S; WORLD_PLANT=1: the self-check (a road walled across, an
## infected boxed in, one dropped through the world, in Songshan): all must be found.

const PACK := 20
const HELD_S := 14.0
const OFF_M := 1.6
const CAR := Vector3(2.0, 1.1, 4.5)
const CELL_M := 1.5
const OUT := "/tmp/movement_sweep"

var rng := RandomNumberGenerator.new()
var found := []


func _note(id: StringName, kind: String, at: Vector3, text: String) -> void:
	for f in found:
		if f[1] == kind and (f[2] as Vector3).distance_to(at) < 4.0:
			return
	found.append([id, kind, at, text])
	print("WORLD FOUND %s %s at %s %s" % [id, kind, at.snapped(Vector3.ONE * 0.1), text])


## Waits by the clock on the wall (loads and bakes run on threads, which --fixed-fps does not hurry).
func _until(ok: Callable, real_s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call():
		if Time.get_ticks_msec() - t0 > real_s * 1000.0:
			return false
		OS.delay_msec(4)
		await get_tree().process_frame
	return true


func _load(id: StringName) -> Node:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	CogitoSceneManager.start_new_game(def.scene_path)
	await _until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 200.0)
	await frames(30)
	var root := get_tree().current_scene
	get_node("/root/MissionManager").set_flag("a1_done", true)   # Act 1 over: Taipei's story boundary is open
	var bakers := root.find_children("*", "NavigationAutoBaker", true, false)
	await _until(func(): return bakers.all(func(b): return !is_instance_valid(b) or b.is_baked), 200.0)
	var p := find_player()
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		if p.has_node(n):
			p.get_node(n).enabled = false
	for d in root.find_children("*", "CogitoDoor", true, false):
		d.is_locked = false
		d.open_door(p)
	await seconds(2.0)
	return root


#region The infected
func _soak(id: StringName, root: Node, secs: float, plant: bool) -> void:
	var pop := PopulationManager.find(get_tree())
	if pop == null:
		return
	pop.kill_all()
	pop.set_process(false)
	pop.set_physics_process(false)
	for t in pop.find_children("*", "Timer", true, false):
		t.stop()
	# Places that hang together: a random point of each site's mesh, kept with those it has a way to.
	var map : RID = find_player().get_world_3d().navigation_map
	var homes := []   # [points]
	for b in root.find_children("*", "NavigationAutoBaker", true, false):
		var s := _start(b, _targets(root).filter(func(t): return t[0] == "arrival"), map)
		if s.is_empty():
			continue
		var pts := [s[1]]
		var bb := _bounds(b)
		for i in 400:
			var q := NavigationServer3D.map_get_closest_point(map, bb.position + bb.size * Vector3(rng.randf(), rng.randf() * 0.3, rng.randf()))
			var way := NavigationServer3D.map_get_path(map, s[1], q, true)
			if !way.is_empty() and way[-1].distance_to(q) < 0.7 and !pts.any(func(o): return o.distance_to(q) < 5.0):
				pts.append(q)
			if pts.size() >= 60:
				break
		if pts.size() > 5:
			homes.append(pts)
	if homes.is_empty():
		_note(id, "no ground", Vector3.ZERO, "nowhere for the infected to walk")
		return
	var pack := []   # {inf, pts, goal, since, last}
	for i in PACK:
		var pts : Array = homes[i % homes.size()]
		var at : Vector3 = pts[rng.randi() % pts.size()]
		var inf := pop.spawn_at(at + Vector3(0, 0.1, 0))
		if inf:
			inf.set_lod(Infected.Lod.FULL)
			inf.perception.set_physics_process(false)
			inf.perception.set_process(false)
			pack.append({"inf": inf, "pts": pts, "goal": at, "since": 0.0, "last": at, "n": 0, "spots": 0, "low": pts.reduce(func(m, q): return minf(m, q.y), at.y)})   # (the lowest place it may be sent to: a walk down a hill is no fall)
	if plant:
		var a : Dictionary = pack[0]
		var body := StaticBody3D.new()
		for w in [[Vector3(1, 1.5, 0), Vector3(0.3, 3, 2.3)], [Vector3(-1, 1.5, 0), Vector3(0.3, 3, 2.3)], [Vector3(0, 1.5, 1), Vector3(2.3, 3, 0.3)], [Vector3(0, 1.5, -1), Vector3(2.3, 3, 0.3)]]:
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = w[1]
			cs.shape = bs
			cs.position = w[0]
			body.add_child(cs)
		root.add_child(body)
		body.global_position = a.inf.global_position
		pack[1].inf.global_position.y = -8.0
	await frames(5)
	var t := 0.0
	var walked := 0.0
	var step := 0.25
	var tick := Engine.get_physics_frames()
	while t < secs:
		await seconds(0.25)
		step = float(Engine.get_physics_frames() - tick) / Engine.physics_ticks_per_second   # the time they had: a busy machine gives them less than the clock says
		tick = Engine.get_physics_frames()
		t += step
		for a in pack:
			var inf : Infected = a.inf
			if !is_instance_valid(inf) or inf.is_dead or a.has("out"):
				continue
			var at := inf.global_position
			if at.y < a.low - 12.0:
				_note(id, "fell", a.last, "an infected fell out of the world from here")
				a.out = true
				continue
			var moved := at.distance_to(a.last)
			if at.distance_to(a.goal) < 2.2 or inf.current_state() != &"Investigate":
				# Arrived, or gave up: somewhere else.
				if at.distance_to(a.goal) < 2.2:
					a.n += 1
				a.goal = (a.pts as Array)[rng.randi() % (a.pts as Array).size()]
				inf._go(&"Investigate", {"point": a.goal})
				a.since = 0.0
				a.last = at
				a.spot = at
				continue
			# Held: it stays on one spot, whether it stands there or paces to and fro.
			if at.distance_to(a.get("spot", at + Vector3(9, 0, 0))) > 1.8:
				a.spot = at
				a.since = 0.0
			else:
				a.since += step
			if moved > 0.6:
				walked += moved
				a.last = at
				var on := NavigationServer3D.map_get_closest_point(map, at)
				# (nudged off a kerb by others for a moment is no fault: one that stays off is)
				a["off"] = int(a.get("off", 0)) + 1 if Vector2(on.x - at.x, on.z - at.z).length() > OFF_M else 0
				if a.off == 6:
					_note(id, "off the ground", at, "an infected %.1f m from where it can walk, and going on" % on.distance_to(at))
			for c in inf.get_slide_collision_count():   # a gate shut until the player opens it: what is behind it is out of reach, and it pushes at it
				if String((inf.get_slide_collision(c).get_collider() as Node).get_path()).contains("FloodGate") or String((inf.get_slide_collision(c).get_collider() as Node).get_path()).contains("YardGate"):
					a.gate = t
			# Called to a noise on its way (the garbage truck plays its tune): it stands there, as it should.
			if a.since > HELD_S and inf.nav_agent.target_position.distance_to(a.goal) > 6.0:
				a.since = 0.0
				a.goal = a.last
			elif a.since > HELD_S and t - float(a.get("gate", -99.0)) < HELD_S:
				a.since = 0.0
				a.goal = a.last
			elif a.since > HELD_S:
				var way := NavigationServer3D.map_get_path(map, at, a.goal, true)
				if way.size() > 1 and way[-1].distance_to(a.goal) < 1.5:
					_note(id, "held", at, "an infected kept to one spot for %.0f s on its way to %s (%d legs left); %s" % [a.since, a.goal.snapped(Vector3.ONE), way.size(), _why(inf, pack)])
				a.since = 0.0
				a.goal = a.last   # sent elsewhere at the next look
	var legs := 0
	for a in pack:
		legs += a.n
	print("WORLD %s infected: %d, %.0f s, %.0f m walked, %d places reached" % [id, pack.size(), secs, walked, legs])
	check(walked > pack.size() * secs * 0.15 or plant, "%s: the infected get about (%.0f m by %d in %.0f s)" % [id, walked, pack.size(), secs])
	pop.kill_all()
	await seconds(1.0)
#endregion


## What an infected that stopped is doing: its next step, what it touches, who is by it.
func _why(inf: Infected, pack: Array) -> String:
	var n : NavigationAgent3D = inf.nav_agent
	var next := n.get_next_path_position()
	var touch := []
	for c in inf.get_slide_collision_count():
		var k := inf.get_slide_collision(c)
		if k.get_normal().y < 0.7:
			touch.append("%s n %s" % [String((k.get_collider() as Node).get_path()).right(46), k.get_normal().snapped(Vector3.ONE * 0.1)])
	var by := []
	for o in pack:
		if o.inf != inf and is_instance_valid(o.inf) and o.inf.global_position.distance_to(inf.global_position) < 1.5:
			by.append((o.inf.global_position - inf.global_position).snapped(Vector3.ONE * 0.1))
	return "held up %d times, lod %d, waypoint at %.2f; %s, finished %s, next %s, v %.2f, touches %s, by it %s" % [inf.times_held, inf.lod, n.path_desired_distance, inf.current_state(), n.is_navigation_finished(), (next - inf.global_position).snapped(Vector3.ONE * 0.1), inf.velocity.length(), touch, by]


#region The roads
func _roads(id: StringName, root: Node) -> Array:
	var out := []   # [name, Rect2, y]
	if id == &"taipei":
		for n in T101SiteLayout.ROADS:
			var r := T101SiteLayout.road_rect(n)
			out.append([n, r.intersection(Rect2(-694, -694, 1388, 1388)), 0.0])
		return out
	for d in root.find_children("*", "Node3D", true, false):
		if d is RouteDressing:
			for r in d.roads:
				out.append(["%s" % (r.rect as Rect2), r.rect, r.y])
	return out


## A way for a car along [param r], cell by cell: [Vector3...] from one end to the other, or how far it got.
func _car_way(r: Rect2, y: float, room := 3.0) -> Dictionary:
	var sp := find_player().get_world_3d().direct_space_state
	var along_x := r.size.x > r.size.y
	var n := int((r.size.x if along_x else r.size.y) / CELL_M)
	var m := int((r.size.y if along_x else r.size.x) / CELL_M)
	var box := BoxShape3D.new()
	box.size = CAR + Vector3(0.3, 0, room)   # (longer than the car: room to swing in and out)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.collision_mask = 1
	q.exclude = [find_player().get_rid()]
	var ok := {}
	var turn := PI * 0.5 if along_x else 0.0
	for i in n:
		for j in m:
			var a := (i + 0.5) * CELL_M
			var b := (j + 0.5) * CELL_M
			var at := Vector3(r.position.x + (a if along_x else b), y, r.position.y + (b if along_x else a))
			var down := sp.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 2.5, 0), at + Vector3(0, -2.5, 0), 1))
			if down.is_empty() or absf(down.position.y - y) > 0.5:
				continue
			q.transform = Transform3D(Basis(Vector3.UP, turn), Vector3(at.x, down.position.y + 0.3 + CAR.y * 0.5, at.z))
			if sp.intersect_shape(q, 1).is_empty():
				ok[Vector2i(i, j)] = Vector3(at.x, down.position.y, at.z)
	# Forward by rows, a lane change of one cell a row; steps back allowed (Dijkstra with a taste for the middle of gaps).
	var dist := {}
	var prev := {}
	var heap := []
	var ends := int(ceil(9.0 / CELL_M))   # the last metres at either end may be a hoarding or a crossing's kerb
	for i in ends:
		for j in m:
			var c := Vector2i(i, j)
			if ok.has(c):
				dist[c] = i * 0.5
				heap.append([i * 0.5, c])
	var best := Vector2i(-1, 0)
	while !heap.is_empty():
		heap.sort_custom(func(a, b): return a[0] > b[0])
		var e : Array = heap.pop_back()
		var c : Vector2i = e[1]
		if e[0] > dist[c]:
			continue
		if c.x > best.x:
			best = c
		if c.x >= n - ends:
			break
		for d in [Vector2i(1, 0), Vector2i(2, 1), Vector2i(2, -1), Vector2i(1, 1), Vector2i(1, -1)]:
			var w : Vector2i = c + d
			if !ok.has(w) or d.x == 2 and !ok.has(c + Vector2i(1, 0)) and !ok.has(c + Vector2i(1, d.y)):
				continue
			var tight := 0.0
			for s in [-1, 1]:
				if !ok.has(w + Vector2i(0, s)):
					tight += 2.0
			var nd : float = e[0] + d.length() + (4.0 if d == Vector2i(1, 1) or d == Vector2i(1, -1) else 1.0 if d.y != 0 else 0.0) + tight
			if !dist.has(w) or nd < dist[w]:
				dist[w] = nd
				prev[w] = c
				heap.append([nd, w])
	var way := []
	var at2 := best
	while best.x >= 0:
		way.push_front(ok[at2])
		if !prev.has(at2):
			break
		at2 = prev[at2]
	if best.x < n - ends and room > 1.0:
		return _car_way(r, y, 0.3)   # no way with room to swing: one that is merely wide enough?
	return {"through": best.x >= n - ends, "way": way, "of": n * CELL_M, "got": (best.x + 1) * CELL_M}


func _drive_road(id: StringName, road: Array) -> void:
	var w := _car_way(road[1], road[2])
	if !w.through:
		_note(id, "no way through", w.way[-1] if !w.way.is_empty() else Vector3((road[1] as Rect2).get_center().x, road[2], (road[1] as Rect2).get_center().y),
			"%s: a car gets %.0f of %.0f m" % [road[0], w.got, w.of])
	if (w.way as Array).size() < 8:
		return
	var way : Array = w.way
	var car := DrivableCar.new()
	car.use_input_actions = false
	get_tree().current_scene.add_child(car)
	var d0 : Vector3 = (way[5] - way[0]).normalized()
	var x := Transform3D(Basis(Vector3.UP, atan2(d0.x, d0.z)), way[1] + Vector3(0, 0.75, 0))
	car.global_transform = x
	PhysicsServer3D.body_set_state(car.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, x)
	await seconds(1.5)
	var p := find_player()
	place_player(p, car.global_position + car.global_basis.x * 2.2, car.global_position)
	await frames(4)
	car.enter(p)
	car.fuel = 100.0
	car.engine_on = true
	var i := 1
	var t := 0.0
	var last := car.global_position
	var since := 0.0
	var backs := 0
	var back := 0.0
	var top := 0.0
	var limit : float = way.size() * CELL_M / 4.0 + 40.0
	while i < way.size() - 3 and t < limit:
		await get_tree().physics_frame
		var dt := 1.0 / 60.0
		t += dt
		var at := car.global_position
		car.fuel = maxf(car.fuel, 50.0)
		while i < way.size() - 1 and Vector2(way[i].x - at.x, way[i].z - at.z).length() < 5.0:
			i += 1
		var to : Vector3 = car.global_transform.affine_inverse() * way[i]
		var ang := atan2(to.x, to.z)
		var v := car.linear_velocity.length()
		top = maxf(top, v)
		if back > 0.0:
			back -= dt
			car.throttle_input = -0.7
			car.steer_input = -signf(ang)
			continue
		car.steer_input = clampf(ang / DrivableCar.MAX_STEER * 1.4, -1.0, 1.0)
		var want := 7.0 if absf(ang) < 0.2 else 4.0
		car.throttle_input = clampf((want - v) * 0.5, -0.3, 0.8)
		if at.y < road[2] - 4.0:
			_note(id, "car fell", last, "%s" % road[0])
			break
		if car.global_basis.y.y < 0.3:
			_note(id, "car over", at, "%s: turned over" % road[0])
			break
		if at.distance_to(last) > 1.0:
			last = at
			since = 0.0
		else:
			since += dt
			if since > 3.0:
				since = 0.0
				backs += 1
				back = 1.6
				if backs > 6:
					var q := PhysicsShapeQueryParameters3D.new()
					var bx := BoxShape3D.new()
					bx.size = CAR + Vector3(0.3, 0.4, 0.3)
					q.shape = bx
					q.transform = car.global_transform.translated(Vector3(0, 0.55, 0))
					q.exclude = [car.get_rid()]
					q.collision_mask = 1
					var by := car.get_world_3d().direct_space_state.collide_shape(q, 6)
					_note(id, "car held", at, "%s: held after %.0f of %.0f m, facing %.0f, the way on %s, against %s" % [road[0], i * CELL_M, w.of, car.rotation_degrees.y,
						way.slice(i, i + 5).map(func(v): return v.snapped(Vector3.ONE * 0.1)), Array(by).map(func(v): return (v as Vector3).snapped(Vector3.ONE * 0.1))])
					break
	print("WORLD %s road %s: way %.0f of %.0f m, driven to %.0f m in %.0f s, top %.0f km/h, %d times back" % [id, road[0], w.got, w.of, i * CELL_M, t, top * 3.6, backs])
	car.throttle_input = 0.0
	car.handbrake = true
	await seconds(1.0)
	if car.is_driving():
		if !car.exit():
			car.global_position.y += 3.0
			await frames(2)
			car.exit()
	await frames(4)
	car.queue_free()
	await frames(4)
#endregion


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_world_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	rng.seed = int(OS.get_environment("MOVE_SEED")) if OS.get_environment("MOVE_SEED") != "" else 196
	var want := OS.get_environment("SWEEP_REGIONS")
	var parts := OS.get_environment("WORLD_PARTS") if OS.get_environment("WORLD_PARTS") != "" else "infected,roads"
	var secs := float(OS.get_environment("SOAK_S")) if OS.get_environment("SOAK_S") != "" else 150.0
	var plant := OS.get_environment("WORLD_PLANT") != ""
	for id in REGIONS:
		if plant and id != &"songshan" or want != "" and !want.split(",").has(String(id)):
			continue
		var root : Node = await _load(id)
		found = []
		if parts.contains("infected"):
			await _soak(id, root, 40.0 if plant else secs, plant)
		if parts.contains("roads"):
			for road in _roads(id, root):
				if plant:
					var b := StaticBody3D.new()
					var cs := CollisionShape3D.new()
					var bs := BoxShape3D.new()
					var r : Rect2 = road[1]
					bs.size = Vector3(r.size.x if r.size.x < r.size.y else 1.0, 3.0, 1.0 if r.size.x < r.size.y else r.size.y)
					cs.shape = bs
					b.add_child(cs)
					root.add_child(b)
					b.global_position = Vector3(r.get_center().x, 1.5, r.get_center().y)
					await frames(3)
				await _drive_road(id, road)
		if plant:
			var kinds := found.map(func(f): return f[1])
			check(kinds.has("held") and kinds.has("fell") and kinds.has("no way through"), "the sweep finds the boxed-in infected, the one dropped out of the world and the walled-off road %s" % [kinds])
			continue
		check(found.is_empty(), "%s: no infected held or lost, every road drives from end to end (%d found)" % [id, found.size()])
	CogitoSceneManager.saving_enabled = true
