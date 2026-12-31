extends "res://tools/qa/test_case.gd"
## Taipei 101 street life, lighting and performance features: pedestrians walk, traffic obeys signals and
## stops for the player, weekday crown colour, far LOD and occluders, per-frame cost of the life systems.

func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var p := find_player()
	await frames(10)
	var life := get_tree().get_first_node_in_group(&"t101_life") as T101Life
	check(life != null, "street life present")
	var people := 0
	for g in life.walker_groups:
		people += g.count()
	check(people > 120 and life.walker_groups.size() > 5, "pedestrians on the pavements (%d in %d groups)" % [people, life.walker_groups.size()])
	var cars := 0
	for lane in life._lanes:
		cars += lane.cars.size()
	check(cars > 150, "moving traffic (%d cars)" % cars)
	var a := life.walkers.person_position(0)
	await seconds(1.0)
	check(life.walkers.person_position(0).distance_to(a) > 0.5, "pedestrians walk")
	# Signals alternate and red stops cars before the junction.
	life._time = 0.0
	check(life.signal_state("x") == "green" and life.signal_state("z") == "red", "x-roads green while z-roads red")
	life._time = life.signal_cycle * 0.5 + 1.0
	check(life.signal_state("x") == "red" and life.signal_state("z") == "green", "phases swap")
	# Hold x-roads on red for a while: no x-car should be inside a junction box moving fast.
	var moving_in_junction := 0
	for i in 120:
		life._time = life.signal_cycle * 0.5 + 6.0
		await frames(1)
	for lane in life._lanes:
		if lane.axis != "x":
			continue
		for c in lane.cars:
			for sl in lane.stops:
				var u : float = c[0] * lane.dir
				if u > sl[0] + 2.0 and u < sl[0] + 10.0 and c[1] > 2.0:
					moving_in_junction += 1
	check(moving_in_junction <= 2, "red light holds x-road traffic at the stop lines (%d moving past)" % moving_in_junction)
	# A car stops for the player standing in its lane.
	var lane0 : Dictionary = life._lanes[0]
	var car : Array = lane0.cars[0]
	var ahead := life._lane_point(lane0, car[0] + 32.0 * lane0.dir)
	place_player(p, ahead + Vector3(0, 0.95, 0), ahead + Vector3(0, 0.95, 5))
	life._time = 0.0
	for i in 200:
		life._time = 2.0
		await frames(1)
	check(car[1] < 1.0, "car stops for the player in its lane (speed %.1f)" % car[1])
	var gap : float = (life._lane_point(lane0, car[0]) - ahead).length()
	check(gap > 2.0, "and stops short of the player (%.1f m)" % gap)
	# Lighting: weekday colours, crown colour follows the setting.
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting") as T101Lighting
	lighting.weekday = 1
	check(lighting.night_colour().r > 0.9 and lighting.night_colour().g < 0.3, "Monday is red")
	lighting.weekday = 5
	check(lighting.night_colour().b > 0.9, "Friday is blue")
	lighting.weekday = -1
	# LOD and occluders.
	var tower := get_tree().root.find_children("*", "T101TowerExterior", true, false)[0] as T101TowerExterior
	check(tower.get_node_or_null("FarLOD") != null and (tower.get_node("Shell") as GeometryInstance3D).visibility_range_end > 0.0, "tower far LOD set up")
	check(tower._occluders.size() == 10, "tower occluders (%d)" % tower._occluders.size())
	check(ProjectSettings.get_setting("rendering/occlusion_culling/use_occlusion_culling"), "occlusion culling enabled")
	place_player(p, Vector3(0, 0.95, 0), Vector3(10, 0.95, 0))
	await frames(5)
	check(!tower._occluders[0].visible, "occluders off with the camera inside the tower")
	place_player(p, Vector3(60, 0.95, 0), Vector3(100, 0.95, 0))
	await frames(5)
	check(tower._occluders[0].visible, "occluders on outside")
	# Cost of the life systems per frame.
	var t0 := Time.get_ticks_usec()
	for i in 20:
		life._process(1.0 / 60.0)
		for g in life.walker_groups:
			g._process(1.0 / 60.0)
	var ms := (Time.get_ticks_usec() - t0) / 20000.0
	print("    life update: %.2f ms/frame" % ms)
	check(ms < 8.0, "traffic + pedestrians update in %.2f ms per frame" % ms)
