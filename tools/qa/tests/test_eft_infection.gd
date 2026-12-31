extends "res://tools/qa/test_case.gd"
## WP-031: infection. Bites raise exposure (scaled from the biting infected's bite_exposure); stages
## Clear / Mild / Moderate / Severe with a HUD row, a stage signal and a MissionManager event; below
## stage 2 it recovers by itself, from stage 2 it grows; symptoms (vision pulses, coughs that make
## VOICE noise and cost stamina, slower stamina regeneration); the accessibility setting turns the visual
## off; suppressant halts it, antiviral lowers it, rest helps at low stages; it never kills; free roam
## applies nothing; death caps it; it is saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_infection_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var inf : Infection
var se : StatusEffects
var stamina : CogitoAttribute


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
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


func _hit(amount: float, type: DamageInfo.Type, source: Node = null) -> void:
	await seconds(0.3)   # past the player's invulnerability window
	p.damageable.apply_damage(DamageInfo.new(amount, type, source))


func _row_text() -> String:
	return String(se.extras[&"infection"][1]) if se.extras.has(&"infection") else ""


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	inf = p.get_node_or_null("Infection") as Infection
	se = p.get_node("StatusEffects") as StatusEffects
	stamina = p.get_attribute("stamina")
	p.get_node("SurvivalNeeds").enabled = false
	se.settings = se.settings.duplicate()
	se.settings.bleed_chance_bite = 0.0
	check(inf != null and inf.exposure == 0.0 and inf.stage == 0 and !se.extras.has(&"infection"), "the EFT player has an Infection component at 0 exposure, stage Clear, no HUD row")
	inf.set_process(false)   # time is driven by advance() below

	# Bites raise exposure from the biter's settings; other damage does not.
	var biter := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	var bs := (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate() as InfectedSettings
	bs.bite_exposure = 0.3
	biter.settings = bs
	var stages := []
	inf.stage_changed.connect(func(s, prev): stages.append([s, prev]))
	var events := []
	var on_event := func(ev, key, amount, _d): if ev == &"infection_stage": events.append([key, amount])
	MissionManager.event_reported.connect(on_event)
	await _hit(6.0, DamageInfo.Type.BLUNT, biter)
	var after_blunt := inf.exposure
	await _hit(6.0, DamageInfo.Type.BITE, biter)
	check(after_blunt == 0.0 and is_equal_approx(inf.exposure, 30.0) and inf.stage == 1 and _row_text() == "Infection: Mild"
		and stages == [[1, 0]] and events.size() == 1 and events[0][0] == &"Mild",
		"a bite with bite_exposure 0.3 adds 30 exposure -> Mild (HUD row, stage signal, MissionManager event); a blunt hit adds none")
	biter.settings = load("res://game/characters/infected/walker.tres")
	await _hit(6.0, DamageInfo.Type.BITE, biter)
	check(is_equal_approx(inf.exposure, 50.0) and inf.stage == 2 and _row_text() == "Infection: Moderate", "a walker bite (0.2) adds 20 more -> Moderate (%.0f)" % inf.exposure)
	biter.free()

	# Time: recovery below stage 2, growth from stage 2.
	inf._set_exposure(30.0)
	inf.advance(5.0, 0.0)
	var recovered := inf.exposure
	inf._set_exposure(50.0)
	inf.advance(10.0, 0.0)
	check(is_equal_approx(recovered, 20.0) and is_equal_approx(inf.exposure, 60.0), "Mild recovers 2 per in-game hour (30 -> %.0f); Moderate grows 1 per hour (50 -> %.0f)" % [recovered, inf.exposure])
	inf._set_exposure(98.0)
	var hp := p.get_attribute("health") as CogitoAttribute
	hp.set_attribute(hp.value_max, hp.value_max)
	inf.advance(200.0, 0.0)
	check(inf.exposure == 100.0 and hp.value_current == hp.value_max and !p.is_dead, "it caps at 100 and never costs health (no game over)")

	# Symptoms: coughs (VOICE noise, stamina), vision pulses, slower stamina regeneration.
	inf._set_exposure(50.0)
	inf._cough_time = 0.0
	inf._blur_time = 0.0
	var noises := []
	var on_noise := func(e: NoiseEvent): if e.source == p: noises.append(e)
	NoiseSystem.noise_emitted.connect(on_noise)
	var pulses := [0]
	inf.vision_pulsed.connect(func(): pulses[0] += 1)
	stamina.set_attribute(stamina.value_max, stamina.value_max)
	ProjectSettings.set_setting(Infection.VISUAL_SETTING, false)
	inf.advance(0.0, 46.0)
	var pulses_off : int = pulses[0]
	var fx_off := inf._fx == null
	ProjectSettings.set_setting(Infection.VISUAL_SETTING, true)
	inf.advance(0.0, 46.0)   # 92 s: one cough (75 s), second pulse (visual on)
	await seconds(0.6)
	var fx_on := inf._fx != null and inf._fx.strength() > 0.05
	check(noises.size() == 1 and noises[0].type == NoiseEvent.Type.VOICE and is_equal_approx(noises[0].radius, 14.0)
		and is_equal_approx(stamina.value_current, stamina.value_max - 8.0),
		"Moderate: a cough after 75 s is a 14 m VOICE noise and costs 8 stamina (%d noises)" % noises.size())
	check(pulses_off == 1 and pulses[0] == 2 and fx_off and fx_on, "vision pulses every 45 s; with the accessibility setting off there is no visual, with it on the blur shows")
	var reg2 := float(stamina.regen_modifiers.get(&"infection", 1.0))
	inf._set_exposure(80.0)
	inf.advance(0.0, 0.0)
	var reg3 := float(stamina.regen_modifiers.get(&"infection", 1.0))
	check(is_equal_approx(reg2, 0.8) and is_equal_approx(reg3, 0.6) and is_equal_approx(stamina.effective_regen_multiplier(), 0.6 * stamina.regen_multiplier),
		"stamina regeneration x0.8 at Moderate, x0.6 at Severe (kept apart from the hunger multiplier)")

	# Suppressant: no growth, no symptoms, no penalty, dimmed row; wears off.
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"suppressant", 2))
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"antiviral_injector", 2))
	_use(&"suppressant")
	noises.clear()
	inf.advance(10.0, 100.0)
	var sup_ok : bool = inf.is_suppressed() and is_equal_approx(inf.exposure, 80.0) and noises.is_empty() and !stamina.regen_modifiers.has(&"infection") and float(se.extras[&"infection"][2]) < 1.0
	se.tick(901.0)
	check(sup_ok and !inf.is_suppressed() and is_equal_approx(float(stamina.regen_modifiers.get(&"infection", 1.0)), 0.6) and _count(&"suppressant") == 1,
		"the suppressant halts growth and symptoms for 15 minutes (row dimmed), then they return")

	# Antiviral lowers exposure; not used up when there is nothing to treat.
	_use(&"antiviral_injector")
	var after_av := inf.exposure
	inf._set_exposure(0.0)
	_use(&"antiviral_injector")
	check(is_equal_approx(after_av, 40.0) and _count(&"antiviral_injector") == 1 and !se.extras.has(&"infection"),
		"the antiviral lowers exposure by 40 (80 -> %.0f); at 0 it is not used up; the HUD row goes at Clear" % after_av)

	# Rest helps only at stage 0-1.
	inf._set_exposure(30.0)
	inf.rest(2.0)
	var rest1 := inf.exposure
	inf._set_exposure(50.0)
	inf.rest(2.0)
	check(is_equal_approx(rest1, 22.0) and is_equal_approx(inf.exposure, 50.0), "safehouse rest recovers 4 per hour at Mild (30 -> %.0f), nothing from Moderate on" % rest1)

	# Free roam: no exposure, no time.
	inf._set_exposure(50.0)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	biter = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	biter.settings = load("res://game/characters/infected/walker.tres")
	await _hit(6.0, DamageInfo.Type.BITE, biter)
	biter.free()
	noises.clear()
	inf.advance(10.0, 100.0)
	var fr_active := inf.is_active()
	GameMode.set_mode(GameMode.Mode.STORY)
	check(is_equal_approx(inf.exposure, 50.0) and noises.is_empty() and !fr_active, "free roam: bites add nothing, the infection neither grows nor coughs")

	# Death caps it.
	inf._set_exposure(90.0)
	p.get_node("PlayerDeath").return_to_safehouse()
	await frames(2)
	check(is_equal_approx(inf.exposure, 30.0) and inf.stage == 1, "returning to the safehouse after death leaves at most 30 exposure (%.0f)" % inf.exposure)

	# Save / load.
	inf._set_exposure(55.0)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	inf._set_exposure(0.0)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var pl := find_player()
		var i2 = pl.get_node_or_null("Infection") if pl else null
		return i2 != null and is_equal_approx(i2.exposure, 55.0), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(2)
	p = find_player() as EFTPlayer
	inf = p.get_node("Infection") as Infection
	stamina = p.get_attribute("stamina")
	se = p.get_node("StatusEffects") as StatusEffects
	check(is_equal_approx(inf.exposure, 55.0) and inf.stage == 2 and is_equal_approx(float(stamina.regen_modifiers.get(&"infection", 1.0)), 0.8) and _row_text() == "Infection: Moderate",
		"exposure, stage, stamina penalty and HUD row are restored on load")
	NoiseSystem.noise_emitted.disconnect(on_noise)
	MissionManager.event_reported.disconnect(on_event)
	inf._set_exposure(0.0)
	CogitoSceneManager.delete_save_slot(SLOT)
