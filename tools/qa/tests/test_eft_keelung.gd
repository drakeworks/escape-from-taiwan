extends "res://tools/qa/test_case.gd"
## WP-080 stage 1: Keelung, the road and the harbour head (KeelungRegion; Taipei's exit east; D-138).
## - Keelung is a region (arrival FreewayWest); Taipei lists the arrival back (EastFreeway); Taipei's exit east
##   opens with Act 3 (a2_done), by vehicle.
## - From Taipei by car: arrival on the freeway, on foot, facing east; the car Zhen came in parked by him.
## - Built: the jam, the containers, the infected zones, the Port Authority's floodlights, the signs (every
##   character in the font).
## - Solid underfoot: the freeway, the tunnel, the road, the plaza, the station's forecourt, the quays' walls'
##   strip, a lane; closed at its edges (the walls, the fence, the railing, the hoardings, the hills). The
##   Authority's gate and the Crew's fence open at stage 2 (test_eft_keelung_port), Rensan Road's barricade went
##   at stage 3 (test_eft_keelung_town); the counts include both stages.
## - The navigation mesh runs from the freeway through the tunnel to the plaza and the station.
## - The road back: on foot refused; by car, back to Taipei at Freeway 3's end, facing into the city.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _drive_into(car: DrivableCar, exit: TravelExit, p: Node3D) -> bool:
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	await frames(5)
	if car.driver == null:
		car.enter(p)
	await frames(5)
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	car.linear_velocity = Vector3.ZERO
	return await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)


