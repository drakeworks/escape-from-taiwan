extends "res://tools/qa/test_case.gd"
## WP-019: ranged weapons. Pistol (hitscan, 9 mm), nail gun (hitscan, short range, falloff), slingshot
## (simulated projectile under gravity, silent, impact noise). A shot hits what the crosshair is on and
## the head hit zone multiplies; empty click; reload takes the inventory's ammo; noise radius per weapon;
## the slingshot's ball drops along a ballistic arc and reloads itself; the pistol comes only from the
## police table; rounds in the magazine survive save/load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 136.0)
var SLOT := "qa_eft_ranged_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var rw : RangedWieldable
var pic : Node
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


func _wield(id: StringName) -> RangedWeaponItemPD:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var item := p.inventory_data.inventory_slots[_index(id)].inventory_item as RangedWeaponItemPD
	item.charge_current = 0.0
	p.inventory_data.use_slot_data(_index(id))
	await seconds(1.0)
	return item


func _reload() -> void:
	rw.start_reload()
	await wait_until(func(): return rw.state == RangedWieldable.Mode.IDLE, 5.0)
	await frames(2)


## Aims like a player: body yaw toward the target, head pitch up or down to it.
func _look(target: Vector3) -> void:
	var pos := p.global_position
	place_player(p, pos, Vector3(target.x, pos.y, target.z))
	await frames(2)
	var eye := cam.global_position
	var flat := Vector2(target.x - eye.x, target.z - eye.z).length()
	(p.get_node("Neck/Head") as Node3D).rotation.x = atan2(target.y - eye.y, flat)
	cam.rotation = Vector3.ZERO
	await seconds(0.6)   # the camera controller eases the camera after the head


func _frozen_infected(pos: Vector3) -> Infected:
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, pos))
	await frames(5)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.stop()
	inf.get_node("Health").set_attribute(1000.0, 1000.0)   # survives every test shot
	await seconds(1.0)   # it lands and settles before anyone aims at its hit zones
	return inf


