extends "res://tools/qa/test_case.gd"
## WP-071 stage 2: Act 1's first day in Xinyi South, played through with short lines (StorySequence.fast)
## from the flags the fever night leaves: Uncle Kao in the lobby, Ah-Hui at the FamiWay and then in the
## kitchen, Kao's painkillers (his conversation), Uncle Rage. A second evaluate() replays nothing.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	for f in ["a1_prologue_done", "a1_home", "a1_fever_done"]:
		mm.set_flag(f, true)
	var director := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	var p := StoryKit.player(get_tree())
	director.evaluate()
	await wait_until(func(): return director.stage == "lobby", 20.0)
	var kao := director.kao
	check(kao != null and kao.protected and !kao.is_in_group("interactable") and kao.dialogue == null
			and director.xinyi.survivor == null and is_instance_valid(director.dr_lin) and mm.is_active(&"a1_morning"),
		"morning: Uncle Kao guards the lobby (replacing the placeholder survivor), Dr. Lin is in the flat")

	p.global_position = kao.global_position + Vector3(-2.0, 0.2, 0.0)
	await wait_until(func(): return director.stage == "find_hui", 30.0)
	check(_in_order(director.spoken, ["a1_morning.01", "a1_morning.02", "a1_morning.09"]) and mm.is_completed(&"a1_morning")
			and mm.is_active(&"a1_ah_hui") and is_instance_valid(director.ah_hui),
		"meeting Kao plays the morning scene; next, find Ah-Hui at the FamiWay")
	var hui := director.ah_hui
	var back : Rect2 = director.xinyi.store.areas[&"back_room"]
	var local := director.xinyi.store.to_local(hui.global_position)
	check(back.grow(0.5).has_point(Vector2(local.x, local.z)), "Ah-Hui hides in the FamiWay's stockroom")

	p.global_position = hui.global_position + Vector3(0.0, 0.2, 1.5)
	await wait_until(func(): return director.stage == "hui_home", 30.0)
	check(mm.get_flag("a1_hui_met", false) and _in_order(director.spoken, ["a1_supply.02", "a1_supply.04"])
			and is_instance_valid(director.ah_hui) and director.ah_hui != hui
			and director.xinyi.safehouse.flat_rect().grow(0.2).has_point(Vector2(director.ah_hui.global_position.x, director.ah_hui.global_position.z)),
		"found: Ah-Hui moves into the flat")

	mm.start(XinyiSouth.FIRST_MISSION)
	mm.complete(XinyiSouth.FIRST_MISSION, true)   # the Supply Run (its own tests play it)
	p.global_position = director.ah_hui.global_position + Vector3(1.0, 0.2, 0.0)
	await wait_until(func(): return director.stage == "pills", 30.0)
	check(mm.get_flag("a1_hui_home", false) and mm.is_completed(&"a1_ah_hui") and _in_order(director.spoken, ["a1_supply.05", "a1_supply.07"])
			and kao.is_in_group("interactable") and kao.dialogue and kao.dialogue.id == &"a1_kao_pills",
		"with the supplies home, Ah-Hui takes the kitchen and Kao has something to ask [%s %s %s %s %.1f]" % [director.stage, mm.is_completed(XinyiSouth.FIRST_MISSION), mm.get_flag("a1_hui_home", false), director.spoken.slice(-3), p.global_position.distance_to(director.ah_hui.global_position)])

	# Kao's conversation: the request.
	var box := DialogueBox.open(kao.dialogue, kao, p.get("player_interaction_component"))
	await frames(3)
	_choose(box, "What does she need?")
	await frames(2)
	_choose(box, "I'll find some.")
	await frames(3)
	check(mm.is_active(&"a1_kao_pills") and box.voice_line_id == "a1_kao_pills.look", "Kao asks for painkillers; 'Ah-Hui's Back' starts")
	box.dialogue.end()
	await frames(3)
	StoryKit.give(get_tree(), &"painkillers", 2)
	await frames(3)
	var knives := StoryKit.count(get_tree(), &"kitchen_knife")
	box = DialogueBox.open(kao.dialogue, kao, p.get("player_interaction_component"))
	await frames(3)
	_choose(box, "Here are the painkillers.")
	await frames(3)
	if box and is_instance_valid(box) and box.dialogue.current and box.dialogue.current.id == &"give":
		box.dialogue.advance()
	await frames(3)
	if box and is_instance_valid(box):
		box.dialogue.end()
	check(mm.get_flag("a1_kao_pills_done", false) and mm.is_completed(&"a1_kao_pills") and StoryKit.count(get_tree(), &"painkillers") == 0
			and StoryKit.count(get_tree(), &"kitchen_knife") == knives + 1,
		"the painkillers go to Kao; he gives Zhen his old knife [%s %s %s %s]" % [mm.get_flag("a1_kao_pills_done", false), mm.status(&"a1_kao_pills"), StoryKit.count(get_tree(), &"painkillers"), StoryKit.count(get_tree(), &"kitchen_knife") - knives])

	# Uncle Rage.
	await wait_until(func(): return director.stage == "rage" and director.rage_infected.size() == 4, 20.0)
	var door = director.xinyi.safehouse.doors["street"]
	check(mm.is_active(&"a1_rage") and door.is_open and kao.mode == &"Wait", "infected break in from the street; Kao holds the lobby")
	var health_before := float(kao.health.value_current)
	for inf in director.rage_infected:
		if is_instance_valid(inf):
			inf.get_node("Damageable").apply_damage(DamageInfo.new(5000.0, DamageInfo.Type.BLUNT, p))
	await wait_until(func(): return director.stage == "tower", 30.0)   # stage 3 carries on into the tower
	var caster = p.get_node("PowerCaster")
	check(caster.is_unlocked(&"uncle_rage") and mm.is_completed(&"a1_rage") and mm.get_flag("a1_rage_done", false)
			and _in_order(director.spoken, ["a1_rage.01", "a1_rage.05", "a1_rage.08", "a1_rage.10"]) and !kao.is_dead
			and float(kao.health.value_current) >= health_before,
		"the lobby holds: Uncle Rage unlocked; Kao unhurt")

	var n := director.spoken.size()
	director.evaluate()
	await frames(10)
	check(director.spoken.size() == n and director.stage == "tower" and get_tree().get_nodes_in_group(&"act1_director").size() == 1
			and director.xinyi.find_children("UncleKao", "", false, false).size() == 1,
		"evaluating again (as after a load) replays nothing and places no second Kao")
	StorySequence.fast = false


func _choose(box: DialogueBox, text: String) -> void:
	if box == null or !is_instance_valid(box):
		return
	var cs : Array = box.dialogue.choices()
	for i in cs.size():
		if cs[i].text == text:
			box.dialogue.choose(i)
			return
	push_warning("no choice %s in %s" % [text, cs.map(func(c): return c.text)])


func _in_order(spoken: Array, ids: Array) -> bool:
	var i := 0
	for s in spoken:
		if i < ids.size() and s == ids[i]:
			i += 1
	return i == ids.size()
