extends "res://tools/qa/test_case.gd"
## WP-016: the damage pipeline (DamageInfo, Damageable, HitZone). Hit-zone and type multipliers, armour
## (stab vest, torso only), the player's invulnerability window, death reported once and damage while
## dead ignored, revive, fall damage and framework drains routed through the Damageable, COGITO's
## damage_received (wieldables, projectiles), god mode and locked health (free roam).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


## A dummy target: Node3D with health, a Damageable and three collider bodies tagged as zones.
func _dummy(parent: Node, hp: float, window := 0.0) -> Dictionary:
	var root := Node3D.new()
	root.name = "Dummy"
	var h := CogitoHealthAttribute.new()
	h.attribute_name = "health"
	h.value_max = hp
	h.value_start = hp
	root.add_child(h)
	var d := Damageable.new()
	d.name = "Damageable"
	d.invulnerability_window = window
	d.type_multipliers = {"bullet": 1.5}
	root.add_child(d)
	var zones := {}
	for z in [[HitZone.HEAD, 2.0], [HitZone.TORSO, 1.0], [HitZone.LIMB, 0.5]]:
		var body := StaticBody3D.new()
		body.name = String(z[0]).capitalize()
		var hz := HitZone.new()
		hz.zone = z[0]
		hz.multiplier = z[1]
		body.add_child(hz)
		root.add_child(body)
		zones[z[0]] = body
	parent.add_child(root)
	return {"root": root, "health": h, "damageable": d, "zones": zones}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var pd := p.damageable
	var ph := p.get_attribute("health") as CogitoHealthAttribute
	var log := []
	pd.damaged.connect(func(i): log.append(i))
	check(pd != null and pd.health == ph and pd.armour_provider.is_valid() and pd.invulnerability_window > 0.0,
		"EFT player has a Damageable on its health (window %.2f s, armour from equipment)" % pd.invulnerability_window)

	# Zone and type multipliers on a dummy.
	var dm := _dummy(get_tree().current_scene, 100.0)
	var dd : Damageable = dm.damageable
	var dh : CogitoHealthAttribute = dm.health
	var a_head := Damageable.deal(dm.zones[HitZone.HEAD], DamageInfo.new(10, DamageInfo.Type.SHARP))
	var a_limb := Damageable.deal(dm.zones[HitZone.LIMB], DamageInfo.new(10, DamageInfo.Type.SHARP))
	var a_torso := Damageable.deal(dm.zones[HitZone.TORSO], DamageInfo.new(10, DamageInfo.Type.BULLET))
	var a_root := Damageable.deal(dm.root, DamageInfo.new(4, DamageInfo.Type.BLUNT))
	check(is_equal_approx(a_head, 20.0) and is_equal_approx(a_limb, 5.0) and is_equal_approx(a_torso, 15.0) and is_equal_approx(a_root, 4.0)
		and is_equal_approx(dh.value_current, 56.0),
		"head x2 = %.1f, limb x0.5 = %.1f, torso bullet x1.5 = %.1f, body hit = %.1f; health 56 (%.1f)" % [a_head, a_limb, a_torso, a_root, dh.value_current])

	# Death once, damage while dead ignored.
	var deaths := []
	dd.died.connect(func(i): deaths.append(i))
	var info := DamageInfo.new(80, DamageInfo.Type.BITE, p).at(Vector3(1, 1, 1), Vector3(2, 0, 0))
	var a_kill := dd.apply_damage(info)
	var a_after := dd.apply_damage(DamageInfo.new(10, DamageInfo.Type.BLUNT))
	dh.subtract(5)
	check(is_equal_approx(a_kill, 56.0) and dd.is_dead and deaths.size() == 1 and deaths[0] == info and deaths[0].source == p
		and a_after == 0.0 and dh.value_current == 0.0 and info.direction.is_equal_approx(Vector3.RIGHT),
		"lethal hit removes what is left (%.1f) and reports death once with its DamageInfo; later damage is ignored (deaths %d)" % [a_kill, deaths.size()])
	dh.set_attribute(50, 100)
	var a_rev := dd.apply_damage(DamageInfo.new(10, DamageInfo.Type.BLUNT))
	check(!dd.is_dead and is_equal_approx(a_rev, 10.0), "restored health revives the Damageable (it takes damage again)")

	# COGITO's damage_received (pickaxe, laser rifle, projectiles) on a CogitoObject.
	var obj := CogitoObject.new()
	obj.name = "Crate"
	var oh := CogitoHealthAttribute.new()
	oh.attribute_name = "health"
	oh.value_max = 30
	oh.value_start = 30
	obj.add_child(oh)
	var od := Damageable.new()
	od.name = "Damageable"
	obj.add_child(od)
	get_tree().current_scene.add_child(obj)
	obj.damage_received.emit(7.0)
	check(is_equal_approx(oh.value_current, 23.0), "COGITO damage_received goes through the Damageable once (30 -> %.1f)" % oh.value_current)

	# Player: invulnerability window.
	ph.set_attribute(100, 100)
	await seconds(0.3)
	log.clear()
	var h1 := pd.apply_damage(DamageInfo.new(10, DamageInfo.Type.BITE))
	var h2 := pd.apply_damage(DamageInfo.new(10, DamageInfo.Type.BITE))
	var h3 := pd.apply_damage(DamageInfo.new(3, DamageInfo.Type.ENVIRONMENTAL))
	await seconds(0.35)
	var h4 := pd.apply_damage(DamageInfo.new(10, DamageInfo.Type.BITE))
	check(h1 == 10.0 and h2 == 0.0 and h3 == 3.0 and h4 == 10.0 and log.size() == 3 and is_equal_approx(ph.value_current, 77.0),
		"player window: a second bite within %.2f s is ignored, drains still count, the next bite after it lands (health %.1f)" % [pd.invulnerability_window, ph.value_current])

	# Armour: stab vest on the torso only, not for falls.
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"stab_vest", 1))
	var vi := -1
	for i in p.inventory_data.inventory_slots.size():
		var sl : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if sl and EFTItemData.of(sl.inventory_item).id == &"stab_vest":
			vi = i
	var equipped := p.equipment.equip_from_inventory(vi)
	ph.set_attribute(100, 100)
	var t := DamageInfo.new(20, DamageInfo.Type.BULLET)
	var hd := DamageInfo.new(20, DamageInfo.Type.BULLET)
	hd.hit_zone = HitZone.HEAD
	var fl := DamageInfo.new(20, DamageInfo.Type.FALL)
	check(equipped and is_equal_approx(pd.compute(t), 13.0) and is_equal_approx(pd.compute(hd), 20.0) and is_equal_approx(pd.compute(fl), 20.0),
		"stab vest (35%%): torso bullet 20 -> %.1f, head 20 -> %.1f, fall 20 -> %.1f" % [pd.compute(t), pd.compute(hd), pd.compute(fl)])
	p.equipment.unequip(&"body_armour")
	check(is_equal_approx(pd.compute(t), 20.0), "without the vest the torso takes full damage")

	# Framework drains (hazard zones, sanity) and fall damage go through the Damageable.
	await seconds(0.3)
	log.clear()
	ph.set_attribute(100, 100)
	p.decrease_attribute("health", 5)
	p.decrease_attribute("stamina", 5)
	check(log.size() == 1 and log[0].type == DamageInfo.Type.ENVIRONMENTAL and is_equal_approx(ph.value_current, 95.0),
		"decrease_attribute('health') is environmental damage through the Damageable; other attributes (stamina) still change directly")
	log.clear()
	var here := p.global_position
	place_player(p, here + Vector3(0, 9, 0), here + Vector3(0, 9, -5))
	await wait_until(func(): return !p.is_on_floor(), 1.0)
	await wait_until(func(): return p.is_on_floor(), 4.0)
	await frames(3)
	var falls := log.filter(func(i): return i.type == DamageInfo.Type.FALL)
	check(falls.size() == 1 and is_equal_approx(falls[0].applied, float(p.fall_damage)) and is_equal_approx(ph.value_current, 95.0 - p.fall_damage),
		"a 9 m fall still hurts: %d fall hit(s) of %.1f (health %.1f)" % [falls.size(), falls[0].applied if falls.size() else 0.0, ph.value_current])

	# God mode (player only) and locked health (free roam).
	await seconds(0.3)
	Damageable.god_mode = true
	var g1 := pd.apply_damage(DamageInfo.new(50, DamageInfo.Type.BULLET))
	var g2 := dd.apply_damage(DamageInfo.new(5, DamageInfo.Type.BLUNT))
	Damageable.god_mode = false
	ph.locked = true
	var l1 := pd.apply_damage(DamageInfo.new(50, DamageInfo.Type.BULLET))
	ph.locked = false
	check(g1 == 0.0 and g2 == 5.0 and l1 == 0.0, "god mode protects only the player; locked health (free roam) takes nothing")
	check(InputMap.has_action("dev_god_mode") and EFTControls.DEV.has(&"dev_god_mode"), "god mode has a dev key (dev_god_mode, F10)")

	# Player death once.
	var pdeaths := []
	pd.died.connect(func(i): pdeaths.append(i))
	var pdied := []
	p.died.connect(func(): pdied.append(true))
	await seconds(0.3)
	pd.apply_damage(DamageInfo.new(500, DamageInfo.Type.EXPLOSION))
	await seconds(0.3)
	var after := pd.apply_damage(DamageInfo.new(500, DamageInfo.Type.EXPLOSION))
	p.decrease_attribute("health", 5)
	check(pdeaths.size() == 1 and pdeaths[0].type == DamageInfo.Type.EXPLOSION and pdied.size() == 1 and p.is_dead and after == 0.0,
		"player death: Damageable.died and the player's died fire once; damage while dead is ignored")
