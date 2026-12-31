extends "res://tools/qa/test_case.gd"
## WP-029: injuries and status effects. Bite/sharp damage can start bleeding (chance; small hits never),
## bleeding costs health over time and stops by itself or with a bandage; a heavy fall makes the player
## limp (slower, no sprint), painkillers suppress the limp for a while, a first aid kit heals and treats
## everything; HUD rows; effects are saved; free roam starts no injuries and applies no damage.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_injuries_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var se : StatusEffects
var health : CogitoAttribute


func _count(inv, id: StringName) -> int:
	var n := 0
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _use(id: StringName) -> void:
	var inv := p.inventory_data
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			inv.use_slot_data(i)
			return


func _hit(amount: float, type: DamageInfo.Type) -> float:
	await seconds(0.3)   # past the player's invulnerability window
	return p.damageable.apply_damage(DamageInfo.new(amount, type))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	se = p.get_node("StatusEffects") as StatusEffects
	health = p.get_attribute("health")
	p.get_node("SurvivalNeeds").enabled = false   # hunger and thirst are not the subject here
	p.get_node("Infection").enabled = false   # bites would add an infection HUD row (WP-031)
	var base_walk := p.WALKING_SPEED
	check(se != null and se.active.is_empty() and se._hud != null and se._hud.row_count() == 0, "the EFT player has a StatusEffects component with no effects and an empty HUD list")

	# Bleeding from bites by chance; small hits never bleed.
	se.settings = se.settings.duplicate()
	se.settings.bleed_chance_bite = 1.0
	await _hit(2.0, DamageInfo.Type.BITE)
	var small_bled := se.has(&"bleeding")
	await _hit(6.0, DamageInfo.Type.BLUNT)
	var blunt_bled := se.has(&"bleeding")
	await _hit(6.0, DamageInfo.Type.BITE)
	check(!small_bled and !blunt_bled and se.has(&"bleeding") and se._hud.row_count() == 1, "a 6-point bite starts bleeding (chance 1 here); a 2-point bite or a blunt hit does not; the HUD shows it")
	se.remove(&"bleeding")
	se.settings.bleed_chance_bite = 0.6
	se.rng.seed = 29
	var bleeds := 0
	for i in 200:
		var info := DamageInfo.new(5.0, DamageInfo.Type.BITE)
		info.applied = 5.0
		se._on_damaged(info)
		if se.has(&"bleeding"):
			bleeds += 1
			se.active.erase(&"bleeding")
	check(bleeds > 95 and bleeds < 145, "bleeding chance per bite is ~60 %% (%d of 200)" % bleeds)

	# Bleeding over time; it stops by itself after 5 minutes.
	health.set_attribute(health.value_max, health.value_max)
	se.add(&"bleeding")
	var h0 := health.value_current
	se.tick(60.0)
	var lost := h0 - health.value_current
	se.tick(240.0)
	check(is_equal_approx(lost, 3.0) and !se.has(&"bleeding"), "bleeding costs 3 health per minute (%.2f) and stops after 5 minutes" % lost)

	# Bandage stops it.
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"bandage", 2))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"painkillers", 2))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"first_aid_kit", 1))
	se.add(&"bleeding")
	health.set_attribute(60, health.value_max)
	_use(&"bandage")
	check(!se.has(&"bleeding") and _count(inv, &"bandage") == 1 and health.value_current > 60.0, "a bandage stops the bleeding (and heals a little)")

	# Limp from a heavy fall: slower, no sprint.
	await _hit(4.0, DamageInfo.Type.FALL)
	var small_fall := se.has(&"limp")
	await _hit(10.0, DamageInfo.Type.FALL)
	await frames(2)
	check(!small_fall and se.has(&"limp") and is_equal_approx(p.WALKING_SPEED, base_walk * 0.6) and !p.CAN_SPRINT,
		"a 10-point fall makes the player limp (walk %.2f -> %.2f, no sprint); a 4-point fall does not" % [base_walk, p.WALKING_SPEED])

	# Painkillers suppress it, then wear off.
	_use(&"painkillers")
	await frames(2)
	var suppressed := se.has(&"limp") and !se.is_effective(&"limp") and is_equal_approx(p.WALKING_SPEED, base_walk) and p.CAN_SPRINT
	se.tick(181.0)
	await frames(2)
	check(suppressed and !se.has(&"painkillers") and se.is_effective(&"limp") and is_equal_approx(p.WALKING_SPEED, base_walk * 0.6),
		"painkillers suppress the limp (full speed) for 3 minutes, then it is back")

	# First aid kit: heals and treats everything.
	se.add(&"bleeding")
	health.set_attribute(40, health.value_max)
	_use(&"first_aid_kit")
	await frames(2)
	check(se.active.is_empty() and health.value_current >= 80.0 and is_equal_approx(p.WALKING_SPEED, base_walk) and _count(inv, &"first_aid_kit") == 0,
		"the first aid kit heals 40 (%.0f) and ends bleeding and the limp" % health.value_current)
	health.set_attribute(health.value_max, health.value_max)
	_use(&"bandage")
	check(_count(inv, &"bandage") == 1, "a bandage is not used up when there is nothing to treat")

	# Free roam: no new injuries, no damage over time.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	se.settings.bleed_chance_bite = 1.0
	await _hit(8.0, DamageInfo.Type.BITE)
	var fr_injured := se.has(&"bleeding")
	se.add(&"bleeding")
	health.set_attribute(70, health.value_max)
	await seconds(1.5)
	var fr_running := se.is_running()
	var fr_rem := se.remaining(&"bleeding")
	GameMode.set_mode(GameMode.Mode.STORY)
	check(!fr_injured and !fr_running and health.value_current == 70.0 and is_equal_approx(fr_rem, 300.0), "free roam: a bite starts no bleeding and active effects pause")

	# Save / load.
	se.clear()
	se.add(&"bleeding")
	se.add(&"limp")
	se.active[&"limp"].remaining = 100.0
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	se.clear()
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var pl := find_player()
		var s2 = pl.get_node_or_null("StatusEffects") if pl else null
		return s2 != null and s2.has(&"bleeding") and s2.has(&"limp"), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	p = find_player() as EFTPlayer
	se = p.get_node("StatusEffects") as StatusEffects
	await frames(2)
	check(se.has(&"bleeding") and absf(se.remaining(&"limp") - 100.0) < 2.0 and is_equal_approx(p.WALKING_SPEED, base_walk * 0.6),
		"effects and their time left are restored on load (limp %.0f s, speed applied)" % se.remaining(&"limp"))
	se.clear()
	CogitoSceneManager.delete_save_slot(SLOT)
