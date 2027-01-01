extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## WP-241: the pause menu saves at any moment, so a save made at any moment must be a good one. Here the game is saved the way a player does (menu, Save) while
## falling, at the wheel, in a climb, in a moving lift, crouched under something low, reloading, aiming or throwing, in a power, under attack. Loaded, he stands
## where he was (or beside it), free of everything solid, can walk, has lost no health by the load and no thing he had, and the world runs at its own pace.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const STREET := Vector3(-40.0, 1.0, 140.0)
var SLOT := "qa_moments_%d" % OS.get_process_id()
var p : EFTPlayer
## MOMENTS=driving,lift runs only those.
var only := OS.get_environment("MOMENTS").split(",", false)


func _things() -> Dictionary:
	var out := {}
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			var id := String(EFTItemData.of(s.inventory_item).id)
			out[id] = int(out.get(id, 0)) + s.quantity
			if s.inventory_item is RangedWeaponItemPD:
				out[id + " rounds"] = int(s.inventory_item.charge_current)
	return out


func _clear_of_all() -> Array:
	var q := PhysicsShapeQueryParameters3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.5, 0.7, 0.5)
	q.shape = b
	q.transform = Transform3D(Basis(), p.global_position - Vector3(0, 0.25, 0))
	q.collision_mask = p.collision_mask if p.collision_mask != 0 else 1
	q.exclude = [p.get_rid()]
	return p.get_world_3d().direct_space_state.intersect_shape(q, 4).map(func(h): return String((h.collider as Node).name))


## The farthest he gets walking for a second in one of four directions.
func _walks() -> float:
	var from := p.global_position
	var yaw := p.global_rotation.y
	var best := 0.0
	for i in 4:
		p.global_rotation.y = yaw + i * PI * 0.5
		press("forward")
		await seconds(0.8)
		release("forward")
		best = maxf(best, Vector2(p.global_position.x - from.x, p.global_position.z - from.z).length())
		if best > 0.8:
			break
	return best


func _fresh() -> void:
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false


func _stand(at: Vector3, to := Vector3(0, 0, -10)) -> void:
	place_player(p, at, at + to)
	await seconds(0.5)


## Saves as a player does, lets the world go on, loads, looks at what came back.
func _save_and_load(what: String, near := 2.5) -> void:
	var at := p.global_position
	var health := p.get_attribute("health").value_current as float
	var things := _things()
	var driving := p.has_meta(&"in_vehicle")
	p.open_pause_menu()
	var menu := p.get_node(p.pause_menu)
	if !menu.visible:
		check(false, "%s: the pause menu opens" % what)
		return
	menu._on_save_button_pressed()
	await frames(3)
	Input.action_release(&"throw")
	var id := _scene_id()
	CogitoSceneManager.load_game(SLOT)
	var ok := await wait_until(func(): return _scene_id() != id and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
	_fresh()
	var was := p.global_position
	await seconds(2.5)
	print("  %s: saved at %s, loaded at %s, after 2.5 s %s" % [what, at, was, p.global_position])
	var bad := []
	if !ok:
		bad.append("not loaded")
	if get_tree().paused or Engine.time_scale != 1.0 or p.is_movement_paused or p.is_dead:
		bad.append("held (paused %s, pace %.2f, movement %s, dead %s, physics %s)" % [get_tree().paused, Engine.time_scale, p.is_movement_paused, p.is_dead, p.is_physics_processing()])
	var car = p.get_meta(&"in_vehicle") if p.has_meta(&"in_vehicle") else null
	if (car != null) != driving:
		bad.append("at the wheel %s, before %s" % [car != null, driving])
	if car:
		if car.global_position.distance_to(at) > 2.5 or car.global_basis.y.y < 0.9:
			bad.append("the car is not where it was (%s)" % car.global_position)
		car.use_input_actions = false
		car.throttle_input = 1.0
		var from : Vector3 = car.global_position
		await seconds(2.0)
		if car.global_position.distance_to(from) < 2.0:
			bad.append("the car does not go (%.1f m)" % car.global_position.distance_to(from))
		car.throttle_input = 0.0
		car.handbrake = true
		await wait_until(func(): return car.linear_velocity.length() < 0.3, 6.0)
		car.handbrake = false
		if !car.exit():
			bad.append("no getting out")
		await seconds(1.0)
		at = p.global_position
	if get_tree().paused or !p.is_physics_processing() or p.collision_layer == 0:
		bad.append("held")
	if !p.is_on_floor():
		bad.append("on no floor")
	var drop := at.y - p.global_position.y
	var off := Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length()
	if off > near or absf(drop) > near:
		bad.append("%.1f m beside, %.1f m below where he was (loaded at %s, now %s)" % [off, drop, was, p.global_position])
	var inside := _clear_of_all()
	if !inside.is_empty():
		bad.append("inside %s" % [inside])
	var lost := health - (p.get_attribute("health").value_current as float)
	if lost > 1.0:
		bad.append("%.0f health lost by loading" % lost)
	var now := _things()
	if now != things:
		bad.append("things %s, before %s" % [now, things])
	var walked := await _walks()
	if walked < 0.6:
		bad.append("cannot walk (%.2f m)" % walked)
	check(bad.is_empty(), "%s: saved, loaded, and all is well%s" % [what, "" if bad.is_empty() else " NOT: " + "; ".join(bad)])


func _give() -> void:
	var have := _things()
	for it in [[&"police_pistol", 1], [&"ammo_9mm", 20], [&"glass_bottle", 3], [&"bandage", 2]]:
		if !have.has(String(it[0])):
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(it[0], it[1]))


