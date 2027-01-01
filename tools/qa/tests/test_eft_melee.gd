extends "res://tools/qa/test_case.gd"
## WP-018: weapon definitions and improvised melee. Equip a bat from the inventory into the melee slot
## (generic melee wieldable, catalog model, two-handed arms); a light swing hits an infected once per
## swing and makes an impact noise; a heavy swing (hold) staggers; stamina is spent and an exhausted
## player's blows are slow and weak (WP-244); a miss costs no durability; hits wear the weapon and it breaks at 0 (removed);
## blocking with the steel pipe reduces blunt damage from the front only and costs stamina and
## durability; the cleaver cannot block; all four MVP weapons are valid.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)
const MVP := [&"baseball_bat", &"chef_cleaver", &"steering_wheel_lock", &"metal_pipe"]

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


func _face_infected() -> void:
	var cam := p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	var torso := (inf.hit_zones.filter(func(z): return HitZone.of(z).zone == HitZone.TORSO)[0] as Area3D).global_position
	place_player(p, SPOT, Vector3(torso.x, SPOT.y, torso.z))
	await frames(3)
	(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
	cam.look_at(torso)
	await frames(2)


func _swing(heavy: bool) -> int:
	var n0 := hits_on_inf.size()
	press("action_primary")
	await seconds(0.5 if heavy else 0.05)
	release("action_primary")
	await wait_until(func(): return melee.state == MeleeWieldable.Mode.IDLE, 2.0)
	await frames(2)
	return hits_on_inf.size() - n0


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	p = find_player() as EFTPlayer
	melee = p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	var pic = p.player_interaction_component
	var st := p.get_attribute("stamina")

	var bad := []
	for id in MVP:
		var it := ItemDatabase.get_item(id) as MeleeWeaponItemPD
		if it == null or it.weapon == null or it.charge_max != it.weapon.durability or !AssetCatalog.has_id(it.weapon.catalog_model_id) or EquipmentPD.slot_for_item(it) != &"melee":
			bad.append(id)
	check(bad.is_empty(), "the four MVP melee weapons are MeleeWeaponItemPD with a definition, a catalog model and the melee slot %s" % [bad])

	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	var bat := await _wield(&"baseball_bat")
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	var arm_l := rig.arms.model.find_child("ArmL", true, false) as Node3D
	check(p.equipment.data.get_item(&"melee") == bat and pic.is_wielding and pic.equipped_wieldable_node == melee and melee.item == bat
		and melee.visual.catalog_id == &"weapon.baseball_bat" and !melee.visual.is_placeholder and rig.arms_space.visible and arm_l.visible,
		"the bat goes to the melee slot and is wielded by the melee node: catalog model, both arms (two-handed)")

	# Target.
	inf = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	scene.add_child(inf)
	inf.global_position = SPOT + Vector3(0, -0.9, -1.4)
	await seconds(0.8)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.stop()
	inf.damageable.damaged.connect(func(i): if i.source == p: hits_on_inf.append(i))
	var noises := []
	NoiseSystem.noise_emitted.connect(func(e): if e.type == NoiseEvent.Type.IMPACT and e.source == p: noises.append(e))
	await _face_infected()

	# Light swing: one hit, impact noise, stamina, wear.
	st.set_attribute(st.value_max, st.value_max)
	var hp0 := inf.health.value_current
	var dur0 := bat.charge_current
	var n_light := await _swing(false)
	var light := hits_on_inf[-1] as DamageInfo if hits_on_inf.size() else null
	var st_used : float = st.value_max - st.value_current
	check(n_light == 1 and light.type == DamageInfo.Type.BLUNT and !light.stagger and inf.health.value_current < hp0 and noises.size() == 1
		and is_equal_approx(noises[0].radius, bat.weapon.noise_radius),
		"a light swing hits the infected once (%.0f, %s zone) and makes a %.0f m impact noise" % [light.applied if light else 0.0, light.hit_zone if light else "-", bat.weapon.noise_radius])
	check(st_used >= bat.weapon.light_stamina * 0.8 and is_equal_approx(bat.charge_current, dur0 - bat.weapon.durability_per_hit),
		"it costs %.0f stamina and 1 durability (%.0f -> %.0f)" % [st_used, dur0, bat.charge_current])

	# Heavy swing: staggers.
	inf.health.set_attribute(100, 100)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_INHERIT
	inf.state_machine.transition_to(&"Idle")
	st.set_attribute(st.value_max, st.value_max)
	await _face_infected()
	var n_heavy := await _swing(true)
	var hv := hits_on_inf[-1] as DamageInfo
	var stunned := inf.current_state() == &"Stunned" or inf.humanoid.current_action == &"stagger"
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	check(n_heavy == 1 and hv.stagger and hv.amount == bat.weapon.heavy_damage and stunned,
		"holding primary makes a heavy swing (%.0f) that staggers the infected" % hv.applied)

	# Miss: no durability loss.
	var dur1 := bat.charge_current
	(p.get_node("Neck/Head/Eyes/Camera") as Camera3D).look_at(p.global_position + Vector3(5, 0.5, 5))
	await frames(2)
	var n_miss := await _swing(false)
	check(n_miss == 0 and is_equal_approx(bat.charge_current, dur1), "a swing at nothing costs no durability")

	# Exhausted: a slow, weak blow, and no heavy one.
	await _face_infected()
	inf.health.set_attribute(100, 100)
	st.set_attribute(0, st.value_max)
	var started := []
	melee.swing_started.connect(func(h): started.append([h, melee.tired, melee._duration]))
	var n_tired := await _swing(true)
	var weak := hits_on_inf[-1] as DamageInfo
	check(n_tired == 1 and started.size() == 1 and !started[0][0] and started[0][1] and started[0][2] > bat.weapon.light_time * 1.3 and weak.amount < bat.weapon.light_damage * 0.7 and !weak.stagger,
		"out of breath he swings slowly and weakly, and not heavily (%.0f instead of %.0f, %.2f s instead of %.2f)" % [weak.amount, bat.weapon.light_damage, started[0][2], bat.weapon.light_time])
	st.set_attribute(st.value_max, st.value_max)

	# Breaking.
	await _face_infected()
	inf.health.set_attribute(100, 100)
	bat.charge_current = 1.0
	var broke := []
	melee.weapon_broke.connect(func(it): broke.append(it))
	await _swing(false)
	await seconds(1.0)
	var in_inv := p.inventory_data.inventory_slots.any(func(s): return s and s.inventory_item == bat)
	check(broke == [bat] and p.equipment.data.get_item(&"melee") == null and !pic.is_wielding and !in_inv,
		"at 0 durability the bat breaks: removed from the melee slot and put away")

	# Blocking with the steel pipe.
	var pipe := await _wield(&"metal_pipe")
	press("action_secondary")
	await seconds(0.3)
	var blocking := melee.is_blocking()
	var hp_p := p.get_attribute("health")
	hp_p.set_attribute(100, 100)
	st.set_attribute(st.value_max, st.value_max)
	var pdur := pipe.charge_current
	var front := Node3D.new()
	scene.add_child(front)
	var cam := p.get_node("Neck/Head/Eyes/Camera") as Camera3D
	var fwd := -cam.global_transform.basis.z
	front.global_position = p.global_position + Vector3(fwd.x, 0, fwd.z).normalized() * 1.5
	var a_front := p.damageable.apply_damage(DamageInfo.new(20, DamageInfo.Type.BLUNT, front))
	var st_after_block : float = st.value_current
	await seconds(0.3)
	front.global_position = p.global_position - Vector3(fwd.x, 0, fwd.z).normalized() * 1.5
	var a_back := p.damageable.apply_damage(DamageInfo.new(20, DamageInfo.Type.BLUNT, front))
	release("action_secondary")
	await seconds(0.3)
	front.queue_free()
	check(blocking and is_equal_approx(a_front, 20.0 * (1.0 - pipe.weapon.block_reduction)) and is_equal_approx(a_back, 20.0)
		and is_equal_approx(st_after_block, st.value_max - pipe.weapon.block_stamina) and is_equal_approx(pipe.charge_current, pdur - pipe.weapon.block_durability),
		"blocking with the pipe: 20 from the front -> %.0f (stamina and 1 durability spent), from behind -> %.0f" % [a_front, a_back])

	# The cleaver cannot block.
	var _cl := await _wield(&"chef_cleaver")
	press("action_secondary")
	await seconds(0.3)
	var cl_block := melee.is_blocking()
	release("action_secondary")
	check(melee.item == _cl and !cl_block and !melee.def.two_handed and !arm_l.visible, "the cleaver is one-handed and cannot block")
	inf.queue_free()
