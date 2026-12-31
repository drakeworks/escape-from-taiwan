extends "res://tools/qa/test_case.gd"
## WP-058 stage 1 (D-160): vehicle fuel.
## - Taipei's car: a 40 L petrol tank holding 20 L; the dash gauge shows it while driving; driving burns
##   1 L per km; an empty tank kills the engine and the car will not pull.
## - A fuel can carried refuels it (E: "Refuel (fuel can, 5 L)"), only while there is room and a can.
## - The road west refuses a car without the fuel for it (0.5 h x 6 L/h); with it, the journey burns 3 L and
##   New Taipei gets the car with what is left; saved and loaded.
## - Keelung's and Tamsui's pumps: on the ground with room around them; they fill a vehicle's tank, then cans
##   (a fuel can, a diesel can), then say Zhen carries what they fill; what is left in them is saved.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_fuel"
const ID := &"taipei/Car"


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


func _drive_into(car: DrivableCar, exit: TravelExit, p: Node3D) -> bool:
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	await frames(5)
	if car.driver == null:
		car.enter(p)
	await frames(5)
	car.global_position = exit.global_position + Vector3(0, -0.6, 0)
	car.linear_velocity = Vector3.ZERO
	return await wait_until(func(): return DialogueBox.current(get_tree()) != null or Travel.last_refusal != "", 4.0)


