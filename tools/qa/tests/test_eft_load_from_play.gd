extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 600
## WP-197: a save loaded while playing in the same region. The state used to be put onto the region in place, whose
## story went on from where it was: play past a moment, load the save from before it, and the mission could never be
## finished. Also what the mission bots found on the way: a scene left half-way starts over with its mission; a load
## outdoors does not "return" the player to the safehouse; nothing is saved while a game is being loaded.

const SLOT := "qa_from_play"


func _reload(slot: String) -> bool:
	var id := _scene_id()
	CogitoSceneManager.load_game(slot)
	var ok := await wait_until(func(): return _scene_id() != id and find_player() != null, 200.0)
	await seconds(1.5)
	return ok


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.saving_enabled = true
	CogitoSceneManager.reload_on_load = true
	Act1Director.auto_run = true
	XinyiSouth.auto_start_missions = true
	var mm := get_node(^"/root/MissionManager")
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 200.0)
	mm.set_flag("a1_prologue_done", true)
	var d : Act1Director = get_tree().get_first_node_in_group(&"act1_director")
	d.evaluate()
	check(await wait_until(func(): return d.stage == "door", 40.0) and mm.is_active(&"a1_fever"), "the fever night: someone is at the door")
	CogitoSceneManager.save_game(SLOT)
	var line : int = d.spoken.size()
	d.xinyi.safehouse.doors.get("flat").open_door(find_player())
	check(await wait_until(func(): return mm.is_objective_done(&"a1_fever", &"door"), 30.0), "the door is answered (%d lines so far)" % line)
	var old := _scene_id()
	CogitoSceneManager.load_game(SLOT)
	check(CogitoSceneManager.is_loading, "a load from play builds the region anew")
	var t := FileAccess.get_modified_time(CogitoPlayerState.get_file_path(SLOT))
	var was : Dictionary = CogitoPlayerState.load_from_slot(SLOT).global_state.duplicate()
	mm.set_flag("qa_after_load", true)
	CogitoSceneManager.save_game(SLOT)
	check(CogitoPlayerState.load_from_slot(SLOT).global_state == was, "nothing is saved over it meanwhile (%d)" % t)
	check(await wait_until(func(): return _scene_id() != old and find_player() != null, 200.0), "the region is new")
	d = get_tree().get_first_node_in_group(&"act1_director")
	check(!CogitoSceneManager.is_loading and !mm.get_flag("qa_after_load", false), "the save's flags hold")
	check(await wait_until(func(): return d.stage == "door", 40.0), "the night starts over: he knocks again")
	check(mm.is_active(&"a1_fever") and mm.is_objective_active(&"a1_fever", &"door") and !mm.is_objective_done(&"a1_fever", &"door"),
		"and its mission with it (it was marked failed, and could not start again) [%s]" % mm.status(&"a1_fever"))
	await seconds(1.0)
	d.xinyi.safehouse.doors.get("flat").open_door(find_player())
	check(await wait_until(func(): return mm.is_objective_done(&"a1_fever", &"door"), 30.0), "the door can be answered again")

	# Outdoors, with only the way home left to do.
	Act1Director.auto_run = false
	mm.reset()
	mm.state[&"supply_run"] = {"status": mm.Status.ACTIVE, "progress": {&"drinks": 2, &"meals": 2, &"medicine": 2, &"back": 0, &"key": 0}, "elapsed": 0.0, "completions": 0}
	find_player().global_position = Vector3(-60.0, 1.0, 150.0)
	await seconds(0.5)
	CogitoSceneManager.save_game(SLOT)
	check(await _reload(SLOT), "a save from the street loads")
	await seconds(2.0)
	check(!mm.is_completed(&"supply_run") and mm.is_objective_active(&"supply_run", &"back"), "it does not bring the supplies home by itself")
	check(!SafeZone.player_is_safe(find_player()), "nor count him safe out there")
	var home : Vector3 = get_tree().current_scene.find_child("XinyiSouth", true, false).safehouse.flat_point(2.0, 4.6)
	find_player().global_position = home + Vector3(0, 1.0, 0)
	check(await wait_until(func(): return mm.is_objective_done(&"supply_run", &"back"), 10.0), "walking in does")

	# The key that begins a conversation does not also answer in it.
	d = get_tree().get_first_node_in_group(&"act1_director")
	var p := find_player()
	var kao : Survivor = StoryKit.npc(get_tree().current_scene, "QaKao", "Uncle Kao", &"uncle_kao", Vector3(-60.0, 0.15, 150.0), &"character.survivor_a", Color.WHITE, load(Act1Director.KAO_DIALOGUE))
	kao.story_npc = false
	kao.add_to_group("interactable")
	kao.set_mode(&"Wait")
	await seconds(1.0)
	var box : DialogueBox = null
	for i in 12:
		place_player(p, kao.global_position + Vector3(sin(i * TAU / 12.0), 0, cos(i * TAU / 12.0)) * 1.3 + Vector3(0, 0.82, 0), kao.global_position + Vector3(0, 1.2, 0))
		await seconds(0.4)
		place_player(p, p.global_position, kao.global_position + Vector3(0, 1.2, 0))
		await frames(4)
		if p.player_interaction_component.interaction_raycast.get_collider() == kao:
			break
	var key := InputEventAction.new()
	key.action = &"interact"
	key.pressed = true
	send(key)
	await frames(4)
	box = DialogueBox.current(get_tree())
	check(box != null and box.dialogue.current != null and box.dialogue.current.id == &"start" and box.choice_texts().size() >= 3,
		"the key that starts the talk with Uncle Kao does not pick the first answer [%s]" % (box.dialogue.current.id if box and box.dialogue.current else "no talk"))
	send(key)
	await frames(4)
	check(box != null and is_instance_valid(box) and box.dialogue.current != null and box.dialogue.current.id == &"need", "pressed again, it does")
