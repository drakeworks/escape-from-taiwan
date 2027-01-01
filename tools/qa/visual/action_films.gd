extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1700
## Everything Zhen can do with his hands, seen through his own eyes in the real street (WP-240): every weapon used on an infected, everything thrown,
## every power, being hit, dying. A row of pictures for each, some frames apart; look at them: tests cannot see.
##   FILM=<folder> [FILM_ONLY=police_pistol,wok] [FILM_SETS=ranged,melee,hands,throw,power,hurt,infection,car,signs] [FILM_HOUR=21.5] tools/qa/visual/drawn.sh 640x400 <godot> --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/visual/action_films.gd
const RANGED := [&"police_pistol", &"gang_pistol", &"police_shotgun", &"nail_gun", &"slingshot", &"speargun", &"flare_gun", &"pvc_cannon"]
const MELEE := [&"baseball_bat", &"nailed_bat", &"kitchen_knife", &"chef_cleaver", &"taped_cleaver", &"metal_pipe", &"electrified_pipe", &"golf_umbrella",
	&"steering_wheel_lock", &"crowbar", &"mrt_hammer", &"bamboo_spear", &"wok", &"fire_extinguisher"]
const BARE := [&"fists", &"shove", &"kitchen_knife", &"baseball_bat", &"police_pistol", &"police_shotgun"]
const THROWN := [&"glass_bottle", &"brick", &"mahjong_tiles", &"firecracker_string", &"kaoliang_cocktail", &"butane_canister"]
const POWERS := [&"beehive_blast", &"divine_slipper", &"uncle_rage", &"tapioca_vortex", &"lure_scream", &"hive_sense", &"brute_shove", &"regenerate", &"puppet"]
const SPOT := Vector3(-40.0, 1.2, 142.0)

var p : EFTPlayer
var pop : PopulationManager
var out := ""
var only := []


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


## Pictures [param at] frames after now.
func _row(name_: String, at: Array) -> void:
	var k := 0
	for i in range(int(at[-1]) + 1):
		if i == int(at[k]):
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(out.path_join("%s__%d.jpg" % [name_, k]), 0.9)
			k += 1
		await get_tree().process_frame


func _stand() -> void:
	place_player(p, SPOT, SPOT + Vector3(0, 0, -20))
	p.velocity = Vector3.ZERO
	(p.get_node("Neck/Head") as Node3D).rotation.x = -0.08
	await frames(10)


func _one(off: Vector3) -> Infected:
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + off))
	await frames(3)
	inf.perception.set_active(false)
	inf.state_machine.transition_to(&"Idle")
	inf.stop()
	return inf


func _clear() -> void:
	pop.kill_all()
	for n in get_tree().get_nodes_in_group(&"fire_area"):
		n.queue_free()
	for c in get_tree().get_nodes_in_group(&"infected"):
		if c is Node3D:
			(c as Node3D).global_position.y -= 300.0
	await frames(5)


func _drop_all() -> void:
	for i in p.inventory_data.inventory_slots.size():
		p.inventory_data.inventory_slots[i] = null


func _wield(id: StringName) -> Node:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var i := _index(id)
	if i < 0:
		print("NONE ", id)
		return null
	var item := p.inventory_data.inventory_slots[i].inventory_item
	if item is RangedWeaponItemPD:
		item.charge_current = 8.0
	p.inventory_data.use_slot_data(i)
	await frames(60)
	for c in p.get_node("Neck/Head/Wieldables").get_children():
		if c.visible and c.get("item"):
			return c
	return null


func _unwield(id: StringName) -> void:
	var i := _index(id)
	if i >= 0:
		p.inventory_data.use_slot_data(i)
	await frames(45)
	_drop_all()


func _wants(set_: String, id: StringName) -> bool:
	var sets := OS.get_environment("FILM_SETS").split(",", false)
	return (sets.is_empty() or set_ in sets) and (only.is_empty() or String(id) in only)


