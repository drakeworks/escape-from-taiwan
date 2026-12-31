extends "res://tools/qa/test_case.gd"
## Taipei 101 office tower: floor configuration, representative floors, sky lobbies, conference floor,
## mechanical floors unreachable, and a zoned trip 1F -> S1 -> Sky Lobby 35F -> M1 -> 45F.

func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var p := find_player()
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await frames(5)
	check(T101Offices.floor_plan(20).variant == "open_plan" and T101Offices.floor_plan(20).detail, "20F is the detailed open-plan floor (config)")
	check(T101Offices.floor_plan(45).variant == "cellular", "45F is cellular (config)")
	check(T101Offices.floor_plan(70).variant == "trading", "70F is a trading floor (config)")
	check(T101Offices.floor_plan(12).variant == "vacant", "12F is vacant (config)")
	check(T101Offices.floor_plan(30).variant != "trading", "no trading floors below 59F")
	var variants := {}
	for f in range(6, 85):
		if T101Spec.zone_of(f).begins_with("office"):
			variants[T101Offices.floor_plan(f).variant] = true
	check(variants.size() >= 3, "office floors use several layouts (%s)" % [variants.keys()])
	var worst := 0.0
	for f in [20, 45, 70, 12, 35, 36, 59, 60, 77]:
		var t0 := Time.get_ticks_usec()
		var n := T101TowerFloor.build(f)
		worst = maxf(worst, (Time.get_ticks_usec() - t0) / 1000.0)
		if f == 20:
			check(_count(n, "office_station") > 60, "20F has workstations (%d)" % _count(n, "office_station"))
		if f == 36:
			check(_count(n, "hall_seat") > 100, "36F conference hall has seating (%d)" % _count(n, "hall_seat"))
		HeadlessMeshKeeper.free_offtree(n)
	check(worst < 150.0, "office floors build quickly (worst %.0f ms)" % worst)
	# 33F is Penglai's (WP-232, T101Penglai): what the story sends Zhen for lies in the rooms it should.
	T101TowerFloor.special_fits[T101Penglai.FLOOR] = T101Penglai.fit
	var pb := T101TowerFloor.build(T101Penglai.FLOOR)
	var inside := func(r: Rect2, at: Vector3) -> bool: return r.has_point(Vector2(at.x, at.z))
	var labels := pb.find_children("*", "Label3D", true, false).map(func(l: Label3D) -> String: return l.text)
	check(inside.call(T101Penglai.COLD, T101Penglai.COLD_FRIDGE) and inside.call(T101Penglai.BOSS, T101Penglai.RECORDS) and labels.any(func(t: String) -> bool: return "Laboratory" in t) and labels.any(func(t: String) -> bool: return "Chief executive" in t),
		"33F, Penglai's: the doses in the cold room, the records in the chief executive's office, the lab and the office named")
	HeadlessMeshKeeper.free_offtree(pb)
	for f in [34, 42, 50, 58, 66, 74, 82]:
		check(T101Spec.is_mechanical(f) and T101LiftPlan.shafts_stopping_at(f).filter(func(s): return s.public).is_empty(), "mechanical %dF has no public lift stop" % f)

	# Zoned trip: 1F -> S1 -> 35F, change to M1 -> 45F.
	var s1 := T101Elevators.get_lift("S1")
	var c : Vector2 = s1.shaft.centre
	s1.request(1)
	check(await wait_until(func(): return s1.landing_open(1) > 0.95, 6.0), "S1 open at 1F")
	place_player(p, Vector3(c.x, 0.9, c.y), Vector3(c.x + 5, 0.9, c.y))
	await frames(10)
	s1.request(35)
	await wait_until(func(): return s1.is_moving(), 12.0)
	tap("t101_skip")
	check(await wait_until(func(): return s1.current_floor == 35 and s1.landing_open(35) > 0.95, 40.0), "S1 reaches Sky Lobby 35F")
	check(streamer.is_loaded("T:35"), "sky lobby streamed in")
	var m1 := T101Elevators.get_lift("M1")
	m1.request(35)
	check(await wait_until(func(): return m1.landing_open(35) > 0.95, 40.0), "M1 waiting at 35F")
	var mc : Vector2 = m1.shaft.centre
	place_player(p, Vector3(mc.x, T101Spec.elevation(35) + 0.9, mc.y), Vector3(mc.x + 5, T101Spec.elevation(35) + 0.9, mc.y))
	await frames(10)
	check(T101Elevators.lift_containing(p) == m1, "transferred into M1")
	m1.request(45)
	await wait_until(func(): return m1.is_moving(), 12.0)
	tap("t101_skip")
	check(await wait_until(func(): return m1.current_floor == 45 and m1.landing_open(45) > 0.95, 40.0), "M1 reaches 45F")
	await frames(20)
	check(absf(p.global_position.y - 0.9 - T101Spec.elevation(45)) < 0.3 and streamer.is_loaded("T:45"), "player on 45F")
	# Out of the cab, straight ahead is the lobby's glass wall; the doors are in the middle (z = 0).
	p.rotation.y = -PI * 0.5
	press("forward")
	await seconds(1.5)
	release("forward")
	check(p.global_position.x < T101Spec.CORE_HALF + T101Offices.LOBBY_DEPTH, "glass lobby wall stops the player away from the doors")
	place_player(p, Vector3(T101Spec.CORE_HALF + 2.0, p.global_position.y, 0.0), Vector3(30.0, p.global_position.y, 0.0))
	await frames(5)
	press("forward")
	await seconds(2.0)
	release("forward")
	check(p.global_position.x > T101Spec.CORE_HALF + T101Offices.LOBBY_DEPTH + 0.3, "walked through the lobby doors into the office (x %.1f)" % p.global_position.x)


## How many copies of the street kit's part [param name] stand on the floor [param root].
func _count(root: Node, part: String) -> int:
	var n := 0
	for m : MultiMeshInstance3D in root.find_children("Fit_%s_*" % part, "MultiMeshInstance3D", true, false):
		if m.visibility_range_begin < 1.0:
			n += m.multimesh.instance_count
	return n
