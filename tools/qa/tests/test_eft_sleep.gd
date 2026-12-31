extends "res://tools/qa/test_case.gd"
## WP-044: sleep in the safehouse. The bed has F (rest and save) and E (sleep). Sleep is refused with the
## flat door unbolted, with infected within 20 m and while bleeding. Sleeping until morning skips to
## 06:00: hunger and thirst decay over the hours, the rest bar refills, infection rests (Mild recovers),
## painkillers run out, health comes back, a cleared spawn zone's respawn clock and a store's spoilage
## clock move on, and the game autosaves. Free roam: no sleep.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_sleep_%d" % OS.get_process_id()

var p : EFTPlayer
var pic


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	for n in ["SurvivalNeeds", "Fatigue", "Infection", "StatusEffects"]:
		p.get_node(n).set_process(false)   # only the sleep moves time here
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var sh := xs.safehouse
	var bed := sh.bed
	bed.save_slot = SLOT
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	check(bed.interaction_nodes.size() == 2 and bed.interaction_nodes.any(func(n): return n is AltInteraction and n.input_map_action == "interact2" and n.interaction_text == "Sleep")
		and bed.door == sh.doors["flat"] and env != null,
		"the bed offers F rest/save and E sleep; it knows the flat door")

	# Refusals.
	var door : SurvivalDoor = sh.doors["flat"]
	door.is_locked = false
	var r1 := bed.sleep_refusal()
	door.is_locked = true
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = bed.global_position + Vector3(4, 0, 0)
	await frames(3)
	var r2 := bed.sleep_refusal()
	inf.queue_free()
	await frames(3)
	var se := p.get_node("StatusEffects") as StatusEffects
	se.add(&"bleeding")
	var r3 := bed.sleep_refusal()
	se.remove(&"bleeding")
	check(r1 == "Bolt the door first." and r2 == "You can't sleep with infected this close." and r3 == "You are bleeding. Treat it first." and bed.sleep_refusal() == "",
		"no sleep with the door unbolted, infected within 20 m, or bleeding; otherwise allowed")

	# Sleep until morning from 22:00.
	env.set_time_of_day(22.0)
	var hunger := p.get_attribute("hunger") as CogitoAttribute
	var thirst := p.get_attribute("thirst") as CogitoAttribute
	var rest := p.get_attribute("fatigue") as CogitoAttribute
	var hp := p.get_attribute("health") as CogitoAttribute
	hunger.set_attribute(80.0, 100.0)
	thirst.set_attribute(80.0, 100.0)
	rest.set_attribute(20.0, 100.0)
	hp.set_attribute(50.0, hp.value_max)
	var infection := p.get_node("Infection") as Infection
	infection._set_exposure(30.0)
	se.add(&"painkillers")
	var pop := xs.population
	var pt0 := pop.play_time
	var sp := xs.store.get_node("Power") as StorePower
	var unpow0 := sp.hours_unpowered
	var slept := []
	bed.slept.connect(func(h): slept.append(h))
	var hours := TimeSkip.hours_until(env.time_of_day, 6.0)
	var res := bed.sleep(hours, pic)
	await seconds(0.5)
	var survival := p.get_node("SurvivalNeeds") as SurvivalNeeds
	var exp_hunger := 80.0 - 100.0 * 8.0 / survival.settings.hunger_hours_to_empty
	var real_s := 8.0 / GameTime.hours_per_second(get_tree())
	check(res.ok and is_equal_approx(hours, 8.0) and absf(env.time_of_day - 6.0) < 0.01 and slept == [8.0], "sleeping until morning from 22:00 skips 8 hours to %s" % TimeSkip.clock_text(env.time_of_day))
	check(absf(hunger.value_current - exp_hunger) < 0.1 and thirst.value_current < 80.0 and rest.value_current == 100.0 and hp.value_current > 50.0 + hp.value_max * 0.3,
		"over the night hunger and thirst drop (%.1f, %.1f), the rest bar refills, health comes back (%.0f)" % [hunger.value_current, thirst.value_current, hp.value_current])
	check(infection.exposure < 20.0 and !se.has(&"painkillers"), "infection rests (Mild 30 -> %.0f) and painkillers run out" % infection.exposure)
	check(absf(pop.play_time - pt0 - real_s) < 1.0 and absf(sp.hours_unpowered - unpow0 - 8.0) < 0.05,
		"the population's respawn clock (+%.0f s) and the store's spoilage clock (+%.0f h) move on" % [pop.play_time - pt0, sp.hours_unpowered - unpow0])
	check(res.saved and CogitoSceneManager.slot_exists(SLOT), "the game is saved after sleeping")

	# The menu: buttons, nap, close.
	bed.interact_alt(pic)
	await frames(2)
	var m := bed.menu
	var names := [m._box.get_children().map(func(b): return String(b.name))]
	var open_ok := m.is_open and p.is_showing_ui
	var t0 : float = env.time_of_day
	m.choose("nap")
	await seconds(1.5)
	check(open_ok and names.size() == 1 and names[0].has("Sleep_morning") and names[0].has("Sleep_nap") and names[0].has("Cancel") and absf(env.time_of_day - fmod(t0 + 2.0, 24.0)) < 0.01 and !m.is_open and !p.is_showing_ui,
		"E opens the sleep menu (pauses the player); a nap skips 2 hours and closes it")

	# Free roam.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var fr := bed.sleep(4.0)
	GameMode.set_mode(GameMode.Mode.STORY)
	check(!fr.ok and fr.reason == "No sleeping in free roam.", "free roam: no sleeping")
	CogitoSceneManager.delete_save_slot(SLOT)
