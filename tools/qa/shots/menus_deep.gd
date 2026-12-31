extends "res://tools/qa/test_case.gd"
## The menus of WP-207: main menu with saves, a question, every options page, the pause menu. MENU_SCALE for the interface
## scale. Pictures: /tmp/look/menu_N.jpg. Run with its own XDG_DATA_HOME: it writes save slots.
var n := 1

func _shot() -> void:
	await frames(12)
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/menu_%d.jpg" % n, 0.92)
	n += 1

func _save(slot: String, at: int, line: String) -> void:
	var s := CogitoPlayerState.new()
	s.player_state_slot_name = slot
	s.player_state_savetime = at
	s.extension_data["eft_save"] = {"version": 2, "slot": "B", "line": line}
	s.write_state(slot)

func run() -> void:
	var now := int(Time.get_unix_time_from_system())
	_save("A", now - 90000, "Day 2, Taipei")
	_save("B", now - 4000, "Day 6, New Taipei")
	_save("autosave", now - 600, "Day 7, Keelung")
	get_tree().root.content_scale_factor = float(OS.get_environment("MENU_SCALE")) if OS.get_environment("MENU_SCALE") != "" else 1.0
	get_tree().change_scene_to_file("res://game/menus/eft_main_menu.tscn")
	await frames(30)
	get_tree().root.content_scale_factor = float(OS.get_environment("MENU_SCALE")) if OS.get_environment("MENU_SCALE") != "" else 1.0
	await _shot()
	var menu := get_tree().current_scene
	(menu.find_child("SaveSlot_A", true, false) as CogitoSaveSlotButton).ask_start_over()
	await _shot()
	AskPanel.current(get_tree())._answer(2)
	var mm := menu.get_node("MainMenu")
	mm.open_options_menu()
	for t in mm.options_tab_menu.get_tab_count():
		mm.options_tab_menu.current_tab = t
		await _shot()
	for s in ["A", "B", "autosave"]:
		CogitoSceneManager.delete_save_slot(s)
	await open_scene("res://demo/demo_world.tscn")
	await frames(10)
	tap("menu")
	await _shot()
	get_tree().current_scene.get_node("PauseMenu").open_options_menu()
	await _shot()
	check(true, "%d pictures" % (n - 1))
