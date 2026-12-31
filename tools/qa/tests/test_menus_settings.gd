extends "res://tools/qa/test_case.gd"
## Pause menu (open/close, pauses the tree, save/load buttons), options (mouse sensitivity and invert-Y
## written to options.cfg and picked up by the player on resume), back to main menu, new game from
## the main menu's save slot.

func run() -> void:
	var cfg_path := OptionsConstants.config_file_name
	var backup := FileAccess.get_file_as_string(cfg_path) if FileAccess.file_exists(cfg_path) else ""
	CogitoSceneManager.delete_save_slot("qa_menu")

	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	var pause := world.get_node("PauseMenu")
	await frames(5)
	check(!pause.visible and !get_tree().paused, "pause menu hidden at start")
	tap("menu")
	await frames(3)
	check(pause.visible and get_tree().paused, "menu action opens the pause menu and pauses the game")
	check(p.is_movement_paused, "player input paused")

	# Options: change mouse sensitivity + invert Y, apply.
	pause.open_options_menu()
	await frames(2)
	var options = pause.options_tab_menu
	check(options.visible, "options menu opens")
	check(options.mouse_sensitivity_slider != null, "mouse sensitivity slider present")
	options.mouse_sensitivity_slider.hslider.value = 0.6
	options.invert_y_check_button.button_pressed = false
	options._on_apply_changes_pressed()
	await frames(2)
	var cfg := ConfigFile.new()
	check(cfg.load(cfg_path) == OK, "options.cfg written")
	check(is_equal_approx(cfg.get_value(OptionsConstants.section_name, OptionsConstants.mouse_sensitivity_key, 0.0), 0.6), "mouse sensitivity saved")
	check(cfg.get_value(OptionsConstants.section_name, OptionsConstants.invert_vertical_axis_key, true) == false, "invert Y saved")

	# Resume: player reloads options.
	pause.close_pause_menu()
	await frames(3)
	check(!get_tree().paused and !pause.visible, "resume unpauses and hides the menu")
	check(is_equal_approx(p.MOUSE_SENS, 0.6) and p.INVERT_Y_AXIS == false, "player picked up new settings on resume")

	# Save via the pause menu button into a named slot.
	CogitoSceneManager.switch_active_slot_to("qa_menu")
	tap("menu")
	await frames(3)
	pause._on_save_button_pressed()
	await frames(3)
	check(CogitoSceneManager.slot_exists("qa_menu"), "pause menu Save writes the active slot")
	check(!get_tree().paused, "save closes the pause menu")
	if DisplayServer.get_name() != "headless":
		check(FileAccess.file_exists(CogitoPlayerState.get_file_path("qa_menu").replace(".res", ".png")), "save screenshot written")
	else:
		print("  skip save screenshot (no renderer in headless mode)")

	# Back to main menu (defaults to the project's main scene when not set).
	tap("menu")
	await frames(3)
	pause._on_back_to_menu_button_pressed()
	var menu := await wait_for_scene("DemoMainMenu", 15.0)
	check(menu != null, "Back to main menu loads the main menu scene")
	check(!get_tree().paused, "game unpaused in the main menu")

	# New game from an empty save slot.
	CogitoSceneManager.delete_save_slot("qa_menu")
	var slot_manager = menu.get_node("MainMenu/MainMenu_SaveSlotManager")
	check(slot_manager.start_game_scene == "res://demo/demo_world.tscn", "main menu start scene configured from the root override")
	slot_manager.start_new_game()
	var w := await wait_for_scene("DemoWorld", 15.0)
	check(w != null and find_player() != null, "new game starts in the demo world")

	# Restore the developer's options file.
	if backup != "":
		var f := FileAccess.open(cfg_path, FileAccess.WRITE)
		f.store_string(backup)
	else:
		DirAccess.remove_absolute(cfg_path)
