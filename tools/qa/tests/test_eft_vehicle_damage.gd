extends "res://tools/qa/test_case.gd"
## WP-058 stage 2 (D-161): vehicle damage and repair.
## - Taipei's car starts at 85 % engine (the dash shows it); the new items exist and are in the garage,
##   car-boot and industrial loot.
## - A crash into a wall dents the engine; a hard stop against a person (kinematic) does not; a bullet does.
## - A weak engine pulls less; a flat tyre caps the speed; a dead engine will not run; smoke under 40 %.
## - Repairs (E): a tyre repair kit fixes a flat (a quarter of an hour); car parts and a toolbox add 50 %
##   (the parts used, the toolbox kept); no toolbox, no engine repair.
## - Engine and tyres are saved.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_vehicle_damage"
const START := Vector3(-610.0, 0.9, 75.0)   # Xinyi Road, the west end: open, east-west

var car : DrivableCar
var p : Node3D


## From rest at START facing east, full throttle for [param t] s: the speed reached (km/h).
func _run_up(t: float) -> float:
	car.global_position = START
	car.global_rotation = Vector3(0, PI * 0.5, 0)
	car.linear_velocity = Vector3.ZERO
	car.angular_velocity = Vector3.ZERO
	car.throttle_input = 0.0
	car.handbrake = true
	await seconds(0.6)
	car.handbrake = false
	car.throttle_input = 1.0
	await seconds(t)
	var v := car.speed_kmh()
	car.throttle_input = 0.0
	return v


func _block(body: PhysicsBody3D, at: Vector3) -> PhysicsBody3D:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 3.0, 14.0)
	cs.shape = bs
	body.add_child(cs)
	get_tree().current_scene.add_child(body)
	body.global_position = at
	return body


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	p = StoryKit.player(get_tree())
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	car = xs.car
	car.use_input_actions = false
	car.fuel = 40.0
	var items_ok := ItemDatabase.get_item(&"car_parts") != null and ItemDatabase.get_item(&"toolbox") != null and ItemDatabase.get_item(&"tyre_repair_kit") != null
	var tables := []
	for t in ["garage", "car_boot", "industrial"]:
		var lt := load("res://game/items/loot_tables/%s.tres" % t) as LootTable
		var ids := lt.entries.map(func(e): return String(e.item_id))
		tables.append(ids.has("car_parts") or ids.has("toolbox") or ids.has("tyre_repair_kit"))
	car.enter(p)
	await frames(3)
	check(car.engine == 85.0 and !car.has_flat() and car.gauge.text.contains("ENGINE 85 %") and items_ok and !tables.has(false),
		"Taipei's car: engine 85 % on the dash; car parts, a toolbox and a tyre repair kit exist and are in garage, car-boot and industrial loot")

	# A crash into a wall.
	await _run_up(0.1)
	car.engine = 100.0
	var wall := _block(StaticBody3D.new(), START + Vector3(45.0, 1.5, 0))
	car.throttle_input = 1.0
	await wait_until(func(): return car.last_crash > 0.0, 8.0)
	car.throttle_input = 0.0
	var crash := car.last_crash
	check(crash > DrivableCar.CRASH_FROM and car.engine < 100.0 - 10.0, "a crash into a wall at speed (%.1f m/s lost): engine %d %%" % [crash, roundi(car.engine)])
	wall.queue_free()

	# A hard stop against a person: no damage.
	car.engine = 100.0
	car.flats = [false, false, false, false]
	car._apply_damage_look()
	await _run_up(0.1)
	car.last_crash = 0.0
	var body := CharacterBody3D.new()
	body.collision_layer = 8
	var person := _block(body, START + Vector3(40.0, 1.5, 0))
	car.throttle_input = 1.0
	await seconds(5.0)
	car.throttle_input = 0.0
	check(car.engine == 100.0 and car.last_crash == 0.0 and car.global_position.x < person.global_position.x,
		"into a person (a kinematic body): stopped, no damage (engine %d %%)" % roundi(car.engine))
	person.queue_free()

	# A bullet.
	var hit := Damageable.on(car)
	var got := Damageable.deal(car, DamageInfo.new(20.0, DamageInfo.Type.BULLET))
	check(hit is VehicleHit and absf(got - 8.0) < 0.01 and absf(car.engine - 92.0) < 0.01, "a bullet (20): engine -8 %% (%d %%)" % roundi(car.engine))

	# Effects.
	car.engine = 100.0
	var full := await _run_up(3.0)
	car.engine = 20.0
	car._apply_damage_look()
	var weak := await _run_up(3.0)
	var smoking := car.smoke.emitting
	car.engine = 100.0
	car.flatten(0)
	var flat := await _run_up(7.0)
	car.flats = [false, false, false, false]
	car._apply_damage_look()
	var good := await _run_up(7.0)
	check(weak < full * 0.85 and smoking and flat <= DrivableCar.FLAT_CAP + 4.0 and good > DrivableCar.FLAT_CAP + 10.0,
		"in 3 s: %.0f km/h at 100 %%, %.0f at 20 %% (smoking); in 7 s a flat holds it to %.0f (%.0f with four good tyres)" % [full, weak, flat, good])
	car.engine = 0.0
	var dead := await _run_up(2.0)
	check(dead < 3.0 and !car.engine_on, "a dead engine: it will not run (%.1f km/h)" % dead)

	# Repairs.
	car.engine = 30.0
	car.flatten(1)
	car.exit()
	await seconds(0.8)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	StoryKit.give(get_tree(), &"tyre_repair_kit", 1)
	StoryKit.give(get_tree(), &"car_parts", 1)
	await seconds(0.6)
	var t1 := car.alt_text
	var h0 := float(env.get("time_of_day"))
	car.interact_alt(null)
	var h1 := float(env.get("time_of_day"))
	await seconds(0.6)
	var t2 := car.alt_text   # car parts but no toolbox: no engine repair
	StoryKit.give(get_tree(), &"toolbox", 1)
	await seconds(0.6)
	var t3 := car.alt_text
	car.interact_alt(null)
	await seconds(0.6)
	check(t1 == "Fix a flat tyre (tyre repair kit)" and !car.has_flat() and absf(fmod(h1 - h0 + 24.0, 24.0) - DrivableCar.TYRE_HOURS) < 0.02
			and t2 == "" and t3 == "Repair the engine (car parts, toolbox)" and car.engine == 80.0
			and StoryKit.count(get_tree(), &"car_parts") == 0 and StoryKit.count(get_tree(), &"toolbox") == 1 and StoryKit.count(get_tree(), &"tyre_repair_kit") == 0,
		"repairs: '%s' (a quarter of an hour); with parts but no toolbox nothing ('%s'); '%s': engine 80 %%, the parts used, the toolbox kept" % [t1, t2, t3])

	# Saved.
	car.engine = 42.0
	car.flatten(2)
	CogitoSceneManager.save_game(SLOT)
	car.engine = 100.0
	car.flats = [false, false, false, false]
	CogitoSceneManager.load_game(SLOT)
	await frames(30)
	car = (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
	check(car.engine == 42.0 and car.flats == [false, false, true, false] and car.smoke.emitting == false and car.wheels[2].wheel_radius < 0.3,
		"saved and loaded: engine %d %%, the rear left tyre flat" % roundi(car.engine))

	Damageable.god_mode = false
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)
