extends "res://tools/qa/test_case.gd"
## WP-141 probe (not in the suite): walks a loop round Taipei 101 at running speed in story mode and logs every
## frame slower than SPIKE_MS with what happened in it (floors loaded / unloaded, navmesh bakes, spawns).
## godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/soak/t101_walk_probe.gd
## Switches: PROBE_NO_NAV=1 (no floor population or loot), PROBE_NO_LOOT=1, PROBE_NO_EDGE=1.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPEED := 6.0
const SPIKE_MS := 12.0
const PATH := [Vector3(-40, 0.2, 96), Vector3(-25, 0.2, 60), Vector3(45, 0.2, 50), Vector3(50, 0.2, -50),
	Vector3(-20, 0.2, -95), Vector3(-185, 0.2, -95), Vector3(-185, 0.2, 55), Vector3(-60, 0.2, 55), Vector3(-40, 0.2, 96)]

var events := []


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(60)
	var p := find_player()
	p.set_physics_process(false)
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	streamer.floor_loaded.connect(func(k): events.append("load " + k))
	streamer.floor_unloaded.connect(func(k): events.append("unload " + k))
	streamer.floor_main_thread_step.connect(func(k, ms): events.append("attach %s %.1fms" % [k, ms]))
	var fpop = get_tree().current_scene.get("floor_population")
	if fpop:
		fpop.floor_ready.connect(func(k): events.append("navready %s parse %.0f bake %.0f" % [k, fpop.floors[k].nav.parse_ms, fpop.floors[k].nav.bake_ms]))
	var fp = get_tree().current_scene.get("floor_population")
	var pop := PopulationManager.find(get_tree())
	if OS.get_environment("PROBE_NO_EDGE") == "1":
		streamer.floor_loaded.connect(func(k):
			for n in (streamer.loaded[k] as Node).find_children("*", "T101FloorNav", true, false):
				(n as NavigationRegion3D).use_edge_connections = false)
	if OS.get_environment("PROBE_NO_LOOT") == "1":
		get_tree().current_scene.get_node("FloorLoot").queue_free()
		await frames(2)
	if OS.get_environment("PROBE_NO_NAV") == "1":
		for n in ["FloorPopulation", "FloorLoot"]:
			var x := get_tree().current_scene.get_node_or_null(n)
			if x:
				x.queue_free()
		await frames(2)
	var spikes := []
	var total := 0
	var worst := 0.0
	var loads := 0
	var unloads := 0
	for lap in 1:
		for i in PATH.size() - 1:
			var a : Vector3 = PATH[i]
			var b : Vector3 = PATH[i + 1]
			var d := a.distance_to(b)
			var t := 0.0
			while t < d:
				var t0 := Time.get_ticks_usec()
				t += SPEED / 60.0
				p.global_position = a.lerp(b, minf(t / d, 1.0)) + Vector3(0, 0.9, 0)
				events.clear()
				var nodes0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
				await get_tree().process_frame
				var ms := (Time.get_ticks_usec() - t0) / 1000.0
				var extra := "proc %.0f phys %.0f nodes %+d alive %d" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - nodes0), pop.alive_total if pop else -1]
				total += 1
				worst = maxf(worst, ms)
				for e in events:
					if (e as String).begins_with("load "):
						loads += 1
					elif (e as String).begins_with("unload "):
						unloads += 1
				if ms > SPIKE_MS:
					spikes.append("lap %d %s %.1f ms %s %s" % [lap, p.global_position.snapped(Vector3.ONE), ms, extra, events])
	print("WALK frames %d worst %.1f ms, spikes >%.0f ms: %d, loads %d, unloads %d, loaded now %s" % [total, worst, SPIKE_MS, spikes.size(), loads, unloads, streamer.loaded.keys()])
	for s in spikes:
		print("SPIKE ", s)
	streamer.load_now(["T:1", "P:1"])
	await frames(10)
	var map : RID = get_tree().current_scene.get_world_3d().navigation_map
	var a := NavigationServer3D.map_get_closest_point(map, Vector3(20, 0.5, 20))
	var b := NavigationServer3D.map_get_closest_point(map, Vector3(-100, 0.5, -20))
	var path := NavigationServer3D.map_get_path(map, a, b, true)
	print("PATH lobby->mall ", path.size(), " ends ", path[path.size() - 1] if path.size() > 0 else Vector3.INF, " target ", b)
	check(true, "probe")