func _zone(inf: Infected, zone: StringName) -> Vector3:
	return (inf.hit_zones.filter(func(z): return HitZone.of(z).zone == zone)[0] as Area3D).global_position


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	p.get_node("SurvivalNeeds").enabled = false
	pic = p.player_interaction_component
	cam = p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	rw = p.get_node("Neck/Head/Wieldables/Ranged") as RangedWieldable
	NoiseSystem.noise_emitted.connect(func(e): noises.append(e))
	var ok_items := true
	for id in [&"police_pistol", &"nail_gun", &"slingshot"]:
		ok_items = ok_items and ItemDatabase.get_item(id) is RangedWeaponItemPD and (ItemDatabase.get_item(id) as RangedWeaponItemPD).weapon.kind == WeaponDefinition.Kind.RANGED
	check(ok_items and ItemDatabase.has_item(&"nails") and ItemDatabase.has_item(&"steel_balls") and rw != null, "three ranged weapons, their ammo items and the player's ranged node exist")

	# Pistol: wield, empty click, reload from the inventory.
	place_player(p, SPOT, SPOT + Vector3(0, 0, -10))
	await frames(3)
	var pistol := await _wield(&"police_pistol")
	var dry := []
	rw.dry_fired.connect(func(): dry.append(true))
	var empty_shot := rw.fire()
	check(p.equipment.data.get_item(&"sidearm") == pistol and pic.equipped_wieldable_node == rw and rw.has_meta(&"fp_ads_fov") and !empty_shot and dry.size() == 1,
		"the pistol goes to the sidearm slot and is wielded by the ranged node (can aim); with an empty magazine it only clicks")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"ammo_9mm", 17))
	# WP-240: reloading is seen: the gun comes up, the left hand brings the magazine.
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	var seen := [0.0, false, false]
	rw.start_reload()
	while rw.state == RangedWieldable.Mode.RELOADING:
		await get_tree().process_frame
		seen = [maxf(seen[0], rig.reloading), seen[1] or (rig.arms_model().arms[-1].root as Node3D).visible, seen[2] or (rig._load != null and rig._load.visible)]
	await frames(2)
	check(seen[0] > 0.9 and seen[1] and seen[2], "reloading shows: the gun comes up (%.1f), the left hand (%s) brings the magazine (%s)" % seen)
	var full_again := rw.start_reload()
	check(pistol.rounds() == 12 and _count(&"ammo_9mm") == 5 and !full_again, "reloading takes 12 of the 17 carried rounds into the magazine; a full magazine does not reload")

	# Hitscan at the crosshair; head hits multiply; the shot is loud.
	rw.spread_scale = 0.0
	var inf := await _frozen_infected(SPOT + Vector3(0, -1.0, -10.0))
	var dmg := []
	inf.damageable.damaged.connect(func(info): dmg.append(info))
	await _look(_zone(inf, HitZone.TORSO))
	noises.clear()
	await seconds(0.3)
	rw.fire()
	await frames(2)
	var shot_noise : Array = noises.filter(func(e): return e.type == NoiseEvent.Type.GUNSHOT)
	await seconds(2.2)   # its body jerks from the hit: wait until the head is back where it was
	for _k in 8:   # the head sways: aim again until it is under the crosshair
		await _look(_zone(inf, HitZone.HEAD))
		var to : Vector3 = _zone(inf, HitZone.HEAD) - cam.global_position
		if (to + cam.global_basis.z * to.dot(-cam.global_basis.z)).length() < 0.05:
			break
	rw.fire()
	await frames(2)
	check(dmg.size() == 2 and dmg[0].hit_zone == HitZone.TORSO and dmg[1].hit_zone == HitZone.HEAD and dmg[1].applied > dmg[0].applied * 2.0 and dmg[0].source == p and dmg[0].type == DamageInfo.Type.BULLET,
		"shots hit the zone under the crosshair: torso %.1f, head %.1f (head multiplier)" % [dmg[0].applied if dmg.size() > 0 else -1.0, dmg[1].applied if dmg.size() > 1 else -1.0])
	check(pistol.rounds() == 10 and shot_noise.size() == 1 and is_equal_approx(shot_noise[0].radius, 45.0), "each shot spends a round (12 -> 10) and the pistol is heard 45 m away")

	# Nail gun: quiet, short range, falloff.
	var nailer := await _wield(&"nail_gun")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"nails", 30))
	await _reload()
	noises.clear()
	await _look(_zone(inf, HitZone.TORSO))
	var nail_hits := dmg.size()
	rw.fire()
	await frames(2)
	var nail_noise : Array = noises.filter(func(e): return e.type == NoiseEvent.Type.GUNSHOT)
	check(p.equipment.data.get_item(&"sidearm") == nailer and nailer.rounds() == 19 and _count(&"nails") == 10 and dmg.size() == nail_hits + 1 and dmg[-1].type == DamageInfo.Type.SHARP
		and nail_noise.size() == 1 and is_equal_approx(nail_noise[0].radius, 10.0) and is_equal_approx(rw.damage_at(5.0), 22.0) and is_equal_approx(rw.damage_at(18.0), 22.0 * 0.4),
		"the nail gun swaps into the sidearm slot, hits (sharp), is heard 10 m away, and loses damage with range (22 -> %.1f at 18 m)" % rw.damage_at(18.0))
	PopulationManager.find(get_tree()).kill_all()

	# Slingshot: silent shot, ballistic arc, impact noise, reloads itself.
	var sling := await _wield(&"slingshot")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"steel_balls", 5))
	await _reload()
	var start := SPOT + Vector3(0, 0, 0)
	place_player(p, start, start + Vector3(0, 0, -10))
	await frames(3)
	await _look(cam.global_position + Vector3(0, 0, -10))
	var path := []
	rw.projectile_moved.connect(func(pos): path.append(pos))
	var impacts := []
	rw.impact.connect(func(pos, col, info): impacts.append(pos))
	noises.clear()
	var y0 := cam.global_position.y
	var z0 := cam.global_position.z
	rw.fire()
	await wait_until(func(): return !impacts.is_empty(), 4.0)
	var worst := 0.0
	for pt in path:
		var dz := absf(pt.z - z0)
		var t := dz / 32.0
		worst = maxf(worst, absf((y0 - pt.y) - 0.5 * 9.8 * t * t))
	var drops : bool = path.size() > 5 and path[-1].y < path[0].y - 0.5
	var sling_noises : Array = noises.duplicate()
	await wait_until(func(): return sling.rounds() == 1, 3.0)
	check(drops and worst < 0.15 and !impacts.is_empty(), "the slingshot ball flies a ballistic arc (%d steps, drop matches g t^2/2 within %.2f m) and lands %.1f m away" % [path.size(), worst, absf(impacts[0].z - z0) if !impacts.is_empty() else -1.0])
	check(sling_noises.filter(func(e): return e.type == NoiseEvent.Type.GUNSHOT).is_empty() and sling_noises.filter(func(e): return e.type == NoiseEvent.Type.IMPACT and is_equal_approx(e.radius, 9.0)).size() == 1
		and sling.rounds() == 1 and _count(&"steel_balls") == 3,
		"the slingshot is silent where it is shot, the impact is heard 9 m away (a distraction), and it reloads itself from the carried balls")

	# The pistol only comes from the police table; the police box is in the district.
	var tables := []
	var dir := DirAccess.open("res://game/items/loot_tables")
	for f in dir.get_files():
		f = f.trim_suffix(".remap")
		if f.ends_with(".tres"):
			var t : LootTable = load("res://game/items/loot_tables/" + f)
			for e in t.entries + t.guaranteed:
				if e.item_id == &"police_pistol":
					tables.append(f.get_basename())
	var box := get_tree().current_scene.find_child("xinyi_rd_police_scooter_box", true, false) as LootContainer
	check(tables == ["police_locker"] and box != null and box.loot_table.resource_path.ends_with("police_locker.tres"), "the pistol is only in the police_locker table %s, used by the police scooter box on Xinyi Rd" % [tables])

	# Rounds in the magazine survive save/load (equipped and carried).
	var pistol2 := await _wield(&"police_pistol")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"ammo_9mm", 7))
	var expect_mag := mini(12, _count(&"ammo_9mm")) - 1   # 5 left from before + 7, minus the shot below
	await _reload()
	rw.fire()
	await seconds(0.3)
	var carried_sling := sling
	var mag := pistol2.rounds()
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	pistol2.charge_current = 0.0
	carried_sling.charge_current = 0.0
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var pl := find_player() as EFTPlayer
		var it = pl.equipment.data.get_item(&"sidearm") if pl else null
		return it is RangedWeaponItemPD and it.rounds() == mag, 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	p = find_player() as EFTPlayer
	var loaded := p.equipment.data.get_item(&"sidearm") as RangedWeaponItemPD
	var sling_back : RangedWeaponItemPD = null
	for s in p.inventory_data.inventory_slots:
		if s and s.inventory_item is RangedWeaponItemPD and EFTItemData.of(s.inventory_item).id == &"slingshot":
			sling_back = s.inventory_item
	check(loaded != null and loaded.rounds() == mag and mag == expect_mag and sling_back != null and sling_back.rounds() == 1, "after a save and load the equipped pistol has %d rounds and the carried slingshot is loaded" % (loaded.rounds() if loaded else -1))
	CogitoSceneManager.delete_save_slot(SLOT)
	Damageable.god_mode = false
