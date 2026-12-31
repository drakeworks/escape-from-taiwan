extends "res://tools/qa/test_case.gd"
## WP-028: hunger and thirst. Attributes and HUD bars; decay over simulated and real time; pause and
## open UI stop it; low values halve stamina regeneration and give a hint; empty needs cost health
## slowly and never below 10 %; food and drink restore them (and are not wasted when full); values
## survive save/load; free roam applies no decay and no damage.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_hunger_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var needs : SurvivalNeeds
var hunger : NeedAttribute
var thirst : NeedAttribute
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


func _bind() -> void:
	p = find_player() as EFTPlayer
	needs = p.get_node("SurvivalNeeds") as SurvivalNeeds
	hunger = p.get_attribute("hunger") as NeedAttribute
	thirst = p.get_attribute("thirst") as NeedAttribute
	health = p.get_attribute("health") as CogitoAttribute


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	_bind()
	var hud := get_tree().get_first_node_in_group(&"player_hud")
	var bar_names := []
	for a in p.player_attributes:
		bar_names.append(a.attribute_name)
	check(needs != null and hunger != null and thirst != null and hunger.value_current > 99.0 and thirst.value_current > 99.0
		and bar_names.slice(0, 2) == ["health", "stamina"] and "hunger" in bar_names and "thirst" in bar_names,
		"the EFT player has hunger and thirst (full at start) after health and stamina %s" % [bar_names])

	# Simulated time: 12 in-game hours.
	hunger.set_attribute(100, 100)
	thirst.set_attribute(100, 100)
	needs.advance(12.0, 0.0)
	check(is_equal_approx(hunger.value_current, 75.0) and is_equal_approx(thirst.value_current, 60.0),
		"12 in-game hours: hunger 100 -> %.1f (48 h to empty), thirst 100 -> %.1f (30 h to empty)" % [hunger.value_current, thirst.value_current])

	# Real time.
	var rate := needs.game_hours_per_second()
	var h0 := hunger.value_current
	var t0 := Time.get_ticks_msec()
	await seconds(3.0)
	var real := (Time.get_ticks_msec() - t0) / 1000.0
	var expect := 100.0 / needs.settings.hunger_hours_to_empty * rate * real
	var lost := h0 - hunger.value_current
	check(lost > expect * 0.6 and lost < expect * 1.4, "over %.1f real seconds hunger drops %.3f (expected %.3f at %.4f in-game h/s)" % [real, lost, expect, rate])

	# Paused or with a UI open: no decay.
	h0 = hunger.value_current
	get_tree().paused = true
	await seconds(1.0)
	get_tree().paused = false
	var paused_loss := h0 - hunger.value_current
	p.is_showing_ui = true
	h0 = hunger.value_current
	await seconds(1.0)
	var ui_loss := h0 - hunger.value_current
	p.is_showing_ui = false
	check(paused_loss == 0.0 and ui_loss == 0.0, "no decay while paused or while a UI (inventory) is open")

	# Low: hint, signal, stamina regeneration halved; eating lifts it.
	var lows := []
	needs.need_low.connect(func(n): lows.append(n))
	var stamina := p.get_attribute("stamina")
	hunger.set_attribute(26, 100)
	needs.advance(1.0, 0.0)   # -2.08
	check(lows == ["hunger"] and needs.is_low("hunger") and is_equal_approx(stamina.regen_multiplier, 0.5),
		"hunger below 25 %% signals once, and stamina regenerates at x%.1f" % stamina.regen_multiplier)
	stamina.subtract(10)
	var s0 : float = stamina.value_current
	await seconds(3.5)   # regen starts after 2 s, then 2/s x 0.5
	var slow : float = stamina.value_current - s0
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"bento", 1))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 2))
	h0 = hunger.value_current
	_use(&"bento")
	needs.advance(0.0, 0.0)
	check(is_equal_approx(hunger.value_current, h0 + 45.0) and _count(inv, &"bento") == 0 and !needs.is_low("hunger") and is_equal_approx(stamina.regen_multiplier, 1.0),
		"eating the bento restores 45 hunger (%.0f -> %.0f) and lifts the penalty" % [h0, hunger.value_current])
	stamina.subtract(10)
	s0 = stamina.value_current
	await seconds(3.5)
	var normal : float = stamina.value_current - s0
	check(slow > 0.3 and normal > slow * 1.5, "stamina regained in 3.5 s: %.2f while hungry vs %.2f fed" % [slow, normal])

	# Drinking; not wasted when full.
	thirst.set_attribute(40, 100)
	_use(&"bottled_water")
	var after_drink := thirst.value_current
	thirst.set_attribute(100, 100)
	hunger.set_attribute(100, 100)
	health.set_attribute(health.value_max, health.value_max)
	_use(&"bottled_water")
	check(is_equal_approx(after_drink, 90.0) and _count(inv, &"bottled_water") == 1,
		"water restores 50 thirst (40 -> %.0f); with everything full the bottle is kept" % after_drink)

	# Empty: slow health loss, never below 10 %.
	var empties := []
	needs.need_empty.connect(func(n): empties.append(n))
	hunger.set_attribute(0.5, 100)
	thirst.set_attribute(0.5, 100)
	var hp0 := health.value_current
	needs.advance(1.0, 60.0)   # both empty for one real minute
	var hp_lost := hp0 - health.value_current
	check(empties.size() == 2 and is_equal_approx(hp_lost, 2.0), "starving and dehydrated for a minute costs %.2f health (1 per minute each)" % hp_lost)
	health.set_attribute(health.value_max * 0.12, health.value_max)
	needs.advance(0.0, 600.0)
	check(is_equal_approx(health.value_current, health.value_max * 0.1) and !Damageable.on(p).is_dead,
		"ten more minutes stop at the 10 %% floor (%.1f of %.0f)" % [health.value_current, health.value_max])

	# Free roam: no decay, no damage.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	health.set_attribute(50, health.value_max)
	hunger.set_attribute(0, 100)
	thirst.set_attribute(60, 100)
	needs._empty_time = 0.0
	await seconds(1.5)
	var fr_ok := health.value_current == 50.0 and thirst.value_current == 60.0 and is_equal_approx(stamina.regen_multiplier, 1.0)
	GameMode.set_mode(GameMode.Mode.STORY)
	check(fr_ok, "free roam: no decay, no starvation damage, no stamina penalty")

	# Save / load.
	hunger.set_attribute(42, 100)
	thirst.set_attribute(37, 100)
	health.set_attribute(80, health.value_max)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	hunger.set_attribute(100, 100)
	thirst.set_attribute(100, 100)
	CogitoSceneManager.load_game(SLOT)
	# Same-scene loads keep the player node; values were set to 100 before loading, so only the load brings them back.
	var restored := func():
		var pl := find_player()
		var hh = pl.get_attribute("hunger") if pl else null
		var tt = pl.get_attribute("thirst") if pl else null
		return hh != null and tt != null and absf(hh.value_current - 42.0) < 0.5 and absf(tt.value_current - 37.0) < 0.5
	await wait_until(restored, 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	_bind()
	check(absf(hunger.value_current - 42.0) < 0.5 and absf(thirst.value_current - 37.0) < 0.5,
		"hunger and thirst are restored on load (%.1f, %.1f)" % [hunger.value_current, thirst.value_current])
	CogitoSceneManager.delete_save_slot(SLOT)
