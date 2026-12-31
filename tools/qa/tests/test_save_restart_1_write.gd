extends "res://tools/qa/test_case.gd"
## Part 1 of 2 (separate processes): writes slot "qa_restart". Part 2 loads it in a fresh session.

func run() -> void:
	CogitoSceneManager.delete_save_slot("qa_restart")
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	await frames(10)
	var lamp := world.get_node("Objects/Lamp")
	lamp.interact(p.player_interaction_component)
	place_player(p, Vector3(21, 0.85, 3), Vector3(21, 0.85, -10))
	await frames(2)
	p.global_position = Vector3(21, 0.85, 3)
	CogitoSceneManager.save_game("qa_restart")
	check(CogitoSceneManager.slot_exists("qa_restart"), "slot written for the restart test (lamp on=%s)" % lamp.is_on)
