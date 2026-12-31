extends "res://tools/qa/test_case.gd"
## WP-065 stage 2 (D-159): vehicles go where they are driven (Vehicles).
## - Taipei's car driven west: offered as "Go (drive)"; it arrives with Zhen at the foot of the Fuhe Bridge,
##   parked beside him on the ground, facing his way, staying put, and drivable there.
## - Saved there; back to Taipei on foot: the car is not in its Xinyi South lot (stowed: hidden, no collision).
## - The save loaded: in New Taipei with the car where it stood.
## - Driven back to Taipei: the same car (Xinyi South's own node), parked by Xinyi Road's west end; no copy.
## - Keelung: the car arriving takes the stand-in's place (the stand-in itself: same body).
## - Tamsui: a sedan arriving where the stand-in is a truck parks in its place; the truck goes.
## - Every road arrival (eight in five regions) has a free parking spot for a car and for a truck.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_vehicles"
const ID := &"taipei/Car"
## The connectors a road arrives at (exits' arrival_connector), per region.
const ARRIVALS := [[&"tamsui", [&"TamsuiStation"]], [&"keelung", [&"FreewayWest"]], [&"songshan", [&"DunhuaNorth"]],
	[&"new_taipei", [&"FuheBridgeEnd", &"ZhulinRoadNorth"]], [&"taipei", [&"WestXinyiRd", &"EastFreeway", &"KeelungRdNorth"]]]


func _drive_into(car: DrivableCar, exit: TravelExit, p: Node3D) -> bool:
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	await frames(5)
	if car.driver == null:
		car.enter(p)
	await frames(5)
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	car.linear_velocity = Vector3.ZERO
	return await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)


func _arrive(scene_name: String) -> Node:
	var done := [false]
	var cb := func(_r): done[0] = true
	Vehicles.synced.connect(cb)
	var s := await wait_for_scene(scene_name, 120.0)
	await wait_until(func(): return done[0], 10.0)
	Vehicles.synced.disconnect(cb)
	await frames(10)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	return s


