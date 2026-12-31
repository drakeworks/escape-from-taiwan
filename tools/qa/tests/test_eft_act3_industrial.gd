extends "res://tools/qa/test_case.gd"
## WP-079 stage 1: the shopping list (Act3Director, ZhongheIndustrial, DrivableCar's delivery body and lock;
## D-135).
## - Story mode: the yard's box truck is locked from the start of Act 3 ("Look at the truck"); mission
##   a3_industrial starts once the fireworks night is over, alongside the main beats.
## - The park: a3_industrial.01. The pump fills one jerry can at a time. The forklift needs its keys (office
##   desk; a3_industrial.03); with them the crate comes down and the battery is in it. The parts lie in the garage.
## - The truck fits what Zhen carries, says what is missing; with all three it runs and drives; driving it
##   completes the mission. It really drives (the delivery body on its wheels).
## - On a load: the crate, the pickups and the truck as the flags leave them. Free roam: the truck simply drives.

const SCENE := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const IN := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in",
	"a3_first_trade", "a3_trade_done"]
const NIGHT := ["a3_dusk", "a3_hives_lit", "a3_night_held", "a3_amy_met", "a3_fireworks_done"]


func _load(flags: Array) -> Act3Director:
	CogitoSceneManager.start_new_game(SCENE)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene("NewTaipeiLanding", 90.0)
	if root == null:
		return null
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var mm := get_node("/root/MissionManager")
	for f in flags:
		mm.set_flag(f, true)
	return get_tree().get_first_node_in_group(&"act3_director") as Act3Director


func _picked(id: StringName) -> bool:
	for n in get_tree().get_nodes_in_group(StringName("a3_pickup_" + String(id))):
		if is_instance_valid(n):
			n.queue_free()
			StoryKit.give(get_tree(), id, 1)
			return true
	return false