func run() -> void:
	preload("res://tools/qa/visual/hands_off.gd").if_asked(get_tree())
	out = OS.get_environment("FILM")
	DirAccess.make_dir_recursive_absolute(out)
	only = Array(OS.get_environment("FILM_ONLY").split(",", false))
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	StorySequence.fast = true
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	var asked := Time.get_ticks_msec()      # a real clock: --fixed-fps lets the game's own run ahead while the city loads
	while (get_tree().current_scene == null or get_tree().current_scene.name != "TaipeiRegion") and Time.get_ticks_msec() - asked < 90000:
		await get_tree().process_frame
	await seconds(4.0)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	pop.auto_spawn = false
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	var hour := float(OS.get_environment("FILM_HOUR")) if OS.has_environment("FILM_HOUR") else 14.0
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(hour)
	_drop_all()
	if OS.has_environment("FILM_OUTSIDE"):      # seen from behind him, as in free roam
		p.get_node("CameraController").set_mode(1)
	for id in RANGED:
		if !_wants("ranged", id):
			continue
		await _clear()
		await _stand()
		await _one(Vector3(0.2, 0, -5.0))
		var w := await _wield(id)
		await _stand()
		await _row("r_%s_a" % id, [0])
		var fired : bool = w.fire() if w and w.has_method("fire") else false
		if !fired:
			print("NOT FIRED ", id, " ", w)
		await _row("r_%s_b" % id, [0, 2, 6, 14, 30, 75])
		if w and w.has_method("start_reload"):
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot((w.item as RangedWeaponItemPD).weapon.ammo_item_id, 5))
			w.item.charge_current = 0.0
			w.start_reload()
			await _row("r_%s_c" % id, [12, 30, 50, 70, 90, 110])
			await seconds(4.0)
		await _unwield(id)
	for id in MELEE:
		if !_wants("melee", id):
			continue
		await _clear()
		await _stand()
		await _one(Vector3(0.0, 0, -1.7))
		var w := await _wield(id)
		await _stand()
		await _row("m_%s_a" % id, [0])
		if w == null:
			print("NONE IN HAND ", id)
			continue
		if id == &"fire_extinguisher" and w.spray() <= 0:
			print("NOT SPRAYED")
		await _row("m_%s_s" % id, [4, 14, 30] if id == &"fire_extinguisher" else [0])
		# Two clicks one after the other (WP-244: the second follows from the other side), then the button held.
		w.action_primary(null, false)
		await _row("m_%s_b" % id, [1])
		w.action_primary(null, true)
		await _row("m_%s_c" % id, [4, 8, 11, 14, 18])
		w.action_primary(null, false)
		await get_tree().process_frame
		w.action_primary(null, true)
		while w.state == 2 and w._queued:
			await get_tree().process_frame
		await _row("m_%s_d" % id, [3, 7, 10, 13, 17, 23])
		await frames(40)
		for c in get_tree().get_nodes_in_group(&"infected"):
			if c is Infected and !c.is_dead:
				c.health.set_attribute(200.0, 200.0)
				c.global_position = NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + Vector3(0, 0, -1.7))
		w.action_primary(null, false)
		await _row("m_%s_e" % id, [8, 24])
		w.action_primary(null, true)
		await _row("m_%s_f" % id, [3, 6, 9, 13, 18, 26, 40])
		await frames(40)
		await _unwield(id)
	# His bare hands (WP-245): left, right, the wide one; and the shove, with nothing and with something in his hand.
	var bare := p.get_node("Neck/Head/Wieldables/BareHands") as BareHands
	for id in BARE:
		if !_wants("hands", id):
			continue
		await _clear()
		await _stand()
		await _one(Vector3(0.0, 0, -1.25))
		if id == &"fists":
			bare.action_primary(null, false)
			await frames(2)
			bare.action_primary(null, true)
			await _row("h_fists_a", [2, 5, 8, 11, 15])
			bare.action_primary(null, false)
			await get_tree().process_frame
			bare.action_primary(null, true)
			while bare.state == 2 and bare._queued:
				await get_tree().process_frame
			await _row("h_fists_b", [2, 5, 8, 11, 15, 24])
			await frames(20)
			bare.action_primary(null, false)
			await _row("h_fists_c", [6, 22])
			bare.action_primary(null, true)
			await _row("h_fists_d", [3, 6, 9, 13, 20])
			await frames(120)
			continue
		if id != &"shove":
			await _wield(id)
			await _stand()
		bare.shove()
		await _row("h_%s_s" % id, [1, 4, 6, 9, 13, 18, 23, 28, 36, 48, 66, 90])
		await frames(60)
		if id != &"shove":
			await _unwield(id)
	var th := p.get_node("Throwing")
	for id in THROWN:
		if !_wants("throw", id):
			continue
		await _clear()
		await _stand()
		await _one(Vector3(0.6, 0, -7.0))
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 2))
		th.select(id)
		(p.get_node("Neck/Head") as Node3D).rotation.x = -0.12
		th.begin_aim()
		await frames(8)
		if !th.aiming or !th._dots.visible:
			print("NO AIM ", id, th.aiming, th._dots.visible, p.is_showing_ui)
		await _row("t_%s_a" % id, [12])
		th.release()
		await _row("t_%s_b" % id, [3, 8, 14, 30, 50, 80])
		if id == &"butane_canister":
			for c in get_tree().get_nodes_in_group(&"butane_prop"):
				c.explode()
			await _row("t_%s_c" % id, [1, 4, 9, 18, 40, 90])
		_drop_all()
		await seconds(1.0)
	var caster := p.get_node("PowerCaster") as PowerCaster
	for id in POWERS:
		if !_wants("power", id):
			continue
		await _clear()
		await _stand()
		for off in [Vector3(0, 0, -4.5), Vector3(-1.8, 0, -7), Vector3(1.8, 0, -8)]:
			await _one(off)
		caster.unlock(id)
		if caster.has_method("select"):
			caster.select(id)
		p.get_attribute("serum").set_attribute(100.0, 100.0)
		await frames(20)
		var ok = caster.cast()
		if ok == false:
			print("NOT CAST ", id)
		await _row("p_%s" % id, [6, 18, 36, 60, 100, 160, 240])
		await seconds(3.0)
	if _wants("hurt", &"hurt"):
		await _clear()
		await _stand()
		Damageable.god_mode = false
		p.get_attribute("health").set_attribute(80.0, 100.0)
		var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, SPOT + Vector3(0, 0, -3.0)))
		await frames(2)
		inf.facing_node.look_at(Vector3(p.global_position.x, inf.facing_node.global_position.y, p.global_position.z))      # it has to see him: one sent after him blindly runs to nowhere
		inf.perception.awareness = 1.0
		inf.perception.last_known_position = p.global_position
		inf.perception.has_last_known = true
		inf._go(&"Chase")
		await _row("h_attacked", [30, 60, 90, 120, 160, 200, 260])
		inf.queue_free()
		p.get_attribute("health").set_attribute(100.0, 100.0)
		await seconds(1.0)
		p.get_attribute("health").subtract(500.0)
		await _row("h_death", [2, 12, 30, 60, 120, 220])
	if _wants("infection", &"infection"):
		await _clear()
		await _stand()
		Damageable.god_mode = false
		p.is_dead = false
		var sick = p.get_node("Infection")
		sick.enabled = true
		for st in 3:
			sick._set_exposure(float(sick.settings.stage_thresholds[mini(st + 1, sick.settings.stage_thresholds.size() - 1)]) + 1.0)
			sick._pulse_vision()
			await _row("i_stage%d" % (st + 1), [5, 20, 40, 70, 110, 160])
			await seconds(2.0)
		sick._set_exposure(0.0)
	if _wants("car", &"car"):
		await _clear()
		Damageable.god_mode = true
		var car : DrivableCar = (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).car
		place_player(p, car.global_position + car.global_transform.basis.x * -3.5 + car.global_transform.basis.z * 3.5, car.global_position)
		await seconds(2.0)
		await _row("c_outside", [2, 10])
		car.damage_engine(70.0)
		car.flatten(0)
		await _row("c_smoking", [1, 4, 8, 14, 20, 26, 32, 40, 60, 90, 150])
		car.interact(p.player_interaction_component)
		await seconds(1.0)
		car.engine = 100.0
		car.flats.fill(false)
		car._apply_damage_look()
		car.use_input_actions = false
		var hit := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, car.global_position + car.global_transform.basis.z * 14.0))
		if hit:
			hit.perception.set_active(false)
		car.throttle_input = 1.0
		await _row("c_driving", [5, 40, 80, 100, 110, 120, 130, 145])
		car.steer_input = 1.0
		await _row("c_turning", [10, 40, 70])
		car.steer_input = 0.0
		car.throttle_input = 0.0
		car.handbrake = true
		await seconds(1.5)
		car.exit()
	if _wants("signs", &"signs"):
		await _clear()
		for at in [Vector3(0, 1.4, 40), Vector3(0, 1.4, 26)]:      # step by step: the floors come in as he nears
			place_player(p, at, at + Vector3(0, 0, -9))
			await seconds(2.5)
		for to in [[Vector3(5.1, 1.4, 21), Vector3(5.1, 3.0, 10)], [Vector3(-5.1, 1.4, 21), Vector3(-5.1, 3.0, 10)], [Vector3(0, 1.4, 23), Vector3(0, 1.4, 10)]]:
			place_player(p, to[0], to[1])
			await seconds(1.0)
			await _row("s_%d" % int(to[0].x), [1])
	check(true, "filmed")