func _pump_ok(pump: FuelPump) -> bool:
	var space := pump.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(pump.global_position + Vector3(0, 0.5, 0), pump.global_position + Vector3(0, -1.0, 0), 1, [pump.get_rid()])
	var q := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.6, 1.6, 3.4)
	q.shape = box
	q.transform = Transform3D(pump.global_transform.basis, pump.global_position + Vector3(0, 1.1, 0))
	q.collision_mask = 1
	q.exclude = [pump.get_rid()]
	var p := StoryKit.player(get_tree()) as CollisionObject3D
	if p:
		q.exclude.append(p.get_rid())
	return !space.intersect_ray(ray).is_empty() and space.intersect_shape(q, 1).is_empty()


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
	region.get_node("Lighting").call("set_time_of_day", 10.0)
	var p := StoryKit.player(get_tree())
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var car := xs.car
	check(car.fuel == 20.0 and car.tank() == 40.0 and car.fuel_kind() == &"petrol" and !car.gauge.visible,
		"Taipei's car: %s in a 40 L petrol tank" % car.gauge_text())

	# Driving burns fuel by distance.
	car.use_input_actions = false
	car.enter(p)
	await frames(3)
	var shown : String = car.gauge.text
	var gauge_on : bool = car.gauge.visible
	var start := car.global_position
	var f0 := car.fuel
	car.throttle_input = 1.0
	await seconds(3.0)
	car.throttle_input = 0.0
	car.handbrake = true
	await seconds(1.5)
	car.handbrake = false
	var driven := Vector2(car.global_position.x - start.x, car.global_position.z - start.z).length()
	var used := f0 - car.fuel
	check(gauge_on and shown.begins_with("FUEL  20 / 40 L") and driven > 10.0 and absf(used - driven / 1000.0) < 0.03,
		"the dash reads '%s'; %.0f m driven burned %.3f L (1 L/km)" % [shown, driven, used])

	# An empty tank.
	car.fuel = 0.0
	car.throttle_input = 1.0
	await seconds(2.0)
	var dead : bool = !car.engine_on and car.fuel == 0.0 and car.speed_kmh() < 3.0
	car.throttle_input = 0.0
	check(dead, "run dry: the engine dies and the car does not pull (%.1f km/h)" % car.speed_kmh())

	# A fuel can.
	var pre := car.global_position
	var out := car.exit()
	await seconds(0.6)
	var stayed := car.global_position.distance_to(pre) < 0.3
	var no_can_prompt := car.alt_text
	StoryKit.give(get_tree(), &"fuel_can", 1)
	await seconds(0.6)
	var prompt := car.alt_text
	car.interact_alt(null)
	await seconds(0.6)
	check(out and stayed, "getting out leaves the car where it stood (it was thrown into the air before 0147)")
	check(no_can_prompt == "" and prompt == "Refuel (fuel can, 5 L)" and absf(car.fuel - 5.0) < 0.01 and StoryKit.count(get_tree(), &"fuel_can") == 0 and car.alt_text == "",
		"a fuel can: '%s' (none without one); 5 L in, the can used, the prompt gone" % prompt)

	# The road west: refused short of fuel, then driven with it.
	var west : TravelExit = region.get_node("ExitWestXinyiRd")
	car.fuel = 2.0
	Travel.last_refusal = ""
	await _drive_into(car, west, p)
	var refusal := Travel.last_refusal
	check(refusal.contains("not enough fuel") and refusal.contains("3 L") and DialogueBox.current(get_tree()) == null,
		"short of fuel, the road west refuses: '%s'" % refusal)
	car.global_position = west.global_position + Vector3(30, -0.6, 0)
	await seconds(1.0)
	car.fuel = 10.0
	Travel.last_refusal = ""
	var offered := await _drive_into(car, west, p)
	check(offered and DialogueBox.current(get_tree()) != null, "with 10 L it is offered")
	if DialogueBox.current(get_tree()) == null:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	await _arrive("NewTaipeiLanding")
	var c2 := Vehicles.find(ID)
	check(c2 != null and absf(c2.fuel - 7.0) < 0.05, "in New Taipei the car has %.2f L (10 less the road's 3)" % [c2.fuel if c2 else -1.0])
	if c2 == null:
		return
	CogitoSceneManager.save_game(SLOT)
	c2.fuel = 1.0
	CogitoSceneManager.load_game(SLOT)
	await _arrive("NewTaipeiLanding")
	c2 = Vehicles.find(ID)
	check(c2 != null and absf(c2.fuel - 7.0) < 0.05, "saved and loaded: %.2f L" % [c2.fuel if c2 else -1.0])

	# Keelung's pump.
	Vehicles.depart(c2, &"keelung", &"FreewayWest")
	RegionManager.travel_to(&"keelung", &"FreewayWest")
	await _arrive("KeelungRegion")
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var kp := k.pump
	check(kp != null and _pump_ok(kp), "Keelung: a fuel pump on the freeway's shoulder, on the ground with room around it")
	var kc := k.car
	kc.global_position = kp.global_position + kp.global_transform.basis.z * 0.0 + Vector3(0, 0.9, 5.0)
	kc.linear_velocity = Vector3.ZERO
	await seconds(1.0)
	var t1 := kp.interaction_text
	kp.interact(null)
	var full := absf(kc.fuel - kc.tank()) < 0.01
	var petrol_after := kp.petrol
	await seconds(0.6)
	var t2 := kp.interaction_text
	kp.interact(null)
	await seconds(0.6)
	var t3 := kp.interaction_text
	kp.interact(null)
	await seconds(0.6)
	var t4 := kp.interaction_text
	kp.interact(null)
	check(t1 == "Fill the tank (hand pump)" and full and absf(petrol_after - (80.0 - 33.0)) < 0.1 and t2 == "Fill a fuel can" and t3 == "Fill a diesel can" and t4 == "Fuel pump"
			and StoryKit.count(get_tree(), &"fuel_can") == 1 and StoryKit.count(get_tree(), &"diesel_can") == 1 and absf(kp.petrol - 42.0) < 0.1 and absf(kp.diesel - 60.0) < 0.1,
		"the pump: '%s' (the tank full, 33 L), '%s', '%s', then '%s'; left %.0f L petrol, %.0f L diesel" % [t1, t2, t3, t4, kp.petrol, kp.diesel])
	CogitoSceneManager.save_game(SLOT)
	kp.petrol = 0.0
	CogitoSceneManager.load_game(SLOT)
	await _arrive("KeelungRegion")
	k = get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	check(absf(k.pump.petrol - 42.0) < 0.1 and absf(k.pump.diesel - 60.0) < 0.1, "what is left in the pump is saved (%.0f L petrol)" % k.pump.petrol)

	# Tamsui's pump.
	RegionManager.travel_to(&"tamsui", &"TamsuiStation")
	await _arrive("TamsuiRegion")
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	check(t.pump != null and _pump_ok(t.pump) and t.pump.global_position.distance_to(TamsuiRegion.TRUCK_POS) < FuelPump.REACH + 6.0,
		"Tamsui: a fuel pump on the pavement by the arrival, on the ground with room around it")

	Travel.force_event = ""
	Damageable.god_mode = false
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)
