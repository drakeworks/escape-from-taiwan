extends "res://tools/qa/test_case.gd"
## WP-071 stage 1: the FamiWay prologue and the fever night, played through with short lines
## (StorySequence.fast). New Game starts in the prologue; the back door leads home to Taipei; Act1Director
## runs the fever night; a second evaluate() does not replay it.

const PROLOGUE := "res://game/story/prologue/famiway_prologue.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	var menu : Node = load("res://game/menus/eft_main_menu.tscn").instantiate()
	check(str(menu.get_node("MainMenu").get("start_game_scene")) == PROLOGUE, "New Game starts in the FamiWay prologue")
	menu.free()

	CogitoSceneManager.start_new_game(PROLOGUE)
	var pro := await wait_for_scene("FamiWayPrologue", 60.0) as FamiWayPrologue
	check(pro != null, "the prologue scene loads")
	if pro == null:
		return
	await frames(10)
	var p := StoryKit.player(get_tree())
	var counter : Rect2 = pro.store.areas[&"counter"]
	var local := pro.store.to_local(p.global_position)
	check(!pro.store.outbreak and pro.store.power_on and !CogitoSceneManager.saving_enabled
			and Weather.find(get_tree()).state == Weather.State.RAIN and !pro.shutter.is_closed
			and counter.grow(0.3).has_point(Vector2(local.x, local.z)),
		"before the outbreak: a stocked, lit FamiWay in the rain; Zhen behind the counter; saving off")

	pro.start()
	var fighting := await wait_until(func(): return pro.stage == "fight", 90.0)
	var expected := ["a1_prologue.01", "a1_prologue.05", "kiosk.news_1", "a1_prologue.09", "a1_prologue.10", "a1_prologue.14", "a1_prologue.15", "a1_prologue.19"]
	check(fighting and _in_order(pro.spoken, expected),
		"the shift plays in order (regulars, the kiosk news, Ah-Hui, the porter): %s" % [pro.spoken])
	var pic = p.get("player_interaction_component")
	var armed := await wait_until(func(): return pic.is_wielding and pic.equipped_wieldable_item and EFTItemData.of(pic.equipped_wieldable_item).id == &"golf_umbrella", 5.0)
	check(armed, "when the porter turns, the big umbrella is in his hand")
	var mm := get_node("/root/MissionManager")
	check(mm.is_active(&"a1_prologue") and is_instance_valid(pro.porter_infected) and !pro.npcs.has("porter"),
		"the porter turns: an infected in his place, the mission 'The Last Shift' starts")

	# Stop the porter (a player kill).
	var dmg = pro.porter_infected.get_node("Damageable")
	dmg.apply_damage(DamageInfo.new(5000.0, DamageInfo.Type.BLUNT, p))
	var shutter_time := await wait_until(func(): return pro.stage == "shutter", 20.0)
	await wait_until(func(): return !pro.sequence or !is_instance_valid(pro.sequence), 10.0)
	check(shutter_time and mm.is_objective_done(&"a1_prologue", &"porter") and pro.outside_infected.size() == 2,
		"with the porter down, more come up the lane and the shutter is next")

	pro.shutter.control.interact(p.get("player_interaction_component"))
	var shut := await wait_until(func(): return pro.stage == "closed", 30.0)
	await wait_until(func(): return pro.spoken.has("a1_prologue.26"), 10.0)
	var exposure := float(p.get_node("Infection").get("exposure"))
	check(shut and pro.shutter.is_closed and !pro.shutter.blocker.disabled and exposure > 0.0
			and pro.outside_infected.is_empty() and !pro.npcs.has("hui")
			and _in_order(pro.spoken, ["a1_prologue.23", "a1_prologue.24", "a1_look.01", "a1_look.02", "a1_prologue.25", "a1_prologue.26"]) and get_node("/root/MissionManager").get_flag("a1_ting_saw", false),
		"pulling the shutter: Zhen is bitten (exposure %.2f), the shop is shut, the others slip out the back [%s %s %s %s %s %s]"
			% [exposure, shut, pro.shutter.is_closed, pro.shutter.blocker.disabled, pro.outside_infected.size(), pro.npcs.keys(), pro.spoken.slice(-5)])

	pro.on_back_door(p.get("player_interaction_component"))
	var taipei := await wait_for_scene("TaipeiRegion", 120.0)
	check(taipei != null and mm.is_completed(&"a1_prologue") and mm.get_flag("a1_prologue_done", false)
			and CogitoSceneManager.saving_enabled,
		"the back door leads home to Taipei; the prologue is complete and saving is back on")
	if taipei == null:
		return
	await frames(20)
	p = StoryKit.player(get_tree())
	check(float(p.get_node("Infection").get("exposure")) > 0.0 and p.global_position.distance_to(SafehouseInterior.START) < 4.0,
		"Zhen arrives on his balcony, still bitten")

	# The fever night.
	var director := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	check(director != null, "Taipei has the Act 1 director")
	Act1Director.auto_run = true   # supply_run_allowed() follows the story while it runs
	check(!Act1Director.supply_run_allowed(get_tree()), "the Supply Run waits for the fever night")
	Act1Director.auto_run = false
	director.evaluate()
	var at_door := await wait_until(func(): return director.stage == "door", 30.0)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var hour := float(env.get("time_of_day"))
	check(at_door and mm.is_active(&"a1_fever") and is_instance_valid(director.dr_lin) and absf(hour - Act1Director.ARRIVAL_HOUR) < 0.3
			and Weather.find(get_tree()).state == Weather.State.RAIN,
		"home at night (%.2f h, rain): Dr. Lin knocks on the flat door" % hour)
	var doses_before := StoryKit.count(get_tree(), &"suppressant")
	var door = director.xinyi.safehouse.doors["flat"]
	door.open_door(p)
	var done := await wait_until(func(): return director.stage == "lobby", 60.0)   # stage 2 waits in the lobby next
	hour = float(env.get("time_of_day"))
	var caster = p.get_node("PowerCaster")
	check(done and mm.get_flag("a1_fever_done", false) and mm.is_completed(&"a1_fever"),
		"opening the door: the injection, the dream, the morning; 'The Fever' completes")
	check(caster.is_unlocked(&"divine_slipper") and caster.get("equipped") == &"divine_slipper"
			and _in_order(director.spoken, ["a1_fever.10", "a1_fever.11", "a1_fever.16", "a1_fever.17", "a1_fever.21", "a1_rules.01", "a1_rules.05"]),
		"Grandpa's dream gives the Divine Slipper (unlocked and equipped)")
	check(absf(hour - Act1Director.MORNING_HOUR) < 0.3 and float(p.get_node("Infection").get("exposure")) == 0.0
			and StoryKit.count(get_tree(), &"suppressant") == doses_before + Act1Director.DOSES,
		"morning at %.2f h: the fever has broken and Dr. Lin leaves %d doses" % [hour, Act1Director.DOSES])
	Act1Director.auto_run = true
	check(Act1Director.supply_run_allowed(get_tree()), "after the fever night the Supply Run can start")
	Act1Director.auto_run = false

	var lin := director.dr_lin
	var spoken := director.spoken.size()
	director.evaluate()
	await frames(10)
	check(director.dr_lin == lin and director.spoken.size() == spoken and director.stage == "lobby",
		"evaluating again (as after a load) replays nothing; Dr. Lin stays in the flat")
	StorySequence.fast = false


func _in_order(spoken: Array, ids: Array) -> bool:
	var i := 0
	for s in spoken:
		if i < ids.size() and s == ids[i]:
			i += 1
	return i == ids.size()
