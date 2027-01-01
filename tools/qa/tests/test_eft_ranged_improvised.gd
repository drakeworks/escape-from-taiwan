extends "res://tools/qa/test_case.gd"
## WP-122: improvised ranged weapons as data on the one RangedWieldable (the beehive rocket rack was
## removed in WP-105, D-083: Beehive Blast is a power). The speargun's heavy spear
## pins a walker (not a brute) and can be picked up again; the flare gun's flare burns with red light
## and draws infected (wider at night); the PVC cannon's rebar hits hard, drops steeply (10 m) and reloads
## slowly. All three and their ammo are in loot; the rocket rack is gone.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 136.0)
const WEAPONS := [&"speargun", &"flare_gun", &"pvc_cannon"]

var p : EFTPlayer
var rw : RangedWieldable
var cam : Camera3D
var noises := []


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _wield(id: StringName, ammo_n := 3) -> RangedWeaponItemPD:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var item := p.inventory_data.inventory_slots[_index(id)].inventory_item as RangedWeaponItemPD
	item.charge_current = 0.0
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(item.weapon.ammo_item_id, ammo_n))
	p.inventory_data.use_slot_data(_index(id))
	await seconds(1.0)
	return item


func _reload() -> float:
	var t0 := Time.get_ticks_msec()
	rw.start_reload()
	await wait_until(func(): return rw.state == RangedWieldable.Mode.IDLE, 9.0)
	await frames(2)
	return (Time.get_ticks_msec() - t0) / 1000.0


func _look(target: Vector3) -> void:
	var pos := p.global_position
	place_player(p, pos, Vector3(target.x, pos.y, target.z))
	await frames(2)
	var eye := cam.global_position
	var flat := Vector2(target.x - eye.x, target.z - eye.z).length()
	(p.get_node("Neck/Head") as Node3D).rotation.x = atan2(target.y - eye.y, flat)
	cam.rotation = Vector3.ZERO
	await seconds(0.6)


func _infected(pos: Vector3, variant := "") -> Infected:
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, pos))
	if variant != "":
		inf.settings = load("res://game/characters/infected/variants/%s.tres" % variant)
		inf.apply_settings()
	await seconds(1.0)
	inf.perception.set_active(false)
	inf.state_machine.transition_to(&"Idle")
	inf.stop()
	return inf


func _zone(inf: Infected, zone: StringName) -> Vector3:
	return (inf.hit_zones.filter(func(z): return HitZone.of(z).zone == zone)[0] as Area3D).global_position


