extends "res://tools/qa/test_case.gd"
## WP-109 (D-206): power upgrades and lab formulas (PowerUpgrades, the SerumBench in the Nangang lab, its menu).
## - Items: the serum sample and nine research notes; samples and notes placed at the lab sites in five regions;
##   medicine cabinets sometimes hold a sample.
## - At the bench the notes carried are filed; a power without its note, or without samples, cannot be refined.
## - Regenerate refined to I (1 sample): 20% less serum, a quarter less recharge, "Regenerate I" in the HUD.
## - Refined to II (2 samples): it heals 30% more (65); then it is fully refined.
## - Tiers and filed notes survive a save and load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_upgrades_%d" % OS.get_process_id()

var p : EFTPlayer
var caster : PowerCaster


func _n(id: StringName) -> int:
	return Money.count(p.inventory_data, id)


func _cast_regen() -> PowerEffect:
	var holder := {"fx": null}
	var cb := func(_id, fx): holder.fx = fx
	caster.cast_effect.connect(cb)
	caster.cooldowns.clear()
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	caster.cast_effect.disconnect(cb)
	return holder.fx


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Fatigue", "Infection", "StatusEffects"]:
		p.get_node(n).enabled = false
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	caster = p.get_node("PowerCaster") as PowerCaster

	# Items and where they are.
	var ids : Array = [PowerUpgrades.SAMPLE]
	for id in caster.power_ids():
		ids.append(PowerUpgrades.formula_item(id))
	var missing := ids.filter(func(i): return !ItemDatabase.has_item(i))
	var placed := {}
	for list in [NangangLab.CONTAINERS, ZhongheSouth.CONTAINERS, TamsuiRegion.CONTAINERS, KeelungRegion.CONTAINERS, SongshanRegion.CONTAINERS]:
		for c in list:
			if c.size() > 6:
				for it in c[6]:
					placed[it] = int(placed.get(it, 0)) + 1
	var notes_placed := caster.power_ids().filter(func(id): return placed.has(PowerUpgrades.formula_item(id))).size()
	var cab := load("res://game/items/loot_tables/medicine_cabinet.tres") as LootTable
	var rolled := 0
	for s in 300:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		for pair in cab.roll(rng):
			if pair[0] == PowerUpgrades.SAMPLE:
				rolled += 1
	check(missing.is_empty() and ids.size() == 10 and notes_placed == 9 and int(placed.get(PowerUpgrades.SAMPLE, 0)) == 7 and rolled > 0,
		"the sample and 9 research notes exist; all 9 notes and 7 samples are placed at lab sites in five regions; medicine cabinets hold samples (%d in 300 rolls)" % rolled)

	# The bench.
	var lab := get_tree().current_scene.find_children("*", "NangangLab", true, false)[0] as NangangLab
	var bench := lab.serum_bench
	for id in [&"regenerate", &"puppet"]:
		caster.unlock(id)
	caster.equip(&"regenerate")
	Money.give(p.inventory_data, &"formula_regenerate", 1)
	bench.interact(p.player_interaction_component)
	await frames(3)
	var menu := bench.menu
	var r0 := menu.rows()
	check(menu.is_open() and _n(&"formula_regenerate") == 0 and PowerUpgrades.known(&"regenerate") and !PowerUpgrades.known(&"puppet")
		and r0[&"regenerate"][2] == true and r0[&"puppet"][2] == true
		and PowerUpgrades.blocker(p.inventory_data, &"regenerate").begins_with("Needs 1 serum sample") and PowerUpgrades.blocker(p.inventory_data, &"puppet") == "Needs its research note.",
		"the bench (in Lab A) files the research note carried; no samples, or no note (Puppet), and nothing can be refined")

	Money.give(p.inventory_data, PowerUpgrades.SAMPLE, 3)
	menu.refresh()
	var r1 := menu.rows()
	var why := menu.refine(&"regenerate")
	var after_i := menu.rows()
	check(r1[&"regenerate"][2] == false and r1[&"regenerate"][1] == "Refine to I (1 sample)" and why == "" and PowerUpgrades.tier(&"regenerate") == 1
		and _n(PowerUpgrades.SAMPLE) == 2 and after_i[&"regenerate"][0] == "Regenerate I" and caster.hud_text().begins_with("[Q] Regenerate I  ("),
		"with samples, Regenerate is refined to I (1 sample used); the HUD says 'Regenerate I'")
	menu.close_menu()
	await frames(2)
	var fx1 = await _cast_regen()
	check(fx1 != null and fx1.tier == 1 and is_equal_approx(caster.cost_of(&"regenerate"), 20.0) and p.get_attribute("serum").value_current == 80.0
		and is_equal_approx(caster.cooldown_of(&"regenerate"), 22.5) and caster.cooldown_left(&"regenerate") <= 22.5 and caster.cooldown_left(&"regenerate") > 20.0,
		"Refined: a cast costs 20 serum (not 25) and recharges in 22.5 s (not 30)")
	var wr : WeakRef = weakref(fx1)
	fx1 = null
	await wait_until(func(): return wr.get_ref() == null, 7.0)

	bench.interact(p.player_interaction_component)
	await frames(2)
	menu.refine(&"regenerate")
	var after_ii := menu.rows()
	menu.close_menu()
	p.get_attribute("health").set_attribute(30.0, 100.0)
	var fx2 = await _cast_regen()
	var wr2 : WeakRef = weakref(fx2)
	var t2 : int = fx2.tier if fx2 else -1
	fx2 = null
	await wait_until(func(): return wr2.get_ref() == null, 7.0)
	await frames(3)
	var healed : float = p.get_attribute("health").value_current - 30.0
	check(PowerUpgrades.tier(&"regenerate") == 2 and _n(PowerUpgrades.SAMPLE) == 0 and t2 == 2 and absf(healed - 65.0) < 1.5
		and after_ii[&"regenerate"][0] == "Regenerate II" and after_ii[&"regenerate"][1] == "Fully refined" and after_ii[&"regenerate"][2] == true,
		"refined to II (2 samples): it heals %.0f instead of 50; then fully refined" % healed)

	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.set_global(PowerUpgrades.KEY, {})
	CogitoSceneManager.load_game(SLOT)
	await seconds(1.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	check(PowerUpgrades.tier(&"regenerate") == 2 and PowerUpgrades.known(&"regenerate") and PowerUpgrades.tier(&"puppet") == 0,
		"the tiers and the filed notes survive a save and load")
	CogitoSceneManager.delete_save_slot(SLOT)
