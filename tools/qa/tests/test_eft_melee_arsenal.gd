extends "res://tools/qa/test_case.gd"
## WP-110: the expanded improvised melee set. Five weapons as data on the one melee node: each wields
## (catalog model), hits and wears; the wok blocks best and is loud; the bamboo spear reaches an infected
## the MRT hammer cannot; the hammer staggers on a light hit; the fire extinguisher's secondary sprays a
## cone that stuns infected in front for a few seconds and runs out; the golf umbrella opens to block
## bites from the front only. All five are in loot tables.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)
const ARSENAL := [&"wok", &"bamboo_spear", &"mrt_hammer", &"fire_extinguisher", &"golf_umbrella"]

var p : EFTPlayer
var melee : MeleeWieldable
var inf : Infected
var hits_on_inf := []


func _wield(id: StringName) -> MeleeWeaponItemPD:
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var idx := -1
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == id:
			idx = i
	var item := inv.inventory_slots[idx].inventory_item as MeleeWeaponItemPD
	item.charge_current = item.charge_max
	inv.use_slot_data(idx)
	await seconds(1.0)
	return item


func _torso(i: Infected) -> Vector3:
	return (i.hit_zones.filter(func(z): return HitZone.of(z).zone == HitZone.TORSO)[0] as Area3D).global_position


## Puts the infected [param dist] m in front of the player's eyes and faces it.
func _face_at(dist: float) -> void:
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await frames(2)
	inf.global_position = Vector3(SPOT.x, SPOT.y - 0.9, SPOT.z - dist)
	await frames(3)
	(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
	(p.get_node("Neck/Head/Eyes/Camera") as Camera3D).look_at(_torso(inf))
	await frames(2)


func _swing(heavy: bool) -> int:
	var n0 := hits_on_inf.size()
	press("action_primary")
	await seconds(0.5 if heavy else 0.05)
	release("action_primary")
	await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 2.5)
	await frames(2)
	return hits_on_inf.size() - n0


