extends "res://tools/qa/test_case.gd"
## Scene transitions: transition zone -> loading screen -> connector placement; temp state carries
## player attributes and object changes across scenes and back; temp slot is session-only.

func run() -> void:
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	await frames(10)
	var changed := []
	CogitoSceneManager.scene_changed.connect(func(s): changed.append(s.name))
	p.get_attribute("health").subtract(25)
	var health_before : float = p.get_attribute("health").value_current
	var box := world.get_node("Objects/Box3") as RigidBody3D
	box.global_position = Vector3(12, 0.5, 6)
	await wait_until(func(): return box.linear_velocity.length() < 0.02, 4.0)
	await frames(5)
	var box_pos := box.global_position

	# Walk into the gate's transition zone (z=-22.8).
	place_player(p, Vector3(0, 0.85, -20.5), Vector3(0, 0.85, -30))
	Input.action_press("forward")
	var interior := await wait_for_scene("DemoInterior", 15.0)
	Input.action_release("forward")
	check(interior != null, "transition zone loads the interior scene")
	check(changed.has("DemoInterior"), "scene_changed signal emitted")
	await frames(10)
	p = find_player()
	var connector : Node3D = interior.get_node("FromWorld")
	check(p.global_position.distance_to(connector.global_position) < 1.0, "player placed at the FromWorld connector")
	check(absf(p.get_attribute("health").value_current - health_before) < 0.01, "attributes carried over (temp player state)")
	check(get_tree().get_nodes_in_group("Player").size() == 1, "exactly one player after transition")
	check(!is_instance_valid(world), "previous scene freed")

	# Change something in the interior, go back out.
	var ibox := interior.get_node("Objects/Box1") as RigidBody3D
	ibox.global_position = Vector3(3, 0.5, 4)
	await wait_until(func(): return ibox.linear_velocity.length() < 0.02, 4.0)
	await frames(5)
	var ibox_pos := ibox.global_position
	place_player(p, Vector3(0, 0.85, 6.0), Vector3(0, 0.85, 12))
	Input.action_press("forward")
	world = await wait_for_scene("DemoWorld", 15.0)
	Input.action_release("forward")
	check(world != null, "transition back to the world")
	await frames(10)
	p = find_player()
	check(p.global_position.distance_to(world.get_node("FromInterior").global_position) < 1.5, "player placed at the FromInterior connector")
	var restored := false
	for n in get_tree().get_nodes_in_group("Persist"):
		if n is RigidBody3D and n.global_position.distance_to(box_pos) < 0.3:
			restored = true
	check(restored, "world box position kept across the round trip (temp scene state)")

	# And the interior remembers its box too.
	place_player(p, Vector3(0, 0.85, -20.5), Vector3(0, 0.85, -30))
	Input.action_press("forward")
	interior = await wait_for_scene("DemoInterior", 15.0)
	Input.action_release("forward")
	await frames(10)
	var found := false
	for n in get_tree().get_nodes_in_group("Persist"):
		if n is RigidBody3D and n.global_position.distance_to(ibox_pos) < 0.3:
			found = true
	check(found, "interior box position kept across scenes")

	# Temp slot is session-only.
	CogitoSceneManager.reset_scene_states()
	check(!CogitoSceneManager.slot_exists(CogitoSceneManager.TEMP_SLOT), "reset_scene_states() clears the temp slot")