func _on_ground(car: DrivableCar) -> bool:
	var q := PhysicsRayQueryParameters3D.create(car.global_position + Vector3(0, 0.5, 0), car.global_position + Vector3(0, -3.0, 0), 1, [car.get_rid()])
	return !car.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	Travel.force_event = "quiet"
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await _arrive("TaipeiRegion") as TaipeiRegion
	var mm := get_node("/root/MissionManager")
	mm.set_flag("a2_done", true)
	var p := StoryKit.player(get_tree())
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var west : TravelExit = region.get_node("ExitWestXinyiRd")
	region.get_node("Lighting").call("set_time_of_day", 10.0)
	var offered := await _drive_into(xs.car, west, p)
	var choice : String = DialogueBox.current(get_tree()).choice_texts()[0] if offered else ""
	check(offered and choice.ends_with("Go (drive)") and Vehicles.records.is_empty(), "Taipei's car driven into the road west: '%s'" % choice)
	if !offered:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)

	# New Taipei: the car arrives with Zhen.
	await _arrive("NewTaipeiLanding")
	p = StoryKit.player(get_tree())
	var car := Vehicles.find(ID)
	var rec : Dictionary = Vehicles.records.get(ID, {})
	check(car != null and !car.stowed and car.body_kind == &"sedan" and rec.get("region", "") == "new_taipei" and Vehicles.last_sync.get(ID, "") == "spawned",
		"in New Taipei: Taipei's car arrived with Zhen (%s)" % [Vehicles.last_sync])
	if car == null:
		return
	var d := car.global_position.distance_to(p.global_position)
	var face := car.global_transform.basis.z.dot(-p.global_transform.basis.z)
	var at0 := car.global_position
	await seconds(1.5)
	check(d > 2.5 and d < 12.0 and face > 0.9 and _on_ground(car) and car.global_position.distance_to(at0) < 0.8,
		"parked beside him (%.1f m), facing his way (%.2f), on the ground and staying put (moved %.2f m)" % [d, face, car.global_position.distance_to(at0)])
	var got_in := car.enter(p)
	await frames(3)
	var driving : bool = p.has_meta(&"in_vehicle") and p.get_meta(&"in_vehicle") == car
	var got_out := car.exit()
	await frames(3)
	check(got_in and driving and got_out, "drivable in New Taipei: in and out")
	var parked := car.global_position
	CogitoSceneManager.save_game(SLOT)
	var ext : Dictionary = CogitoPlayerState.load_from_slot(SLOT).extension_data
	check(ext.has("vehicles") and (ext.vehicles as Dictionary).has(ID) and ext.vehicles[ID].region == "new_taipei" and (ext.vehicles[ID].pos as Array).size() == 3,
		"saved in New Taipei: the record (region, position) is in the save")

	# Back to Taipei on foot: the car is not there.
	RegionManager.travel_to(&"taipei", &"WestXinyiRd")
	region = await _arrive("TaipeiRegion") as TaipeiRegion
	xs = region.find_child("XinyiSouth", true, false) as XinyiSouth
	check(xs.car.stowed and !xs.car.visible and xs.car.collision_layer == 0 and !xs.car.is_in_group("interactable") and Vehicles.last_sync.get(ID, "") == "stowed",
		"back in Taipei on foot: the car is not in its Xinyi South lot (stowed)")

	# The save, loaded: the car where it stood in New Taipei.
	CogitoSceneManager.load_game(SLOT)
	await _arrive("NewTaipeiLanding")
	car = Vehicles.find(ID)
	check(car != null and !car.stowed and car.global_position.distance_to(parked) < 0.8,
		"the save loaded: in New Taipei, the car where it stood (%.2f m off)" % [car.global_position.distance_to(parked) if car else -1.0])
	if car == null:
		return

	# Driven back: the same car, Xinyi South's own node, by Xinyi Road's west end.
	p = StoryKit.player(get_tree())
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	offered = await _drive_into(car, landing.exit, p)
	check(offered, "in the car at the bridge: the road back is offered")
	if !offered:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	region = await _arrive("TaipeiRegion") as TaipeiRegion
	xs = region.find_child("XinyiSouth", true, false) as XinyiSouth
	p = StoryKit.player(get_tree())
	var sedans := Vehicles.in_scene().filter(func(c): return !c.stowed and c.body_kind == &"sedan")
	var d2 := xs.car.global_position.distance_to(p.global_position)
	check(!xs.car.stowed and Vehicles.find(ID) == xs.car and d2 < 12.0 and _on_ground(xs.car) and sedans.size() == 1 and Vehicles.last_sync.get(ID, "") == "parked"
			and xs.car.global_position.distance_to(XinyiSouth.CAR_POS) > 50.0,
		"driven back to Taipei: Xinyi South's own car, parked by Xinyi Road's west end (%.1f m from Zhen), no copy" % d2)

	# Keelung: the arriving car is the stand-in (same body).
	Vehicles.depart(xs.car, &"keelung", &"FreewayWest")
	RegionManager.travel_to(&"keelung", &"FreewayWest")
	await _arrive("KeelungRegion")
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var visible_cars := Vehicles.in_scene().filter(func(c): return !c.stowed)
	check(k.car.vehicle_id == ID and !k.car.stowed and Vehicles.last_sync.get(ID, "") == "adopted" and visible_cars.size() == 1
			and k.car.global_position.distance_to(KeelungRegion.CAR_POS) < 1.5,
		"Keelung: the car driven there takes the stand-in's place (one car, at the arrival)")

	# Tamsui: a sedan arriving where the stand-in is a truck.
	Vehicles.depart(k.car, &"tamsui", &"TamsuiStation")
	RegionManager.travel_to(&"tamsui", &"TamsuiStation")
	await _arrive("TamsuiRegion")
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	car = Vehicles.find(ID)
	check(car != null and car != t.truck and car.body_kind == &"sedan" and t.truck.stowed and Vehicles.last_sync.get(ID, "") == "spawned"
			and car.global_position.distance_to(TamsuiRegion.TRUCK_POS) < 1.5,
		"Tamsui: the sedan parks where the stand-in truck stood; the truck goes")

	# Every road arrival has room for both bodies.
	var missing := []
	for pair in ARRIVALS:
		if RegionManager.current_id != pair[0]:
			RegionManager.travel_to(pair[0], pair[1][0])
			await _arrive(RegionManager.get_definition(pair[0]).scene_path.get_file().get_basename().to_pascal_case())
		for c in pair[1]:
			for kind in [&"sedan", &"delivery"]:
				var probe := DrivableCar.new()
				probe.body_kind = kind
				get_tree().current_scene.add_child(probe)
				probe.global_position = Vector3(0, -500, 0)
				await frames(2)
				if Vehicles.park(c, probe) == null:
					missing.append("%s/%s %s" % [pair[0], c, kind])
				probe.free()
	check(missing.is_empty(), "every road arrival (8, in five regions) has a parking spot for a car and a truck %s" % [missing])

	Travel.force_event = ""
	Damageable.god_mode = false
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)
