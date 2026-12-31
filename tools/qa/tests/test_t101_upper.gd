extends "res://tools/qa/test_case.gd"
## Taipei 101 upper floors: restaurant lift, 89F -> 88F stairs, damper (sway + wind simulator), exit lift O2,
## U1 to the 91F outdoor deck and to 101F, the stair to the Skyline 460 terrace.

func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var p := find_player()
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await frames(5)
	var damper := get_tree().get_first_node_in_group(&"t101_damper") as T101Damper
	check(damper != null, "tuned mass damper present")
	check(T101LiftPlan.shaft("R1").stops == [1, 85, 86], "restaurant lift R1 serves 1F, 85F, 86F")
	for f in [85, 86, 88, 89, 91, 101]:
		var n := T101TowerFloor.build(f)
		check(n.get_child_count() > 3, "%s builds" % T101Spec.floor_label(f))
		HeadlessMeshKeeper.free_offtree(n)
	# WP-238: a big picture stands clear of its frame (at 1.5 mm the two flickered from across the floor).
	for f in [35, 88, 89]:
		var n := T101TowerFloor.build(f)
		var prints := n.find_child("Prints", true, false) as MeshInstance3D
		check(prints != null and T101Prints.PROUD >= 0.006, "%s: its pictures stand %.0f mm out from their frames" % [T101Spec.floor_label(f), T101Prints.PROUD * 1000.0])
		HeadlessMeshKeeper.free_offtree(n)
	var sky := T101TowerFloor.build(T101Spec.SKYLINE_FLOOR)
	check(sky.name == "T_101RF", "101RF (Skyline 460) builds")
	HeadlessMeshKeeper.free_offtree(sky)

	# 89F: walk down the stairs to 88F.
	var y89 := T101Spec.elevation(89)
	var y88 := T101Spec.elevation(88)
	streamer.load_now(["T:88", "T:89", "T:90"])
	var foot := T101UpperFloors.STAIR_89_FOOT
	var run := roundi(T101Spec.storey_height(88) / T101Stairs.RISER) * T101Stairs.TREAD
	place_player(p, Vector3(foot.x, y89 + 0.95, foot.z - run - 1.2), Vector3(foot.x, y89 + 0.95, foot.z + 10.0))
	await frames(20)
	check(p.is_on_floor() and absf(p.global_position.y - 0.9 - y89) < 0.3, "standing on 89F at the top of the stairs (y %.2f)" % p.global_position.y)
	press("forward")
	await seconds(4.5)
	release("forward")
	await frames(10)
	check(absf(p.global_position.y - 0.9 - y88) < 0.35 and p.global_position.z > foot.z, "walked down to 88F (y %.2f, z %.2f)" % [p.global_position.y, p.global_position.z])

	# Damper: sways, and the wind simulator raises the amplitude.
	damper.set_process(true)
	await seconds(2.0)
	var d0 := damper.displacement()
	await seconds(1.5)
	check(damper.displacement().distance_to(d0) > 0.001, "damper sways")
	var amp0 := Vector2(damper.displacement().x, damper.displacement().z).length()
	while damper.wind_level != "typhoon":
		damper.next_wind_level()
	var peak := 0.0
	for i in 40:
		await seconds(0.25)
		peak = maxf(peak, Vector2(damper.displacement().x, damper.displacement().z).length())
	check(peak > 0.3 and peak <= T101Spec.TMD_MAX_SWING + 0.01, "typhoon setting swings the damper up to %.2f m (max 1.5 m)" % peak)

	# O2: 88F exit lift down to 5F.
	var o2 := T101Elevators.get_lift("O2")
	check(o2.stops.has(88) and o2.stops.has(5) and !o2.stops.has(89), "O2 is the 88F -> 5F exit lift")

	# U1: 89F -> 91F, out onto the outdoor deck.
	var u1 := T101Elevators.get_lift("U1")
	u1.request(89)
	check(await wait_until(func(): return u1.landing_open(89) > 0.95, 30.0), "U1 at 89F")
	var uc : Vector2 = u1.shaft.centre
	place_player(p, Vector3(uc.x, y89 + 0.9, uc.y), Vector3(uc.x - 5, y89 + 0.9, uc.y))
	await frames(10)
	check(T101Elevators.lift_containing(p) == u1, "inside U1")
	u1.request(91)
	await wait_until(func(): return u1.is_moving(), 12.0)
	check(await wait_until(func(): return u1.current_floor == 91 and u1.landing_open(91) > 0.95, 30.0), "U1 reaches 91F")
	var y91 := T101Spec.elevation(91)
	check(streamer.is_loaded("T:91"), "91F streamed in")
	# Walk from inside 91F out through the north door to the deck.
	place_player(p, Vector3(0, y91 + 0.95, -9.0), Vector3(0, y91 + 0.95, -30.0))
	await frames(10)
	press("forward")
	await seconds(2.5)
	release("forward")
	await frames(10)
	check(p.global_position.z < -T101Spec.TOP_SECTION_HALF - 1.0 and absf(p.global_position.y - 0.9 - y91) < 0.3, "out on the 91F deck (z %.1f)" % p.global_position.z)
	await seconds(2.0)
	check(streamer.is_loaded("T:91"), "91F stays loaded while on the deck")

	# U1 to 101F, then the stair to the roof terrace.
	var y101 := T101Spec.elevation(101)
	streamer.load_now(["T:101", "T:102"])
	var r := T101UpperFloors.STAIR_101
	var lane_a := r.position.x + 1.1
	place_player(p, Vector3(lane_a, y101 + 0.95, r.end.y - 1.0), Vector3(lane_a, y101 + 0.95, r.position.y - 10.0))
	await frames(20)
	check(p.is_on_floor(), "on 101F at the stair foot")
	press("forward")
	await seconds(3.5)
	release("forward")
	check(p.global_position.y > y101 + 0.9 + 3.0, "climbing the Skyline 460 stair (y %.2f)" % p.global_position.y)
	# Top: from the stair room out of the south door onto the terrace.
	var yd := T101Spec.SKYLINE_460_DECK
	place_player(p, Vector3(0, yd + 0.95, 4.5), Vector3(0, yd + 0.95, 20.0))
	await frames(10)
	press("forward")
	await seconds(1.5)
	release("forward")
	await frames(10)
	check(p.global_position.z > 6.6 and absf(p.global_position.y - 0.9 - yd) < 0.3, "out on the Skyline 460 terrace (z %.2f, y %.2f)" % [p.global_position.z, p.global_position.y])
	check(p.global_position.z < 8.0, "terrace glass balustrade holds the player (z %.2f)" % p.global_position.z)
