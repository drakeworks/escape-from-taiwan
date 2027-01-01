extends "res://tools/qa/test_case.gd"
## Taipei 101 lifts: landing call, doors, boarding, real travel through the shaft (no teleport), skip,
## arrival with the rider, floor streaming at the destination, walking out, observatory lift timing.

func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var p := find_player()
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	check(streamer != null, "floor streamer present")
	await frames(10)
	var l1 := T101Elevators.get_lift("L1")
	check(l1 != null and l1.current_floor == 1, "lift L1 waits at 1F")
	check(T101Elevators.all_lifts().size() >= 18, "public lifts created (%d)" % T101Elevators.all_lifts().size())
	check(streamer.is_loaded("T:1"), "lobby storey loaded at spawn")

	# Stand in front of L1 and call it.
	var shaft := T101LiftPlan.shaft("L1")
	var door := T101LiftPlan.door_position(shaft, 1)
	place_player(p, door + Vector3(1.6, 0.9, 0), door + Vector3(-5, 0.9, 0))
	await frames(10)
	check(p.is_on_floor(), "player stands in the lobby")
	l1.request(1)
	check(await wait_until(func(): return l1.landing_open(1) > 0.95, 5.0), "L1 doors open after a call")

	# Board.
	var c : Vector2 = shaft.centre
	place_player(p, Vector3(c.x, 0.9, c.y), Vector3(c.x + 5, 0.9, c.y))
	await frames(10)
	check(T101Elevators.lift_containing(p) == l1, "player is inside the L1 cab")
	l1.request(20)
	check(await wait_until(func(): return l1.is_moving(), 12.0), "L1 departs after the doors close")
	var heights := []
	var eyes := p.get_node("Neck/Head/Eyes/Camera") as Node3D
	var eye := [INF, -INF]      # WP-240: his eyes climbed through the cab's roof while his body stayed where it was
	for i in 60:
		await frames(1)
		if i % 3 == 0:
			heights.append(l1.cab_height())
		eye = [minf(eye[0], eyes.global_position.y - l1.cab_height()), maxf(eye[1], eyes.global_position.y - l1.cab_height())]
	check(eye[1] - eye[0] < 0.05 and eye[1] < 1.85, "and his eyes with him (%.2f to %.2f m over the cab's floor)" % eye)
	var monotonic := true
	for i in range(1, heights.size()):
		if heights[i] < heights[i - 1] - 0.0001:
			monotonic = false
	check(monotonic and heights[-1] > heights[0], "cab climbs continuously (%.2f -> %.2f m)" % [heights[0], heights[-1]])
	check(absf(p.global_position.y - 0.9 - l1.cab_height()) < 0.3, "rider travels with the cab (player %.2f, cab %.2f)" % [p.global_position.y, l1.cab_height()])
	tap("t101_skip")
	check(await wait_until(func(): return l1.current_floor == 20 and !l1.is_moving(), 30.0), "L1 arrives at 20F (skip)")
	await frames(10)
	var y20 := T101Spec.elevation(20)
	check(absf(p.global_position.y - 0.9 - y20) < 0.3, "player arrived at 20F level (%.2f vs %.2f)" % [p.global_position.y, y20])
	check(streamer.is_loaded("T:20"), "20F streamed in")
	check(await wait_until(func(): return l1.landing_open(20) > 0.95, 5.0), "doors open at 20F")
	# Walk out onto the floor.
	p.rotation.y = -PI * 0.5   # face +X
	press("forward")
	await seconds(1.5)
	release("forward")
	await frames(10)
	check(p.global_position.x > T101Spec.CORE_HALF + 0.5 and absf(p.global_position.y - 0.9 - y20) < 0.3, "walked out onto 20F (x %.2f, y %.2f)" % [p.global_position.x, p.global_position.y])
	check(T101Elevators.lift_containing(p) == null, "player left the cab")
	await seconds(2.0)
	check(!streamer.is_loaded("T:1"), "lobby unloaded when far away")

	# Observatory lift: real speed and travel time.
	var o1 := T101Elevators.get_lift("O1")
	var t := o1.trip_time(T101Spec.elevation(89) - T101Spec.elevation(5))
	check(t > 35.0 and t < 39.0, "observatory 5F -> 89F takes %.1f s (published: 37 s)" % t)
	check(is_equal_approx(o1.shaft.speed, 16.83), "observatory lift top speed 16.83 m/s (1,010 m/min)")
	streamer.load_now(["T:5"])
	var od := T101LiftPlan.door_position(o1.shaft, 5)
	var oc : Vector2 = o1.shaft.centre
	o1.request(5)
	check(await wait_until(func(): return o1.landing_open(5) > 0.95, 6.0), "O1 open at 5F")
	place_player(p, Vector3(oc.x, T101Spec.elevation(5) + 0.9, oc.y), od + Vector3(0, 0.9, 3))
	await frames(10)
	check(T101Elevators.lift_containing(p) == o1, "player inside O1")
	o1.request(89)
	check(await wait_until(func(): return o1.is_moving(), 12.0), "O1 departs")
	var t0 := Time.get_ticks_msec()
	await seconds(3.0)
	check(o1.speed > 2.5 and o1.speed <= 16.84, "O1 accelerating (%.1f m/s after 3 s)" % o1.speed)
	tap("t101_skip")
	check(await wait_until(func(): return o1.current_floor == 89 and !o1.is_moving(), 30.0), "O1 arrives at 89F")
	await frames(10)
	check(absf(p.global_position.y - 0.9 - T101Spec.HEIGHT_OBSERVATORY) < 0.3, "player at 89F, 382 m (%.2f)" % p.global_position.y)
	check(streamer.is_loaded("T:89"), "89F streamed in")
