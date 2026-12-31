extends "res://tools/qa/test_case.gd"
## WP-174 (KI-035): where 40 infected spend their frame time, headless. Not part of the suite: run with
##   godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/perf/horde_profile.gd
## Each configuration is averaged over FRAMES physics frames; the deltas name each part's cost.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const WATCH := Vector3(-40.0, 1.2, 165.0)
const FRAMES := 180

var p : Node3D
var pop : PopulationManager
var horde : Array[Infected] = []


func _measure(label: String) -> Dictionary:
	await frames(20)
	var ph := 0.0
	var pr := 0.0
	var worst := 0.0
	for i in FRAMES:
		await get_tree().physics_frame
		var v := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		ph += v
		worst = maxf(worst, v)
		pr += Performance.get_monitor(Performance.TIME_PROCESS)
	var r := {"label": label, "physics_ms": ph / FRAMES * 1000.0, "process_ms": pr / FRAMES * 1000.0, "physics_worst_ms": worst * 1000.0}
	print("HORDE %-34s physics %6.2f ms (worst %6.2f)  process %6.2f ms" % [label, r.physics_ms, r.physics_worst_ms, r.process_ms])
	return r


func _spawn(n: int, r_min: float, r_max: float, seed_v: int) -> void:
	var map := (p as Node3D).get_world_3d().navigation_map
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var tries := 0
	while horde.size() < n and tries < 4000:
		tries += 1
		var a := rng.randf() * TAU
		var d := rng.randf_range(r_min, r_max)
		var c := p.global_position + Vector3(cos(a) * d, -1.0, sin(a) * d)
		var pt := NavigationServer3D.map_get_closest_point(map, c)
		if pt.distance_to(c) < 2.0:
			var inf := pop.spawn_at(pt)
			if inf:
				horde.append(inf)


func _chase_all() -> void:
	for inf in horde:
		inf.perception.target = p
		inf.perception.last_known_position = p.global_position
		inf.perception.has_last_known = true
		inf._go(&"Chase")


func _clear() -> void:
	pop.kill_all()
	await seconds(1.0)
	for inf in horde:   # bodies out of the way (they cost too)
		if is_instance_valid(inf):
			inf.process_mode = Node.PROCESS_MODE_DISABLED
			inf.global_position += Vector3(0, -500, 0)
	horde.clear()
	await frames(30)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player()
	pop = get_tree().get_first_node_in_group("population_manager") as PopulationManager
	pop.auto_spawn = false
	pop.kill_all()
	await place_player(p, WATCH, WATCH + Vector3(0, 0, 10))
	# The player must not be hurt or move during the measurement.
	p.set_physics_process(false)
	Damageable.god_mode = true   # the horde reaches the player and attacks; the player must not die
	await seconds(1.0)
	var out := []
	out.append(await _measure("no infected"))

	_spawn(40, 8.0, 30.0, 25)
	await seconds(2.0)
	out.append(await _measure("40 idle, near (FULL)"))
	_chase_all()
	await seconds(1.0)
	out.append(await _measure("40 chasing (the horde)"))
	# Each part off on its own, then back on.
	var parts := {
		"perception": [func(i, on): i.perception.active = on],
		"avoidance": [func(i, on): i.nav_agent.avoidance_enabled = on],
		"animation (humanoid)": [func(i, on): if i.humanoid: i.humanoid.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED],
		"skeleton followers (hit zones)": [func(i, on):
			for sk in i.find_children("*", "Skeleton3D", true, false):
				var f = sk.get_node_or_null(^"BoneFollow")
				if f: f.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
				if f and !on: sk.pose_updated.disconnect(f.update)
				if f and on: sk.pose_updated.connect(f.update)],
		"hit zones (areas)": [func(i, on): i.set_hit_zones_enabled(on)],
		"state machine": [func(i, on): i.state_machine.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED],
		"own physics (move_and_slide)": [func(i, on): i.set_physics_process(on)],
		"nav agent": [func(i, on): i.nav_agent.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED],
		"body collision": [func(i, on): i.get_node("CollisionShape3D").disabled = !on if i.has_node("CollisionShape3D") else false],
	}
	for k in parts:
		for inf in horde:
			parts[k][0].call(inf, false)
		out.append(await _measure("chasing, %s off" % k))
		for inf in horde:
			parts[k][0].call(inf, true)
		out.append(await _measure("40 chasing (again)"))
	await _clear()

	_spawn(40, 45.0, 110.0, 26)
	await seconds(3.0)   # the manager's tick sets the LOD
	var reduced := horde.filter(func(i): return i.lod == Infected.Lod.REDUCED).size()
	out.append(await _measure("40 idle, far (%d REDUCED)" % reduced))
	await _clear()

	Damageable.god_mode = false
	var f := FileAccess.open("user://horde_profile.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "\t"))
	check(true, "profile recorded (user://horde_profile.json)")
