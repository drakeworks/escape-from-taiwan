extends "res://tools/qa/test_case.gd"
## WP-030: fatigue. A "Rest" bar (attribute "fatigue") drains with in-game hours awake and with stamina
## spent; tired (< 30 %) and exhausted (< 10 %) lower max stamina; sleep (Fatigue.rest) and canned coffee
## restore it; never costs health; free roam lifts the penalty and stops the drain; saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_fatigue_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var fat : Fatigue
var bar : NeedAttribute
var stamina : CogitoAttribute


func _use(id: StringName) -> void:
	var inv := p.inventory_data
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			inv.use_slot_data(i)
			return


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	fat = p.get_node_or_null("Fatigue") as Fatigue
	bar = p.get_attribute("fatigue") as NeedAttribute
	stamina = p.get_attribute("stamina")
	p.get_node("SurvivalNeeds").enabled = false
	p.get_node("Infection").enabled = false
	check(fat != null and bar != null and bar.attribute_display_name == "Rest" and bar.value_current > 99.0 and fat.state == Fatigue.State.RESTED
		and is_equal_approx(stamina.value_max, fat.base_stamina_max) and fat.base_stamina_max > 0.0,
		"the EFT player has a full Rest bar and a Fatigue component; max stamina %.0f" % stamina.value_max)
	fat.set_process(false)   # time is driven by advance() below
	bar.set_attribute(100.0, 100.0)   # a few setup frames of real time already drained a hair

	# Hours awake drain it: 40 h for a full bar.
	fat.advance(10.0)
	check(is_equal_approx(bar.value_current, 75.0), "10 in-game hours awake cost a quarter of the bar (%.1f)" % bar.value_current)

	# Spent stamina drains it (any source: here sprint-like subtracts).
	bar.set_attribute(80.0, 100.0)
	stamina.set_attribute(stamina.value_max, stamina.value_max)
	stamina.subtract(20.0)
	var after_spend := bar.value_current
	stamina.add(10.0)
	check(is_equal_approx(after_spend, 79.0) and is_equal_approx(bar.value_current, 79.0), "20 stamina spent cost 1 rest (%.2f); regaining stamina costs nothing" % bar.value_current)

	# Tired and exhausted lower max stamina; no health loss.
	var hp := p.get_attribute("health") as CogitoAttribute
	hp.set_attribute(hp.value_max, hp.value_max)
	var states := []
	fat.state_changed.connect(func(s, _prev): states.append(s))
	stamina.set_attribute(stamina.value_max, stamina.value_max)
	bar.set_attribute(31.0, 100.0)
	fat.advance(0.8)    # -2 -> 29: tired
	var tired_max := stamina.value_max
	var tired_cur := stamina.value_current
	fat.advance(8.0)    # -20 -> 9: exhausted
	var exh_max := stamina.value_max
	fat.advance(100.0)
	check(fat.state == Fatigue.State.EXHAUSTED and states == [Fatigue.State.TIRED, Fatigue.State.EXHAUSTED]
		and is_equal_approx(tired_max, fat.base_stamina_max * 0.75) and tired_cur <= tired_max
		and is_equal_approx(exh_max, fat.base_stamina_max * 0.5) and bar.value_current == 0.0 and hp.value_current == hp.value_max,
		"tired: max stamina x0.75 (%.1f, current clamped); exhausted: x0.5 (%.1f); an empty bar costs no health" % [tired_max, exh_max])

	# Sleep restores it (12.5 per hour; 8 h = full) and lifts the penalty.
	fat.rest(4.0)
	var after4 := bar.value_current
	var max4 := stamina.value_max
	fat.rest(4.0)
	check(is_equal_approx(after4, 50.0) and is_equal_approx(max4, fat.base_stamina_max) and bar.value_current == 100.0 and fat.state == Fatigue.State.RESTED,
		"sleep restores 12.5 per hour (4 h -> %.0f, penalty gone); 8 h fill the bar" % after4)

	# Canned coffee: +15, from office desks.
	bar.set_attribute(20.0, 100.0)
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_coffee", 1))
	_use(&"canned_coffee")
	await frames(2)
	var table := load("res://game/items/loot_tables/office_desk.tres") as LootTable
	var in_table := table.entries.any(func(e): return e.item_id == &"canned_coffee")
	check(is_equal_approx(bar.value_current, 35.0) and fat.state == Fatigue.State.RESTED and is_equal_approx(stamina.value_max, fat.base_stamina_max) and in_table,
		"canned coffee restores 15 rest (20 -> %.0f, no longer tired); it is found in office desks" % bar.value_current)

	# Free roam: no drain, no penalty.
	bar.set_attribute(5.0, 100.0)
	var penalised := stamina.value_max
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	fat.advance(10.0)
	stamina.subtract(10.0)
	fat._process(0.1)
	var fr_max := stamina.value_max
	var fr_bar := bar.value_current
	GameMode.set_mode(GameMode.Mode.STORY)
	fat._update_state(true)
	check(is_equal_approx(penalised, fat.base_stamina_max * 0.5) and is_equal_approx(fr_max, fat.base_stamina_max) and fr_bar == 5.0
		and is_equal_approx(stamina.value_max, fat.base_stamina_max * 0.5),
		"free roam: no drain from time or stamina and full max stamina; story mode brings the penalty back")

	# Save / load.
	bar.set_attribute(25.0, 100.0)
	await frames(2)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	bar.set_attribute(100.0, 100.0)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var pl := find_player()
		var b2 = pl.get_attribute("fatigue") if pl else null
		return b2 != null and absf(b2.value_current - 25.0) < 0.5, 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(3)
	p = find_player() as EFTPlayer
	fat = p.get_node("Fatigue") as Fatigue
	bar = p.get_attribute("fatigue") as NeedAttribute
	stamina = p.get_attribute("stamina")
	check(absf(bar.value_current - 25.0) < 0.5 and fat.state == Fatigue.State.TIRED and is_equal_approx(stamina.value_max, fat.base_stamina_max * 0.75),
		"the Rest bar, the tired state and the max-stamina penalty are restored on load (%.1f, max %.1f)" % [bar.value_current, stamina.value_max])
	bar.set_attribute(100.0, 100.0)
	CogitoSceneManager.delete_save_slot(SLOT)