func _new_infected(pos: Vector3) -> Infected:
	var i := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(i)
	i.global_position = pos
	return i


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	melee = p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	var st := p.get_attribute("stamina")

	# Data: valid items, distinct roles, in loot.
	var bad := []
	var defs := {}
	for id in ARSENAL:
		var it := ItemDatabase.get_item(id) as MeleeWeaponItemPD
		if it == null or it.weapon == null or it.charge_max != it.weapon.durability or !AssetCatalog.has_id(it.weapon.catalog_model_id) or EquipmentPD.slot_for_item(it) != &"melee":
			bad.append(id)
		else:
			defs[id] = it.weapon
	var looted := {}
	for f in DirAccess.get_files_at("res://game/items/loot_tables/"):
		if !f.ends_with(".tres"):
			continue
		var lt := load("res://game/items/loot_tables/" + f)
		for e in lt.entries:
			looted[e.item_id] = true
	var not_looted := ARSENAL.filter(func(i): return !looted.has(i))
	check(bad.is_empty() and not_looted.is_empty(), "the five new weapons are melee items with a definition and a catalog model, and all are in loot tables %s %s" % [bad, not_looted])
	if !bad.is_empty():
		return
	var bat := (ItemDatabase.get_item(&"baseball_bat") as MeleeWeaponItemPD).weapon
	var others := [bat, (ItemDatabase.get_item(&"metal_pipe") as MeleeWeaponItemPD).weapon]
	check(defs[&"wok"].block_reduction > others.map(func(d): return d.block_reduction).max() and defs[&"wok"].noise_radius >= 2.0 * bat.noise_radius
		and defs[&"bamboo_spear"].reach > 2.0 and defs[&"bamboo_spear"].damage_type == DamageInfo.Type.SHARP and defs[&"bamboo_spear"].durability < bat.durability * 0.5
		and defs[&"mrt_hammer"].reach < 1.3 and defs[&"mrt_hammer"].light_stagger
		and defs[&"fire_extinguisher"].secondary == WeaponDefinition.Secondary.SPRAY and defs[&"fire_extinguisher"].heavy_damage >= bat.heavy_damage * 0.9
		and defs[&"golf_umbrella"].block_types == [DamageInfo.Type.BITE] and defs[&"golf_umbrella"].light_damage < 10.0,
		"roles: the wok blocks best and is loud; the spear reaches far, cuts and wears fast; the hammer is short and staggers; the extinguisher hits hard and sprays; the umbrella is weak and blocks bites")

	# Target.
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	inf = _new_infected(SPOT + Vector3(0, -0.9, -1.4))
	await seconds(0.8)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.stop()
	inf.damageable.damaged.connect(func(i): if i.source == p: hits_on_inf.append(i))
	var noises := []
	NoiseSystem.noise_emitted.connect(func(e): if e.type == NoiseEvent.Type.IMPACT and e.source == p: noises.append(e))

	# Every weapon wields its own model, hits and wears.
	var report := []
	var all_ok := true
	for id in ARSENAL:
		var it := await _wield(id)
		await _face_at(1.0)
		inf.health.set_attribute(100, 100)
		st.set_attribute(st.value_max, st.value_max)
		noises.clear()
		var d0 := it.charge_current
		var n := await _swing(false)
		var ok := melee.item == it and melee.visual.catalog_id == it.weapon.catalog_model_id and !melee.visual.is_placeholder and n == 1 and it.charge_current < d0
		ok = ok and noises.size() == 1 and is_equal_approx(noises[0].radius, it.weapon.noise_radius)
		all_ok = all_ok and ok
		report.append("%s %s" % [id, "ok" if ok else "FAIL(n=%d model=%s dur %.0f->%.0f)" % [n, melee.visual.catalog_id, d0, it.charge_current]])
	check(all_ok, "each weapon wields with its own model, hits once, wears and makes its own impact noise: %s" % ", ".join(report))

	# Reach: the spear hits at 2.2 m, the hammer does not.
	var spear := await _wield(&"bamboo_spear")
	await _face_at(2.2)
	st.set_attribute(st.value_max, st.value_max)
	var n_spear := await _swing(false)
	var _h := await _wield(&"mrt_hammer")
	await _face_at(2.2)
	st.set_attribute(st.value_max, st.value_max)
	var n_hammer := await _swing(false)
	check(spear != null and n_spear == 1 and n_hammer == 0, "the bamboo spear reaches an infected 2.2 m away; the MRT hammer swings short")

	# Hammer light hit staggers.
	await _face_at(1.0)
	inf.health.set_attribute(100, 100)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_INHERIT
	inf.state_machine.transition_to(&"Idle")
	st.set_attribute(st.value_max, st.value_max)
	await _swing(false)
	var hv := hits_on_inf[-1] as DamageInfo
	var stunned := inf.current_state() == &"Stunned"
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	check(hv.stagger and stunned, "a light hit with the MRT hammer staggers (%.0f damage)" % hv.applied)

	# Wok block vs pipe block.
	var wok := await _wield(&"wok")
	var front := Node3D.new()
	scene.add_child(front)
	var cam := p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await frames(3)
	var fwd := -cam.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	front.global_position = p.global_position + fwd * 1.5
	var hp_p := p.get_attribute("health")
	hp_p.set_attribute(100, 100)
	st.set_attribute(st.value_max, st.value_max)
	press("action_secondary")
	await seconds(0.3)
	var a_wok := p.damageable.apply_damage(DamageInfo.new(20, DamageInfo.Type.BLUNT, front))
	release("action_secondary")
	await seconds(0.3)
	check(wok != null and is_equal_approx(a_wok, 20.0 * (1.0 - wok.weapon.block_reduction)) and a_wok < 20.0 * 0.4,
		"the wok blocks 20 blunt damage from the front down to %.0f (the pipe: 8)" % a_wok)

	# Extinguisher spray.
	inf.global_position = Vector3(0, -100, 0)
	var ext := await _wield(&"fire_extinguisher")
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await frames(3)
	var ahead := _new_infected(SPOT + Vector3(0, -0.9, -3.0))
	var beside := _new_infected(SPOT + Vector3(3.5, -0.9, 0.5))
	var far := _new_infected(SPOT + Vector3(0, -0.9, -9.0))
	await seconds(1.0)
	for i in [ahead, beside, far]:
		i.perception.reset()
		i.state_machine.transition_to(&"Idle")
		i.stop()
	(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
	cam.look_at(Vector3(SPOT.x, SPOT.y + 0.4, SPOT.z - 5.0))
	await frames(2)
	var left0 := ext.spray_left()
	var sprayed := []
	melee.sprayed.connect(func(n): sprayed.append(n))
	press("action_secondary")
	await frames(3)
	release("action_secondary")
	await frames(3)
	var s_ahead := ahead.current_state()
	var s_beside := beside.current_state()
	var s_far := far.current_state()
	await seconds(ext.weapon.spray_stun + 0.6)
	var after := ahead.current_state()
	check(sprayed == [1] and s_ahead == &"Stunned" and s_beside != &"Stunned" and s_far != &"Stunned" and after != &"Stunned" and ext.spray_left() == left0 - 1,
		"holding secondary with the extinguisher sprays: the infected 3 m ahead is stunned (%s), the ones beside and 9 m away are not (%s, %s); after %.0f s it recovers (%s)"
		% [s_ahead, s_beside, s_far, ext.weapon.spray_stun, after])
	for k in left0 - 1:
		melee.spray()
	var empty := melee.spray()
	check(left0 == 6 and ext.spray_left() == 0 and empty == -1, "it holds %d sprays, then is empty" % left0)
	for i in [ahead, beside, far]:
		i.queue_free()

	# Umbrella: opens and blocks bites from the front only.
	var umb := await _wield(&"golf_umbrella")
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await frames(3)
	fwd = -cam.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var open_node := melee.visual.model.find_child("Open", true, false) as Node3D
	var closed_node := melee.visual.model.find_child("Closed", true, false) as Node3D
	var shut_before := open_node != null and !open_node.visible and closed_node.visible
	hp_p.set_attribute(100, 100)
	st.set_attribute(st.value_max, st.value_max)
	press("action_secondary")
	await seconds(0.3)
	var opened := open_node.visible and !closed_node.visible
	front.global_position = p.global_position + fwd * 1.2
	var bite_front := p.damageable.apply_damage(DamageInfo.new(20, DamageInfo.Type.BITE, front))
	await seconds(0.4)
	var blunt_front := p.damageable.apply_damage(DamageInfo.new(10, DamageInfo.Type.BLUNT, front))
	await seconds(0.4)
	front.global_position = p.global_position - fwd * 1.2
	var bite_back := p.damageable.apply_damage(DamageInfo.new(20, DamageInfo.Type.BITE, front))
	release("action_secondary")
	await seconds(0.3)
	var closed_again := !open_node.visible and closed_node.visible
	check(umb != null and shut_before and opened and closed_again and is_equal_approx(bite_front, 20.0 * (1.0 - umb.weapon.block_reduction))
		and is_equal_approx(blunt_front, 10.0) and is_equal_approx(bite_back, 20.0),
		"the umbrella opens while held: a 20 bite from the front -> %.0f, a blunt hit from the front and a bite from behind go through (%.0f, %.0f); it closes again" % [bite_front, blunt_front, bite_back])
	front.queue_free()
	inf.queue_free()