func _fires() -> Array:
	return get_tree().current_scene.find_children("*", "FireArea", true, false)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	rw = p.get_node("Neck/Head/Wieldables/Ranged") as RangedWieldable
	cam = p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): noises.append(e))

	# Data and loot.
	var bad := []
	var looted := {}
	for f in DirAccess.get_files_at("res://game/items/loot_tables/"):
		if f.ends_with(".tres"):
			for e in load("res://game/items/loot_tables/" + f).entries:
				looted[e.item_id] = true
	for id in WEAPONS:
		var it := ItemDatabase.get_item(id) as RangedWeaponItemPD
		if (it == null or it.weapon == null or it.weapon.fire_mode != WeaponDefinition.FireMode.PROJECTILE or !AssetCatalog.has_id(it.weapon.catalog_model_id)
				or !(ItemDatabase.get_item(it.weapon.ammo_item_id) is AmmoItemPD) or !looted.has(id) or !looted.has(it.weapon.ammo_item_id)):
			bad.append(id)
	check(bad.is_empty() and ItemDatabase.get_item(&"firework_launcher") == null and !looted.has(&"firework_launcher") and !looted.has(&"firework_rockets"),
		"the three improvised ranged weapons are projectile weapons with a catalog model and their own ammo, all found in loot; the rocket rack is gone %s" % [bad])

	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await wait_until(func(): return p.is_on_floor(), 3.0)

	# Speargun: pins a walker, not a brute; the spear can be picked up.
	var gun := await _wield(&"speargun")
	rw.spread_scale = 0.0
	await _reload()
	var walker := await _infected(SPOT + Vector3(0, -1.0, -8.0))
	walker.health.set_attribute(100.0, 100.0)
	await _look(_zone(walker, HitZone.TORSO))
	noises.clear()
	var spears0 := _count(&"speargun_spear")
	var hits := []
	var hcb := func(_pos, col, info): hits.append([col, info])
	rw.impact.connect(hcb)
	rw.fire()
	await wait_until(func(): return rw.projectiles.is_empty(), 3.0)
	await seconds(1.4)   # longer than an ordinary stagger (0.9 s)
	var pinned := walker.current_state() == &"Stunned"
	var dmg : float = hits[0][1].applied if hits.size() else 0.0
	var quiet := !noises.any(func(e): return e.type == NoiseEvent.Type.GUNSHOT and e.radius > 10.0)
	var pickups := get_tree().current_scene.find_children("*", "PickupComponent", true, false).filter(
		func(c): return c.slot_data and EFTItemData.of(c.slot_data.inventory_item) and EFTItemData.of(c.slot_data.inventory_item).id == &"speargun_spear")
	var near_hit := pickups.size() == 1 and (pickups[0].get_parent() as Node3D).global_position.distance_to(_zone(walker, HitZone.TORSO)) < 1.5
	if pickups.size():
		p.inventory_data.pick_up_slot_data(pickups[0].slot_data)
		pickups[0].get_parent().queue_free()
	check(gun.rounds() == 0 and dmg >= 40.0 and pinned and quiet and near_hit and _count(&"speargun_spear") == spears0 + 1,
		"the speargun's spear hits the walker for %.0f and pins it (%s 1.4 s later), quietly; the spear lies where it hit and is picked up again" % [dmg, walker.current_state()])
	walker.queue_free()
	var brute := await _infected(SPOT + Vector3(0, -1.0, -8.0), "brute")
	await _reload()
	await _look(_zone(brute, HitZone.TORSO))
	var bh := brute.health.value_current
	rw.fire()
	await wait_until(func(): return rw.projectiles.is_empty(), 3.0)
	await seconds(1.4)
	check(brute.health.value_max > 150.0 and brute.health.value_current < bh and brute.current_state() != &"Stunned",
		"a brute (health %.0f) is hit but not pinned (%s after 1.4 s)" % [brute.health.value_max, brute.current_state()])
	brute.queue_free()
	rw.impact.disconnect(hcb)
	for c in get_tree().current_scene.find_children("*", "PickupComponent", true, false):
		if c.slot_data and EFTItemData.of(c.slot_data.inventory_item) and EFTItemData.of(c.slot_data.inventory_item).id == &"speargun_spear":
			c.get_parent().queue_free()

	# Flare gun: a red, burning lure; wider at night.
	var fg := await _wield(&"flare_gun")
	await _reload()
	await _look(SPOT + Vector3(0, -1.2, -12.0))
	noises.clear()
	rw.fire()
	await wait_until(func(): return rw.projectiles.is_empty(), 3.0)
	await seconds(0.3)
	var flares := _fires().filter(func(f): return f.flare)
	var lure_day := noises.filter(func(e): return e.type == NoiseEvent.Type.ALARM and flares.any(func(f): return e.position.distance_to(f.global_position) < 1.0))      # (the garbage truck plays in the next street)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(23.0)
	noises.clear()
	await seconds(2.3)
	var lure_night := noises.filter(func(e): return e.type == NoiseEvent.Type.ALARM and flares.any(func(f): return e.position.distance_to(f.global_position) < 1.0))
	var red : bool = flares.size() == 1 and flares[0]._light.light_color.r > 0.9 and flares[0]._light.light_color.g < 0.3
	check(fg.rounds() == 0 and red and lure_day.size() >= 1 and is_equal_approx(lure_day[0].radius, 10.0) and lure_night.size() >= 1 and is_equal_approx(lure_night[0].radius, 25.0)
		and flares[0].seconds > 15.0,
		"the flare burns red where it lands for 20 s and draws infected: 10 m by day, 25 m at night")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(12.0)
	for f in _fires():
		f.queue_free()

	# PVC cannon vs speargun: drop over 20 m, damage, slow reload.
	var drops := {}
	for id in [&"speargun", &"pvc_cannon"]:
		await _wield(id)
		rw.spread_scale = 0.0
		var t := await _reload()
		await _look(SPOT + Vector3(0, 0.45, -30.0))
		var pts := []
		var mcb := func(pos): pts.append(pos)
		rw.projectile_moved.connect(mcb)
		var eye := cam.global_position
		var aim := -cam.global_transform.basis.z
		rw.fire()
		await wait_until(func(): return rw.projectiles.is_empty(), 4.0)
		rw.projectile_moved.disconnect(mcb)
		# Drop below the line of aim 10 m out.
		var at10 := pts.filter(func(q): return absf((q as Vector3).z - (eye.z - 10.0)) < 1.0)
		var drop := -1.0
		if at10.size():
			var q : Vector3 = at10[0]
			var flat := Vector2(q.x - eye.x, q.z - eye.z).length()
			var line_y := eye.y + aim.y * flat / Vector2(aim.x, aim.z).length()
			drop = line_y - q.y
		drops[id] = [drop, t]
	var cdef := (ItemDatabase.get_item(&"pvc_cannon") as RangedWeaponItemPD).weapon
	check(drops[&"pvc_cannon"][0] > 0.7 and drops[&"speargun"][0] < 0.35 and drops[&"speargun"][0] >= 0.0 and drops[&"pvc_cannon"][1] >= 5.5 and cdef.ranged_damage >= 80.0,
		"the cannon's rebar (%.0f damage) drops %.2f m below the line of aim over 10 m (the spear %.2f m) and takes %.1f s to reload" % [cdef.ranged_damage, drops[&"pvc_cannon"][0], drops[&"speargun"][0], drops[&"pvc_cannon"][1]])
	rw.spread_scale = 1.0