func _find_car(n: Node) -> DrivableCar:
	if n is DrivableCar:
		return n
	for c in n.get_children():
		var f := _find_car(c)
		if f:
			return f
	return null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	Travel.force_event = "quiet"
	Damageable.god_mode = true
	var kd := RegionManager.get_definition(&"keelung")
	var td := RegionManager.get_definition(&"taipei")
	check(kd != null and kd.default_connector == &"FreewayWest" and kd.neighbours.has(&"taipei") and td.has_connector(&"EastFreeway"),
		"Keelung is a region (arrival FreewayWest); Taipei has the arrival back (EastFreeway)")
	CogitoSceneManager.start_new_game(TAIPEI)
	var tp := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(tp != null, "Taipei loads")
	if tp == null:
		return
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var east : TravelExit = tp.get_node("ExitEastKeelung")
	check(east.required_flag == "a2_done" and east.requires_vehicle and east.arrival_connector == &"FreewayWest", "Taipei's exit east: from Act 3, by vehicle, arriving at FreewayWest")
	mm.set_flag("a2_done", true)
	var car := _find_car(get_tree().current_scene)
	car.use_input_actions = false
	var offered := await _drive_into(car, east, p)
	check(offered and DialogueBox.current(get_tree()).dialogue.current.text.contains("Keelung"), "by car to the freeway's end: the journey to Keelung is offered")
	if !offered:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var kl := await wait_for_scene("KeelungRegion", 120.0)
	await frames(30)
	check(kl != null and RegionManager.current_id == &"keelung", "Keelung loads")
	if kl == null:
		return
	pop = PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	p = StoryKit.player(get_tree())
	var on_foot : bool = !p.has_meta(&"in_vehicle") or p.get_meta(&"in_vehicle") == null
	check(p.global_position.distance_to(KeelungRegion.ARRIVAL) < 2.0 and (-p.global_transform.basis.z).x > 0.9 and on_foot
			and k.car != null and k.car.global_position.distance_to(KeelungRegion.CAR_POS) < 1.5,
		"arrival on the freeway, on foot, facing east to the tunnel; the car Zhen came in by him (%s)" % p.global_position)

	# Built.
	var missing := []
	for l in k.labels + [k.exit.label]:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	# (Stage 2, 0126, added the port's: 8 more containers, 6 more zones; WP-152 stage 2, 0203, the service area's zone.)
	check(k.jam_cars == KeelungRegion.JAM.size() and k.containers.size() == 26 and k.zones.size() == 20 and k.floodlights == 7 and missing.is_empty() and k.labels.size() >= 18,
		"built: %d abandoned cars, %d containers, %d infected zones, %d floodlights, %d sign labels (missing in the font: %s)"
			% [k.jam_cars, k.containers.size(), k.zones.size(), k.floodlights, k.labels.size(), missing])

	# Solid underfoot.
	var space := p.get_world_3d().direct_space_state
	var bad := []
	for pr in [["the freeway", -459.0, -3.0, 5.0], ["the tunnel", -260.0, 0.0, 6.0], ["the road", -100.0, 0.0, 5.0], ["the plaza", 0.0, -22.0, 5.0],
			["the station's forecourt", -64.0, 12.0, 5.0], ["by the Authority's wall", -130.0, -14.5, 5.0], ["a lane", -22.0, 100.0, 5.0]]:
		var q := PhysicsRayQueryParameters3D.create(Vector3(pr[1], pr[3], pr[2]), Vector3(pr[1], -6.0, pr[2]))
		q.exclude = [p.get_rid(), k.car.get_rid()]
		var h := space.intersect_ray(q)
		if h.is_empty() or absf((h.position as Vector3).y) > 0.12:
			bad.append("%s %s" % [pr[0], (h.position as Vector3).y if !h.is_empty() else "none"])
	check(bad.is_empty(), "solid underfoot: the freeway, the tunnel, the road, the plaza, the forecourt, by the wall, a lane %s" % [bad])
	var open := []
	for e in [["the freeway's end", Vector3(-550, 1, 0), Vector3(-570, 1, 0)], ["the sound barrier", Vector3(-450, 1, 9), Vector3(-450, 1, 20)],
			["the Authority's wall", Vector3(-130, 1, -12), Vector3(-130, 1, -25)],
			["the Crew's fence", Vector3(80, 1, -12), Vector3(80, 1, -25)], ["the plaza's railing", Vector3(0, 0.5, -25), Vector3(0, 0.5, -35)],
			["the south edge", Vector3(-22, 1, 110), Vector3(-22, 1, 140)],
			["the sign's hill", Vector3(140, 1, 0), Vector3(160, 1, 0)], ["the tunnel's wall", Vector3(-260, 1, 0), Vector3(-260, 1, 10)]]:
		var q := PhysicsRayQueryParameters3D.create(e[1], e[2])
		q.exclude = [p.get_rid(), k.car.get_rid()]
		if space.intersect_ray(q).is_empty():
			open.append(e[0])
	check(open.is_empty(), "closed at its edges %s" % [open])

	# The navigation mesh.
	if !k.navigation.is_baked:
		await k.navigation.navigation_ready
	var map := p.get_world_3d().navigation_map
	await wait_until(func(): return NavigationServer3D.map_get_path(map, Vector3(-540.0, 0.0, 0.0), Vector3(-500.0, 0.0, 0.0), true).size() > 0, 15.0)
	var reach := []
	for goal in [["the plaza", Vector3(0.0, 0.0, -22.0)], ["the station's forecourt", Vector3(-64.0, 0.0, 12.0)]]:
		var path := NavigationServer3D.map_get_path(map, Vector3(-540.0, 0.0, 0.0), goal[1], true)
		var off : float = path[path.size() - 1].distance_to(goal[1]) if path.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s %.1f m off" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh runs from the freeway through the tunnel to the plaza and the station %s" % [reach])

	# The road back.
	Travel.last_refusal = ""
	p.global_position = k.exit.global_position
	await wait_until(func(): return Travel.last_refusal != "", 3.0)
	check(Travel.last_refusal.contains("need a vehicle"), "the road back on foot: refused")
	p.global_position = k.exit.global_position + Vector3(14.0, 0, 0)
	await seconds(0.6)
	k.car.use_input_actions = false
	var back := await _drive_into(k.car, k.exit, p)
	check(back and DialogueBox.current(get_tree()).dialogue.current.text.contains("Taipei"), "by car: the road back to Taipei is offered")
	if !back:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var tp2 := await wait_for_scene("TaipeiRegion", 120.0)
	await frames(30)
	p = StoryKit.player(get_tree())
	check(tp2 != null and RegionManager.current_id == &"taipei" and p.global_position.distance_to(Vector3(676.0, 1.0, 75.0)) < 2.0 and (-p.global_transform.basis.z).x < -0.9,
		"back in Taipei at Freeway 3's end, facing west into the city (%s)" % p.global_position)
	Travel.force_event = ""
	Damageable.god_mode = false
	GameMode.set_mode(GameMode.Mode.STORY)
