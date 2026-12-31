extends "res://tools/qa/test_case.gd"
## WP-123: two more rare firearms. The police shotgun fires 8 pellets per shell in a spread: up close
## about half hit for far more than one pistol shot, at 20 m few do; it pumps slowly. The worn gang
## pistol spreads wider than the police pistol. Sources: the shotgun and its shells only in the police
## locker table; the worn pistol only in the gang stash table, which one district container uses.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 136.0)

var p : EFTPlayer
var rw : RangedWieldable
var cam : Camera3D


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _wield(id: StringName, ammo_n: int) -> RangedWeaponItemPD:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var item := p.inventory_data.inventory_slots[_index(id)].inventory_item as RangedWeaponItemPD
	item.charge_current = 0.0
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(item.weapon.ammo_item_id, ammo_n))
	p.inventory_data.use_slot_data(_index(id))
	await seconds(1.0)
	rw.start_reload()
	await wait_until(func(): return rw.state == RangedWieldable.Mode.IDLE, 6.0)
	await frames(2)
	return item


## Reloads the wielded weapon to full from carried ammo.
func _refill() -> void:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(rw.def.ammo_item_id, rw.item.magazine()))
	rw.start_reload()
	await wait_until(func(): return rw.state == RangedWieldable.Mode.IDLE, 6.0)
	await frames(2)


func _look(target: Vector3) -> void:
	var pos := p.global_position
	place_player(p, pos, Vector3(target.x, pos.y, target.z))
	await frames(2)
	var eye := cam.global_position
	var flat := Vector2(target.x - eye.x, target.z - eye.z).length()
	(p.get_node("Neck/Head") as Node3D).rotation.x = atan2(target.y - eye.y, flat)
	cam.rotation = Vector3.ZERO
	await seconds(0.6)


func _frozen_infected(pos: Vector3) -> Infected:
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, pos))
	await frames(5)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.stop()
	inf.get_node("Health").set_attribute(5000.0, 5000.0)
	await seconds(1.0)
	return inf


func _torso(inf: Infected) -> Vector3:
	return (inf.hit_zones.filter(func(z): return HitZone.of(z).zone == HitZone.TORSO)[0] as Area3D).global_position


## Average damage per trigger pull and pellets on target over [param n] shots.
func _volley(inf: Infected, n: int) -> Array:
	var acc := {"total": 0.0, "hits": 0, "shots": 0}   # lambdas capture locals by value; a dictionary is shared
	rw.rng.seed = 11   # the same pellet pattern every run
	var cb := func(_pos, col, info):
		var hz := HitZone.of(col)
		if hz and hz.damageable() == inf.damageable:
			acc.total += info.applied
			acc.hits += 1
	rw.impact.connect(cb)
	for k in n:
		await _look(_torso(inf))
		await wait_until(func(): return rw._cooldown <= 0.0, 2.0)
		if rw.fire():
			acc.shots += 1
		await frames(2)
	rw.impact.disconnect(cb)
	return [float(acc.total) / n, float(acc.hits) / n, acc.shots]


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

	# Sources.
	var where := {}
	for f in DirAccess.get_files_at("res://game/items/loot_tables/"):
		if f.ends_with(".tres"):
			var lt = load("res://game/items/loot_tables/" + f)
			for e in lt.entries + lt.guaranteed:
				var k := String(e.item_id)
				if !where.has(k):
					where[k] = []
				where[k].append(f.get_basename())
	var stashes := get_tree().current_scene.find_children("*", "LootContainer", true, false).filter(
		func(c): return c.loot_table and c.loot_table.resource_path.ends_with("gang_stash.tres"))
	check(where.get("police_shotgun", []) == ["police_locker"] and where.get("ammo_12gauge", []) == ["police_locker"] and where.get("gang_pistol", []) == ["gang_stash"]
		and stashes.size() == 1 and (ItemDatabase.get_item(&"police_shotgun") as RangedWeaponItemPD).weapon != null
		and AssetCatalog.has_id((ItemDatabase.get_item(&"gang_pistol") as RangedWeaponItemPD).weapon.catalog_model_id),
		"the shotgun and its shells come only from the police locker; the worn pistol only from the gang stash, which one district container (%s) uses" % [stashes.map(func(c): return c.container_id)])

	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	var inf := await _frozen_infected(SPOT + Vector3(0, -1.0, -4.0))

	# Shotgun pellets close and at range.
	var sg := await _wield(&"police_shotgun", 20)
	var shots := []
	var scb := func(s): shots.append(s)
	rw.fired.connect(scb)
	var close : Array = await _volley(inf, 4)
	var pellets_per_shot : int = shots[0].pellets.size() if shots.size() else 0
	rw.fired.disconnect(scb)
	var pistol_dmg := (ItemDatabase.get_item(&"police_pistol") as RangedWeaponItemPD).weapon.ranged_damage
	check(pellets_per_shot == 8 and close[2] == 4 and close[1] >= 3.0 and close[0] > pistol_dmg * 1.5,
		"the shotgun fires %d pellets per shell; at 4 m %.1f of them hit for %.0f per shell (a pistol shot: %.0f)" % [pellets_per_shot, close[1], close[0], pistol_dmg])
	await _refill()
	place_player(p, SPOT + Vector3(0, 0, 16.0), SPOT + Vector3(0, 0, -5))
	await frames(5)
	var far : Array = await _volley(inf, 4)
	check(far[2] == 4 and far[1] < close[1] * 0.75 and far[0] < close[0] * 0.5, "at 20 m fewer pellets hit (%.1f) for much less (%.0f per shell)" % [far[1], far[0]])
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await frames(3)
	await wait_until(func(): return rw._cooldown <= 0.0, 2.0)
	var t0 := rw.fire()
	await frames(2)
	var t1 := rw.fire()
	check(t0 and !t1 and sg.weapon.fire_interval >= 0.8, "it pumps between shots (%.1f s)" % sg.weapon.fire_interval)

	# Worn pistol: spread wider than the police pistol.
	var spreads := {}
	for id in [&"police_pistol", &"gang_pistol"]:
		await _wield(id, 20)
		var worst := {"deg": 0.0, "fwd": Vector3.FORWARD}
		var fcb := func(s): worst.deg = maxf(worst.deg, rad_to_deg((worst.fwd as Vector3).angle_to(s.dir)))
		rw.fired.connect(fcb)
		rw.rng.seed = 7
		for k in 8:
			await _look(SPOT + Vector3(0, 0.4, -20.0))   # recoil settles between shots
			worst.fwd = -cam.global_transform.basis.z
			await wait_until(func(): return rw._cooldown <= 0.0, 2.0)
			rw.fire()
			await frames(1)
		rw.fired.disconnect(fcb)
		spreads[id] = worst.deg
	check(spreads[&"gang_pistol"] > spreads[&"police_pistol"] * 1.4, "the worn pistol strays up to %.1f° from the hip, the police pistol %.1f°" % [spreads[&"gang_pistol"], spreads[&"police_pistol"]])
	inf.queue_free()
