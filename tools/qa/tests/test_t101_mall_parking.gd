extends "res://tools/qa/test_case.gd"
## Taipei 101 mall and basements: levels stream in, build times, walkable floors, escalator carries the
## player up, parking level with parked cars, lift P1 from B3 to the 5F observatory entrance; far tower
## storeys loaded with the mall are hidden while inside (WP-126).

func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var p := find_player()
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await frames(5)
	# Build cost per floor type (budget: one floor per frame without a long hitch).
	var worst := 0.0
	for key in ["P:1", "P:3", "P:-1", "T:3", "T:5", "T:20", "T:88", "K:-2", "K:-4"]:
		var t0 := Time.get_ticks_usec()
		var n : Node3D = streamer.builders[key.get_slice(":", 0)].call(int(key.get_slice(":", 1)))
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		worst = maxf(worst, ms)
		print("    build %s: %.1f ms" % [key, ms])
		HeadlessMeshKeeper.free_offtree(n)
	check(worst < 400.0, "every floor builds in under 400 ms (worst %.0f ms)" % worst)

	# Mall 1F atrium.
	streamer.load_now(["P:1", "T:1"])
	place_player(p, Vector3(-120, 0.9, -20), Vector3(-100, 0.9, -20))
	check(await wait_until(func(): return streamer.is_loaded("P:5") and streamer.is_loaded("P:-1"), 10.0), "all mall levels stream in from the atrium")
	await frames(10)
	check(p.is_on_floor() and absf(p.global_position.y - 0.9) < 0.3, "player stands on the 1F atrium floor")
	await wait_until(func(): return streamer.is_loaded("T:5") and streamer.is_loaded("T:2"), 10.0)
	await frames(2)
	var vis := func(k): return streamer.loaded.has(k) and (streamer.loaded[k] as Node3D).visible
	check(vis.call("P:5") and vis.call("P:-1") and vis.call("T:2") and vis.call("T:-1") and streamer.is_loaded("T:5") and !vis.call("T:4") and !vis.call("T:5"),
		"storey culling (WP-126): inside on 1F the mall levels and the tower storeys next to it are shown; T:3-T:5 stay loaded but hidden")

	# Escalator up (north pair, 1F -> 2F).
	var esc : T101Escalator = null
	for e in streamer.loaded["P:1"].find_children("*", "T101Escalator", true, false):
		if e.going_up and e.bottom.z < -25.0:
			esc = e
	check(esc != null, "1F north up-escalator exists")
	if esc:
		esc.speed = 2.0   # test speed-up; normal speed is 0.5 m/s
		place_player(p, esc.bottom - esc.dir * 0.8 + Vector3(0, 0.95, 0), esc.bottom + esc.dir * 20.0 + Vector3(0, 7.0, 0))
		await seconds(2.0)
		var y0 := p.global_position.y
		await seconds(6.0)
		check(p.global_position.y > y0 + 3.0, "escalator carries the player up (%.2f -> %.2f)" % [y0, p.global_position.y])
		check(await wait_until(func(): return p.global_position.y > 6.3 + 0.6 and p.is_on_floor(), 10.0), "player reaches 2F (y %.2f)" % p.global_position.y)

	# Parking B3.
	streamer.load_now(["K:-3"])
	var y3 := T101Spec.elevation(-3)
	place_player(p, Vector3(-60, y3 + 0.9, 8.6), Vector3(-30, y3 + 0.9, 8.6))
	await frames(20)
	check(p.is_on_floor() and absf(p.global_position.y - 0.9 - y3) < 0.3, "player stands on B3 (y %.2f)" % p.global_position.y)
	var cars := 0
	for mmi in streamer.loaded["K:-3"].find_children("Cars_*", "MultiMeshInstance3D", true, false):
		cars += (mmi as MultiMeshInstance3D).multimesh.instance_count
	check(cars > 80, "B3 has parked cars (%d)" % cars)
	check(await wait_until(func(): return streamer.is_loaded("K:-2") and streamer.is_loaded("K:-4"), 5.0), "adjacent basement levels stream in")
	var landing : Node = streamer.loaded["K:-3"].find_child("Landing_P1_-3", true, false)
	check(landing != null, "lift P1 has a landing on B3")
	var p1 := T101Elevators.get_lift("P1")
	p1.request(-3)
	check(await wait_until(func(): return p1.landing_open(-3) > 0.95, 20.0), "P1 comes down to B3")
	var c : Vector2 = p1.shaft.centre
	place_player(p, Vector3(c.x, y3 + 0.9, c.y), Vector3(c.x - 5, y3 + 0.9, c.y))
	await frames(10)
	p1.request(5)
	check(await wait_until(func(): return p1.current_floor == 5 and !p1.is_moving(), 40.0), "P1 rides B3 -> 5F")
	await frames(10)
	check(absf(p.global_position.y - 0.9 - T101Spec.elevation(5)) < 0.3, "player at 5F (y %.2f)" % p.global_position.y)
	check(streamer.is_loaded("T:5"), "5F (observatory tickets) loaded")