func _pickup_at(id: StringName) -> Vector3:
	for n in get_tree().get_nodes_in_group(StringName("a3_pickup_" + String(id))):
		if is_instance_valid(n):
			return (n as Node3D).global_position
	return Vector3.INF


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var mm := get_node("/root/MissionManager")

	# Before the fireworks night is over: the truck is locked, no shopping list yet.
	var d0 := await _load(IN)
	check(d0 != null, "New Taipei loads in story mode")
	if d0 == null:
		return
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(10.0)
	d0.evaluate()
	await wait_until(func(): return d0.stage == "dusk_wait", 15.0)
	var ind := get_tree().get_first_node_in_group(&"zhonghe_industrial") as ZhongheIndustrial
	check(ind.truck != null and ind.truck.body_kind == &"delivery" and ind.truck.locked_text == "Look at the truck"
			and !mm.is_active(Act3Director.MISSION_INDUSTRIAL) and d0.ind_stage == "",
		"Act 3 under way: the yard's box truck (delivery body) is locked; no shopping list before the fireworks night")
	var p := StoryKit.player(get_tree())
	ind.truck.interact(null)
	check(ind.truck.driver == null, "locked: looking at it does not get Zhen in")

	# After the night: the shopping list.
	var d := await _load(IN + NIGHT)
	d.evaluate()
	await wait_until(func(): return d.ind_stage == "shopping", 15.0)
	p = StoryKit.player(get_tree())
	ind = d.industry
	check(mm.is_active(Act3Director.MISSION_INDUSTRIAL) and d.stage == "fireworks_done" and d.ind_stage == "shopping"
			and d.pump != null and d.forklift != null and d.crate.global_position.distance_to(ZhongheIndustrial.BATTERY_SLOT) < 0.05
			and _pickup_at(&"forklift_keys").distance_to(ZhongheIndustrial.KEYS_SPOT) < 1.0
			and _pickup_at(&"truck_parts").distance_to(ZhongheIndustrial.STORY_POINTS["engine_parts"]) < 1.5,
		"'The Shopping List' begun: the pump, the forklift, the crate on the top rack, the keys on the office desk, the parts in the garage")
	await seconds(1.5)   # they lie where a hand can take them: from in front of the desk nothing is in the way
	for id in [&"forklift_keys", &"truck_parts"]:
		var at := _pickup_at(id)
		var item := get_tree().get_first_node_in_group("a3_pickup_" + String(id)) as Node3D
		var free := 0
		for a in 16:
			var eye := at + Vector3(cos(a * TAU / 16.0) * 1.1, 1.55 - at.y, sin(a * TAU / 16.0) * 1.1)
			var q := PhysicsRayQueryParameters3D.create(eye, at + (at - eye) * 0.05)   # (a hand past its middle: a key is flat)
			var hit := item.get_world_3d().direct_space_state.intersect_ray(q)
			if !hit.is_empty() and hit.collider == item:
				free += 1
		check(free >= 3, "%s can be seen and taken (from %d of 16 sides, %.2f m up)" % [id, free, at.y])
	p.global_position = Act3Director.PARK_AREA + Vector3(0, 0.5, 0)
	await wait_until(func(): return d.spoken.has("a3_industrial.01"), 10.0)
	await frames(10)
	# Fallen through the desk, they come back to it (0260: once in a dozen games they were gone).
	var keys := get_tree().get_first_node_in_group(&"a3_pickup_forklift_keys") as Node3D
	StoryKit.keep(keys, ZhongheIndustrial.KEYS_SPOT)
	keys.global_position += Vector3(0.0, -2.4, 0.3)
	await wait_until(func(): return keys.global_position.distance_to(ZhongheIndustrial.KEYS_SPOT) < 0.5, 6.0)
	check(keys.global_position.distance_to(ZhongheIndustrial.KEYS_SPOT) < 0.5, "keys that fell out of reach lie on the desk again (%.2f m off)" % keys.global_position.distance_to(ZhongheIndustrial.KEYS_SPOT))

	check(d.spoken.has("a3_industrial.01") and mm.get_flag("a3_park_seen", false) and mm.is_objective_done(Act3Director.MISSION_INDUSTRIAL, &"park"),
		"at the gantry: 'Fuel, engine parts, a truck that starts.' (a3_industrial.01)")

	# The pump.
	d.use_pump()
	d.use_pump()
	check(StoryKit.count(get_tree(), &"diesel_can") == 1, "the pump fills one jerry can, and no second while Zhen carries one")

	# The forklift.
	d.use_forklift()
	check(!mm.get_flag("a3_crate_down", false), "the forklift without its keys: nothing")
	_picked(&"forklift_keys")
	await wait_until(func(): return d.spoken.has("a3_industrial.03"), 5.0)
	d.use_forklift()
	await frames(5)
	check(d.spoken.has("a3_industrial.03") and mm.get_flag("a3_crate_down", false) and d.crate.global_position.distance_to(ZhongheIndustrial.CRATE_FLOOR) < 0.05
			and _pickup_at(&"truck_battery").distance_to(ZhongheIndustrial.BATTERY_FLOOR) < 1.0,
		"the keys ('Somebody left in a hurry.'); the forklift brings the crate down; the battery in it")

	# The truck: partial, then whole.
	d.fit_truck()
	var partial : bool = mm.get_flag("a3_truck_diesel", false) and !mm.get_flag("a3_truck_parts", false) and ind.truck.locked_text != "" and StoryKit.count(get_tree(), &"diesel_can") == 0
	check(partial and mm.is_objective_done(Act3Director.MISSION_INDUSTRIAL, &"diesel"),
		"with only the diesel: it is poured in, the truck still locked")
	_picked(&"truck_parts")
	_picked(&"truck_battery")
	d.fit_truck()
	await frames(3)
	check(mm.get_flag("a3_truck_ready", false) and ind.truck.locked_text == "" and ind.truck.interaction_text == "Drive"
			and StoryKit.count(get_tree(), &"truck_parts") == 0 and StoryKit.count(get_tree(), &"truck_battery") == 0,
		"the parts and the battery fitted: it runs ('Drive')")
	ind.truck.use_input_actions = false
	ind.truck.interact(null)
	await wait_until(func(): return d.ind_stage == "done", 5.0)
	check(ind.truck.driver == p and mm.get_flag("a3_truck_started", false) and mm.get_flag("a3_industrial_done", false) and d.ind_stage == "done",
		"in the driver's seat: 'The Shopping List' is done")
	var start := ind.truck.global_position
	ind.truck.throttle_input = 1.0
	await get_tree().create_timer(3.0).timeout
	ind.truck.throttle_input = 0.0
	var moved := ind.truck.global_position - start
	var cam := p.get_node_or_null("Neck/Head/Eyes/Camera") as Node3D
	var eye := ind.truck.global_transform.affine_inverse() * cam.global_position
	check(moved.z > 4.0 and absf(moved.x) < 1.5 and ind.truck.global_position.y > 0.47 and ind.truck.global_position.y < 0.6,
		"it drives: %.1f m north toward the yard's gate, on its wheels (y %.2f)" % [moved.z, ind.truck.global_position.y])
	check(eye.distance_to(ind.truck.seat) < 0.3 and eye.y > 0.85,
		"the driver's eye in the cab (%.2f, %.2f, %.2f)" % [eye.x, eye.y, eye.z])
	await frames(30)
	ind.truck.brake = 60.0
	await get_tree().create_timer(1.5).timeout
	check(ind.truck.exit(), "Zhen gets out of the truck")

	# On a load mid-list: the crate down, the battery there, the keys gone, diesel fitted.
	var d2 := await _load(IN + NIGHT + ["a3_park_seen", "a3_forklift_keys", "a3_crate_down", "a3_truck_diesel"])
	d2.evaluate()
	await wait_until(func(): return d2.ind_stage == "shopping", 15.0)
	check(d2.crate.global_position.distance_to(ZhongheIndustrial.CRATE_FLOOR) < 0.05 and _pickup_at(&"truck_battery") != Vector3.INF
			and _pickup_at(&"forklift_keys") == Vector3.INF and d2.industry.truck.locked_text != "" and d2.spoken.is_empty(),
		"a load mid-list: the crate down with the battery in it, no keys, the truck still locked, nothing said")
	d2.fit_truck()
	check(!mm.get_flag("a3_truck_ready", false) and mm.get_flag("a3_truck_diesel", false), "the diesel stays fitted across the load")

	# On a load when done: the truck drives.
	var d3 := await _load(IN + NIGHT + ["a3_park_seen", "a3_forklift_keys", "a3_crate_down", "a3_truck_diesel", "a3_truck_parts",
		"a3_truck_battery", "a3_truck_ready", "a3_truck_started", "a3_industrial_done"])
	d3.evaluate()
	await wait_until(func(): return d3.ind_stage == "done", 15.0)
	check(d3.industry.truck.locked_text == "" and d3.industry.truck.interaction_text == "Drive" and d3.pump != null and d3.crate == null and d3.spoken.is_empty(),
		"a load after the list: the truck drives, nothing placed but the diesel (Captain Chen wants it, WP-197), nothing said")
	var voiced := VoiceLibrary.stream("a3_industrial.01") != null and VoiceLibrary.stream("a3_industrial.03") != null
	check(voiced, "Zhen's two lines are voiced")

	# Free roam: no director, the truck simply drives.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await _load([])
	var ind4 := get_tree().get_first_node_in_group(&"zhonghe_industrial") as ZhongheIndustrial
	check(get_tree().get_first_node_in_group(&"act3_director") == null and ind4.truck.locked_text == "" and ind4.truck.interaction_text == "Drive",
		"free roam: no director; the truck drives")
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	StorySequence.fast = false
