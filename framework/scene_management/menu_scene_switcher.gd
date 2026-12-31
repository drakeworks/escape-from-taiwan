extends Node

## Filepath to the main menu scene.
@export_file("*.tscn") var main_menu_scene
## Filepath to the scene the player should start in, when pressing "Start game" button.
@export_file("*.tscn") var start_game_scene

func _on_main_menu_start_game_pressed():
	if start_game_scene: 
		CogitoSceneManager.start_new_game(start_game_scene)
	else:
		print("No start game scene set in the Scene switcher.")

func _on_pause_menu_back_to_main_pressed():
	if !main_menu_scene:
		main_menu_scene = ProjectSettings.get_setting("application/run/main_scene", "")
	if main_menu_scene:
		CogitoSceneManager.load_next_scene(main_menu_scene, "", CogitoSceneManager.TEMP_SLOT, CogitoSceneManager.CogitoSceneLoadMode.RESET)
	else:
		print("No main menu scene set in the Scene switcher.")
