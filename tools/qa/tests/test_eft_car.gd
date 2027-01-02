extends "res://tools/qa/test_case.gd"
## WP-057: the drivable car in the Xinyi South parking lot. Interacting gets in (first person at the
## driver's seat, the player's body off); throttle drives it forward, steering turns it, the handbrake
## stops it; weapons and powers are off while seated; the engine makes noise that draws a calm
## infected; getting out puts the player on free ground beside the car, never inside a wall; the car's
## position is saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_car_%d" % OS.get_process_id()

var p : EFTPlayer
var pic : Node
var car : DrivableCar


func _drive(throttle: float, steer: float, secs: float) -> void:
	car.throttle_input = throttle
	car.steer_input = steer
	await seconds(secs)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	pic = p.player_interaction_component
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	car = xs.car
	await seconds(1.5)
	check(car != null and car.global_position.distance_to(XinyiSouth.CAR_POS) < 1.5 and car.linear_velocity.length() < 0.3 and car.interaction_text == "Drive",
		"a car stands in the Xinyi South parking lot, settled on its wheels, offering \"Drive\"")

	# Get in, with a weapon in his hands (KI-137: he kept it there, in front of the windscreen, and could aim it).
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"police_pistol", 1))
	for i in p.inventory_data.inventory_slots.size():
		var sl : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if sl and EFTItemData.of(sl.inventory_item) and EFTItemData.of(sl.inventory_item).id == &"police_pistol":
			p.inventory_data.use_slot_data(i)
			break
	await seconds(1.5)
	place_player(p, car.global_position + car.global_transform.basis.x * -2.0, car.global_position)
	await frames(3)
	car.interact(pic)
	await frames(5)
	var seat := car.global_transform * DrivableCar.SEAT
	var cam := p.get_node("Neck/Head/Eyes/Camera") as Node3D
	var held := p.get_node("Neck/Head/Wieldables") as Node3D
	check(car.is_driving() and car.driver == p and p.collision_layer == 0 and !p.is_physics_processing() and cam.global_position.distance_to(seat) < 0.8 and p.has_meta(&"in_vehicle") and !held.visible,
		"interacting gets in: the player sits at the driver's seat in first person (camera %.2f m from the seat); weapons and powers are off and nothing is held" % cam.global_position.distance_to(seat))

	var rig : Node = p.find_children("*", "FPWeaponRig", true, false)[0]
	var wide := p.camera.fov
	press("action_secondary")
	await seconds(1.0)
	check(pic.is_wielding and rig.wielded_node() != null and !held.visible and !rig.aiming and absf(p.camera.fov - wide) < 0.1,
		"the pistol he had in his hands is out of sight a second later too, and he cannot aim it")
	release("action_secondary")
	await frames(3)

	# Drive forward, steer, handbrake (inputs set directly).
	car.use_input_actions = false
	var start := car.global_position
	var fwd := car.global_transform.basis.z   # VehicleBody3D drives along +Z
	var yaw0 := car.global_rotation.y
	var noises := []
	NoiseSystem.noise_emitted.connect(func(e): if e.source == car: noises.append(e))
	await _drive(1.0, 0.0, 2.5)
	var moved := (car.global_position - start).dot(fwd)
	var kmh := car.speed_kmh()
	await _drive(0.6, 1.0, 1.5)
	var turned := absf(wrapf(car.global_rotation.y - yaw0, -PI, PI))
	car.throttle_input = 0.0
	car.steer_input = 0.0
	car.handbrake = true
	var stopped := await wait_until(func(): return car.linear_velocity.length() < 0.5, 4.0)
	car.handbrake = false
	check(moved > 5.0 and kmh > 15.0 and turned > deg_to_rad(15.0) and stopped,
		"throttle drives it %.1f m forward (%.0f km/h), steering turns it %.0f°, the handbrake stops it" % [moved, kmh, rad_to_deg(turned)])
	check(noises.any(func(e): return e.type == NoiseEvent.Type.VEHICLE and e.radius >= DrivableCar.NOISE_DRIVING) and cam.global_position.distance_to(car.global_transform * DrivableCar.SEAT) < 0.8,
		"the running engine is loud (%d engine noises, %.0f m while driving); the player stays in the seat" % [noises.size(), DrivableCar.NOISE_DRIVING])

	# Infected react: a calm one hears the engine and comes to look.
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, car.global_position + Vector3(14.0, 0, 0)))
	await seconds(1.0)
	inf.perception.reset()
	inf.state_machine.transition_to(&"Idle")
	await _drive(0.3, 0.0, 1.5)
	car.throttle_input = 0.0
	var reacted := await wait_until(func(): return inf.current_state() in [&"Investigate", &"Chase", &"Search"], 4.0)
	check(reacted, "a calm infected 14 m away hears the engine and reacts (%s)" % inf.current_state())
	inf.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.ENVIRONMENTAL))
	car.handbrake = true
	await wait_until(func(): return car.linear_velocity.length() < 0.3, 4.0)

	# Get out safely.
	var ok := car.exit()
	await frames(5)
	var space := p.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.6
	q.shape = cap
	q.transform = Transform3D(Basis(), p.global_position + Vector3(0, 0.1, 0))
	q.collision_mask = 1
	q.exclude = [p.get_rid()]
	var clear := space.intersect_shape(q, 1).is_empty()
	await seconds(1.0)
	check(pic.is_wielding and held.visible and rig.put_down < 0.01, "out of the car the pistol is in his hands again")
	check(ok and !car.is_driving() and p.is_physics_processing() and p.collision_layer != 0 and clear and p.is_on_floor() and p.global_position.distance_to(car.global_position) < 4.0 and !p.has_meta(&"in_vehicle") and held.visible,
		"getting out puts the player on free ground beside the car (%.1f m away), able to move and fight again" % p.global_position.distance_to(car.global_position))

	# Blocked exits: walls on every side keep the player in.
	car.enter(p)
	var walls := StaticBody3D.new()
	get_tree().current_scene.add_child(walls)
	for e in DrivableCar.EXITS:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.0, 2.5, 1.0)
		cs.shape = bs
		cs.position = car.global_transform * (e as Vector3) + Vector3(0, 1.2, 0)
		walls.add_child(cs)
	await frames(3)
	var stuck := !car.exit()
	walls.queue_free()
	await frames(3)
	var out := car.exit()
	check(stuck and out, "with every exit blocked the player stays in; once clear, they get out")

	# Saved position.
	var saved_pos := car.position
	var saved_yaw := car.rotation.y
	place_player(p, Vector3(-40.0, 1.2, 140.0), Vector3(-40.0, 1.2, 130.0))
	await frames(5)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	car.global_position += Vector3(0, 0, 8)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): var x = get_tree().current_scene.find_children("*", "XinyiSouth", true, false) if get_tree().current_scene else []; return x.size() > 0 and x[0].car != car, 40.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	var car2 := (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
	check(car2 != null and Vector2(car2.position.x - saved_pos.x, car2.position.z - saved_pos.z).length() < 0.6 and absf(wrapf(car2.rotation.y - saved_yaw, -PI, PI)) < 0.1,
		"after a save and load the car stands where it was left")
	CogitoSceneManager.delete_save_slot(SLOT)
	Damageable.god_mode = false