func _do(name: String) -> bool:
	return only.is_empty() or name in only


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.reload_on_load = true      # (as in play; the tests load in place)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 200.0)
	if find_player() == null:
		check(false, "the region loads")
		return
	_fresh()
	_give()

	if _do("falling"):
		await _stand(STREET)
		p.global_position.y += 2.6
		await frames(6)
		await _save_and_load("falling", 3.5)

	if _do("driving"):
		for which in ["parked", "fast"]:
			var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
			var car : DrivableCar = xs.car
			car.use_input_actions = false
			car.enter(p)
			await seconds(0.5)
			if which == "fast":
				car.throttle_input = 1.0
				await seconds(2.0)
			await _save_and_load("at the wheel, %s (%.0f km/h)" % [which, car.speed_kmh()], 5.0)
			car = (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
			print("  the car at %s, upright %.2f, speed %.1f, driver %s" % [car.global_position, car.global_basis.y.y, car.linear_velocity.length(), car.driver])

		# A save made at the wheel before WP-241 does not say so.
		var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
		xs.car.global_position = XinyiSouth.CAR_POS + Vector3(0, 0.3, 0)
		xs.car.linear_velocity = Vector3.ZERO
		await seconds(1.0)
		xs.car.enter(p)
		await seconds(0.5)
		CogitoSceneManager.save_game(SLOT)
		var old := CogitoPlayerState.load_from_slot(SLOT)
		(old.extension_data["vehicles"] as Dictionary).erase("_driving")
		old.write_state(SLOT)
		var id := _scene_id()
		CogitoSceneManager.load_game(SLOT)
		await wait_until(func(): return _scene_id() != id and find_player() != null and !CogitoSceneManager.is_loading, 200.0)
		_fresh()
		await seconds(2.5)
		var c := (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
		var far := p.global_position.distance_to(c.global_position)
		check(c.driver == p and far < 2.0, "an old save made at the wheel: he sits in the car (%.1f m from its middle)" % far)
		var got_out := c.exit()
		await seconds(1.0)
		var goes := await _walks()
		check(got_out and p.is_on_floor() and goes > 0.6, "and can get out and walk (%.1f m)" % goes)

		# Dead at the wheel, awake at home.
		c.enter(p)
		await seconds(0.5)
		var pd := p.find_children("*", "PlayerDeath", true, false)[0] as PlayerDeath
		p.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.ENVIRONMENTAL))
		await frames(5)
		var died := pd.is_dead
		pd.return_to_safehouse()
		await seconds(1.5)
		goes = await _walks()
		check(died and !p.has_meta(&"in_vehicle") and !c.is_driving() and p.is_on_floor() and p.global_position.distance_to(SafehouseInterior.START) < 6.0 and goes > 0.6,
			"who died at the wheel and returns to the safehouse is there and on his feet (at %s, walks %.1f m)" % [p.global_position, goes])

	_give()      # (his bag lies where he died)
	if _do("climb"):
		var v : EFTVault = p.get_node("Vault")
		var kind := &""
		for i in 6000:
			var at := STREET + Vector3((i / 4) % 50 * 1.5 - 40.0, 0, (i / 200) * 2.0 - 30.0)
			place_player(p, at, at + Vector3(0, 0, -5).rotated(Vector3.UP, (i % 4) * PI * 0.5))
			p.force_update_transform()
			if !v.plan_ahead().is_empty():
				for k in 8:
					await get_tree().physics_frame
				kind = v.try_vault()
				if kind != &"":
					break
		for i in 12:
			await get_tree().physics_frame
		check(kind != &"" and v.active, "something to climb over was found (%s)" % kind)
		await _save_and_load("half-way in a %s" % kind, 3.0)

	if _do("crouched"):
		await _stand(STREET)
		var low : Node3D = null
		Input.action_press(&"crouch")
		await seconds(0.6)
		check(p.is_crouching, "crouched")
		await _save_and_load("crouched")
		Input.action_release(&"crouch")

	if _do("reloading"):
		await _stand(STREET)
		for i in p.inventory_data.inventory_slots.size():
			var s := p.inventory_data.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"police_pistol":
				p.inventory_data.use_slot_data(i)
				break
		await seconds(1.0)
		var rw : RangedWieldable = p.get_node("Neck/Head/Wieldables/Ranged")
		var began := rw.start_reload()
		await seconds(0.3)
		check(began and rw.state == RangedWieldable.Mode.RELOADING, "reloading the pistol")
		await _save_and_load("in the middle of reloading")

	if _do("aiming"):
		await _stand(STREET)
		var th : Node = p.find_children("*", "", true, false).filter(func(n): return n.has_method("begin_aim"))[0]
		th.select(&"glass_bottle")
		th.begin_aim()
		await seconds(0.4)
		check(th.aiming, "aiming a bottle")
		await _save_and_load("aiming a bottle")
		th = p.find_children("*", "", true, false).filter(func(n): return n.has_method("begin_aim"))[0]
		await _stand(STREET)
		th.select(&"glass_bottle")
		th.begin_aim()
		await frames(5)
		th.release()
		await frames(6)
		await _save_and_load("a bottle in the air")

	if _do("power"):
		for id : StringName in [&"uncle_rage", &"tapioca_vortex"]:
			await _stand(STREET)
			var caster : PowerCaster = p.get_node("PowerCaster")
			caster.unlock(id)
			caster.equipped = id
			p.get_attribute("serum").set_attribute(100.0, 100.0)
			var cast := caster.cast()
			await seconds(0.8)
			check(cast, "%s is cast" % id)
			await _save_and_load("in %s" % id)

	if _do("attacked"):
		await _stand(STREET)
		var pop := PopulationManager.find(get_tree())
		for dx in [-1.5, 1.5]:
			var inf := pop.spawn_at(p.global_position + Vector3(dx, 0, -1.0))
			inf.perception.last_known_position = p.global_position
		var full : float = p.get_attribute("health").value_current
		await wait_until(func(): return p.get_attribute("health").value_current < full, 15.0)
		print("  attacked: health %.0f of %.0f" % [p.get_attribute("health").value_current, full])
		await _save_and_load("under attack")

	if _do("lift"):
		var l : T101Elevator = T101Elevators.get_lift("L1")
		l.park_at(l.stops[0])
		var c : Vector2 = T101LiftPlan.shaft("L1").centre
		await _stand(Vector3(c.x, T101LiftPlan.stop_height(l.stops[0]) + 0.9, c.y))
		l.request(l.stops[-1])
		await wait_until(func(): return l.is_moving() and l.cab_y > 25.0, 40.0)
		print("  lift: cab at %.1f m, he at %s" % [l.cab_y, p.global_position])
		await _save_and_load("in a moving lift", 200.0)
		l = T101Elevators.get_lift("L1")
		check(absf(p.global_position.y - 0.8 - l.cab_y) < 1.5, "he is in the lift, where it went (he at %.1f m, the lift at %.1f m, floor %d)" % [p.global_position.y, l.cab_y, l.current_floor])

	CogitoSceneManager.delete_save_slot(SLOT)
