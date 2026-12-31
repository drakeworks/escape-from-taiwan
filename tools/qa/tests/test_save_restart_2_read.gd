extends "res://tools/qa/test_case.gd"
## Part 2 of 2: a new process (no state in memory) loads "qa_restart" from the menu scene.
## COGITO skipped the scene state in this situation (CogitoSceneManager._scene_state was null).

func run() -> void:
	check(CogitoSceneManager.slot_exists("qa_restart"), "slot from previous process exists")
	check(CogitoSceneManager._scene_state == null, "fresh session: no scene state in memory")
	await open_scene("res://demo/demo_main_menu.tscn")
	CogitoSceneManager.switch_active_slot_to("qa_restart")
	CogitoSceneManager.load_game("qa_restart")
	var world := await wait_for_scene("DemoWorld", 15.0)
	check(world != null, "save loads from the main menu")
	await frames(10)
	check(world.get_node("Objects/Lamp").is_on, "scene state (lamp on) restored after a restart")
	check(find_player().global_position.distance_to(Vector3(21, 0.85, 3)) < 0.5, "player position restored after a restart")
	CogitoSceneManager.delete_save_slot("qa_restart")
