extends "res://tools/qa/test_case.gd"
## World streaming: sections load/unload by distance (background loading), section object state
## survives unloading and is saved/loaded through the save-provider API.

func _section_door(section: WorldSection) -> CogitoDoor:
	return section.content.get_node("Door/Door") if section.content else null


func run() -> void:
	CogitoSceneManager.delete_save_slot("qa_stream")
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	var streamer : WorldStreamer = world.get_node("Sections/WorldStreamer")
	var north : WorldSection = world.get_node("Sections/North")
	await frames(10)
	check(streamer.sections.size() == 3, "streamer found 3 sections")
	check(streamer.get_loaded_sections().is_empty(), "no section loaded at spawn (all far away)")

	var loaded_signals := []
	streamer.section_loaded.connect(func(s): loaded_signals.append(s.name))

	# Approach the north section.
	place_player(p, Vector3(0, 0.85, -42), Vector3(0, 0.85, -80))
	check(await wait_until(func(): return north.is_loaded(), 5.0), "north section streams in when approached")
	check(loaded_signals.has("North"), "section_loaded signal emitted")
	check(north.content != null and north.content.is_in_group(CogitoSceneState.SECTION_CONTENT_GROUP), "content instanced and tagged")
	check(!world.get_node("Sections/East").is_loaded(), "east section still unloaded")
	await frames(5)

	# Change section state: open its door.
	var door := _section_door(north)
	check(door != null and !door.is_open, "section door present and closed")
	door.open_door(p)
	await frames(10)
	check(door.is_open, "door opened")
	var scene_state := CogitoSceneState.new()
	scene_state.capture(get_tree())
	var leaked := false
	for st in scene_state.saved_states:
		if str(st["node_path"]).contains("/Sections/North/"):
			leaked = true
	check(!leaked, "scene-level save skips section-owned objects")

	# Walk away: unload, state kept in memory.
	place_player(p, Vector3(0, 0.85, 8), Vector3(0, 0.85, -10))
	check(await wait_until(func(): return !north.is_loaded(), 5.0), "north section unloads when far away")
	check(north.content == null, "content freed")
	check(streamer.section_states.has(&"North"), "unloaded section's state kept by the streamer")

	# Come back: state re-applied.
	place_player(p, Vector3(0, 0.85, -42), Vector3(0, 0.85, -80))
	await wait_until(func(): return north.is_loaded(), 5.0)
	await frames(5)
	door = _section_door(north)
	check(door != null and door.is_open, "door still open after unload/reload")

	# Save with the section loaded, close the door, load: open again.
	CogitoSceneManager.save_game("qa_stream")
	door.close_door()
	await frames(5)
	check(!door.is_open, "door closed before loading")
	CogitoSceneManager.load_game("qa_stream")
	await wait_until(func(): return north.is_loaded(), 5.0)
	await frames(5)
	door = _section_door(north)
	check(door != null and door.is_open, "section state restored from the save game")

	# Hysteresis: between load and unload distance nothing changes.
	place_player(p, Vector3(0, 0.85, -22), Vector3(0, 0.85, -80)) # 43 m from the box: > load 35, < unload 50
	await frames(30)
	check(north.is_loaded(), "stays loaded inside the hysteresis band")
	CogitoSceneManager.delete_save_slot("qa_stream")
