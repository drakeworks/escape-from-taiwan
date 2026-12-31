extends "res://tools/qa/test_case.gd"
## WP-053: dialogue. The survivor's conversation (a resource): talking opens the subtitle box; choices
## branch; a choice with an item condition appears only when the player carries the items; actions set
## flags, start a mission, take and give items and call the speaker (follow / wait); keyboard input picks
## choices and continues; Escape leaves and restarting begins at the start node; texts go through tr().

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var pic : Node
var sv : Survivor
var mm : Node


func _count(id: StringName) -> int:
	return Dialogue.count_item(p, id)


func _key(k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	get_viewport().push_input(e)   # through the viewport, like a real key press
	await frames(3)
	var r := InputEventKey.new()
	r.keycode = k
	r.physical_keycode = k
	r.pressed = false
	get_viewport().push_input(r)
	await frames(3)


func _box() -> DialogueBox:
	return DialogueBox.current(get_tree())


func _talk() -> DialogueBox:
	sv.interact(pic)
	await frames(3)
	return _box()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	pic = p.player_interaction_component
	mm = get_node("/root/MissionManager")
	sv = (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).survivor
	var def := sv.dialogue
	check(def is DialogueDefinition and def.node(def.start) != null and sv.interaction_text == "Talk to Survivor", "the survivor has a dialogue resource; the prompt says \"Talk to Survivor\"")

	# Open: subtitle with speaker, line, choices; movement paused; the item choice is hidden.
	var box := await _talk()
	var texts := box.choice_texts() if box else []
	check(box != null and box._speaker.text == "Survivor" and box.line_text().begins_with("You came back") and texts.size() == 4
		and !texts.any(func(t): return "painkillers" in t) and bool(p.get("is_showing_ui")) and mm.get_flag("met_survivor", false),
		"talking opens the subtitle box (speaker, line, 4 choices; the painkiller choice hidden), pauses movement and sets a flag %s" % [texts])

	# Keyboard: 2 = "Wait here." (calls the speaker), Enter continues and ends.
	sv.set_mode(&"Follow")
	await _key(KEY_2)
	var waiting : bool = sv.mode == &"Wait" and box.line_text().begins_with("I will hold")
	await _key(KEY_ENTER)
	await frames(3)
	check(waiting and _box() == null and !bool(p.get("is_showing_ui")), "pressing 2 picks \"Wait here.\" (the survivor waits); Enter continues and the conversation ends")

	# Branch: "Do you need anything?" starts the painkiller request; Escape leaves.
	box = await _talk()
	await _key(KEY_3)
	var started : bool = mm.is_active(&"board_medicine") and box.line_text().contains("painkillers")
	await _key(KEY_ESCAPE)
	await frames(3)
	check(started and _box() == null, "\"Do you need anything?\" leads to the request and starts the painkiller mission; Escape leaves")

	# Restart from the start node; the item choice appears with 2 painkillers; actions take and give items.
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"painkillers", 2))
	var water0 := _count(&"bottled_water")
	box = await _talk()
	var restarted : bool = box.dialogue.history == [&"start"]
	texts = box.choice_texts()
	var idx := -1
	for i in texts.size():
		if "Here are the painkillers" in texts[i]:
			idx = i
	box.dialogue.choose(idx)
	await frames(2)
	var thanked : bool = box.line_text().begins_with("Thank you")
	box.dialogue.advance()
	await frames(2)
	var gave : bool = box.line_text().begins_with("Here, take this")
	box.dialogue.advance()
	await frames(3)
	check(restarted and idx >= 0 and texts.size() == 5 and thanked and gave and _count(&"painkillers") == 0 and _count(&"bottled_water") == water0 + 1
		and mm.get_flag("survivor_got_painkillers", false) and _box() == null,
		"talking again starts over; with 2 painkillers a fifth choice appears; giving them takes the painkillers, sets a flag and the survivor gives water back")

	# Translation: texts go through tr().
	var tr_res := Translation.new()
	tr_res.locale = "xx"
	tr_res.add_message("Goodbye.", "Zai jian.")
	tr_res.add_message("You came back. It is quiet up here, for now.", "Ni hui lai le.")
	TranslationServer.add_translation(tr_res)
	var old_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("xx")
	box = await _talk()
	var translated : bool = box.line_text() == "Ni hui lai le." and box.choice_texts().any(func(t): return t.ends_with("Zai jian."))
	box.dialogue.end()
	await frames(3)
	TranslationServer.set_locale(old_locale)
	TranslationServer.remove_translation(tr_res)
	check(translated, "dialogue lines and choices are translated through the active locale (tr keys are the English source texts)")
	Damageable.god_mode = false
