extends "res://tools/qa/test_case.gd"
## Save/load: player transform + head pitch, attributes by name, object state (switch), persistent
## objects (boxes), global state, environment provider, multiple slots, listing/deleting, versioning,
## v1-format fallback, and loading a slot saved in another scene.

const CSM_SLOTS := ["qa_a", "qa_b", "qa_v1"]


func _boxes(world: Node) -> Array:
	var result := []
	for n in get_tree().get_nodes_in_group("Persist"):
		if n is RigidBody3D and world.is_ancestor_of(n) and !CogitoSceneState.is_section_owned(n):
			result.append(n)
	return result


func _nearest_box(world: Node, pos: Vector3) -> RigidBody3D:
	var best : RigidBody3D = null
	for b in _boxes(world):
		if best == null or b.global_position.distance_to(pos) < best.global_position.distance_to(pos):
			best = b
	return best


func run() -> void:
	for s in CSM_SLOTS:
		CogitoSceneManager.delete_save_slot(s)
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	await frames(10)
	var health := p.get_attribute("health")
	var lamp := world.get_node("Objects/Lamp")
	var env : EnvironmentController = world.get_node("Environment")
	var box_count := _boxes(world).size()
	check(box_count == 3, "3 persistent boxes in the world")

	# ---- state A
	place_player(p, Vector3(20, 0.85, 8), Vector3(25, 2.0, 0))
	var pos_a := p.global_position
	var yaw_a := p.rotation.y
	var pitch_a : float = p.head.rotation.x
	health.subtract(30)
	var health_a : float = health.value_current
	lamp.interact(p.player_interaction_component)
	var lamp_a : bool = lamp.is_on
	var box := world.get_node("Objects/Box2") as RigidBody3D
	box.global_position = Vector3(15, 0.5, 0)
	await wait_until(func(): return box.linear_velocity.length() < 0.02, 4.0)
	await frames(5)
	var box_a := box.global_position
	CogitoSceneManager.set_global("qa_flag", 42)
	env.set_time_of_day(15.0)
	await frames(2)
	p.global_position = pos_a # settle drift
	p.velocity = Vector3.ZERO
	CogitoSceneManager.save_game("qa_a")

	check(FileAccess.file_exists(CogitoPlayerState.get_file_path("qa_a")), "player state file written")
	check(FileAccess.file_exists(CogitoSceneState.get_file_path("qa_a", world.name)), "scene state file written")
	check("qa_a" in CogitoSceneManager.list_save_slots(), "list_save_slots() lists the slot")
	var st := CogitoPlayerState.load_from_slot("qa_a")
	check(st.version == CogitoPlayerState.CURRENT_VERSION, "saved with format version %d" % CogitoPlayerState.CURRENT_VERSION)
	check(st.player_attribute_values.has("health") and st.player_attribute_values.has("stamina"), "attributes saved by name")
	check(st.extension_data.has("environment:" + world.name), "environment provider saved its data")
	check(st.extension_data.has("world_sections:" + world.name), "world streamer provider saved its data")

	# ---- mess everything up
	place_player(p, Vector3(-20, 0.85, 10), Vector3(0, 0.85, 0))
	health.set_attribute(health.value_max, health.value_max)
	lamp.interact(p.player_interaction_component)
	box.global_position = Vector3(16, 0.5, -3)
	CogitoSceneManager.set_global("qa_flag", 0)
	env.set_time_of_day(8.0)
	await frames(30)

	# ---- load A (same scene: applied in place)
	CogitoSceneManager.load_game("qa_a")
	await frames(20)
	p = find_player()
	check(p.global_position.distance_to(pos_a) < 0.3, "player position restored (%.2f m off)" % p.global_position.distance_to(pos_a))
	check(absf(angle_difference(p.rotation.y, yaw_a)) < 0.05, "player yaw restored")
	check(absf(p.head.rotation.x - pitch_a) < 0.05, "head pitch restored")
	check(absf(p.get_attribute("health").value_current - health_a) < 0.01, "health attribute restored (%.1f)" % p.get_attribute("health").value_current)
	check(world.get_node("Objects/Lamp").is_on == lamp_a, "switch state restored (save_object_state)")
	check(_boxes(world).size() == box_count, "persistent objects re-created without duplicates (%d)" % _boxes(world).size())
	var restored := _nearest_box(world, box_a)
	check(restored and restored.global_position.distance_to(box_a) < 0.3, "moved box restored to its saved position")
	check(CogitoSceneManager.get_global("qa_flag") == 42, "global state restored")
	check(absf(env.time_of_day - 15.0) < 0.01, "time of day restored via save provider")
	# Persisted objects stay interactable after load (no serialised node references).
	if restored:
		check(!restored.interaction_nodes.is_empty() and is_instance_valid(restored.interaction_nodes[0]), "re-created objects keep working interaction components")

	# ---- second slot
	place_player(p, Vector3(18, 0.85, -12), Vector3(18, 0.85, -20))
	var pos_b := p.global_position
	CogitoSceneManager.save_game("qa_b")
	CogitoSceneManager.load_game("qa_a")
	await frames(10)
	check(find_player().global_position.distance_to(pos_a) < 0.3, "slot A loads its own position")
	CogitoSceneManager.load_game("qa_b")
	await frames(10)
	check(find_player().global_position.distance_to(pos_b) < 0.3, "slot B loads its own position")

	# ---- load from a different scene (LOAD_SAVE path through the loading screen)
	await open_scene("res://demo/demo_interior.tscn")
	check(get_tree().current_scene.name == "DemoInterior", "switched to interior scene")
	CogitoSceneManager.load_game("qa_a")
	var loaded := await wait_for_scene("DemoWorld", 15.0)
	check(loaded != null and loaded.name == "DemoWorld", "loading a slot from another scene changes scene")
	await frames(10)
	p = find_player()
	check(p and p.global_position.distance_to(pos_a) < 0.5, "player placed at saved position after scene change")
	check(loaded.get_node("Objects/Lamp").is_on == lamp_a, "scene state applied after scene change (fresh session path)")
	check(absf(p.get_attribute("health").value_current - health_a) < 0.01, "attributes applied after scene change")

	# ---- v1 format fallback (COGITO files: attributes by order, no extension data)
	var v1 := CogitoPlayerState.new()
	v1.player_current_scene = loaded.name
	v1.player_current_scene_path = loaded.scene_file_path
	v1.player_position = Vector3(22, 0.85, 4)
	v1.player_attributes = [Vector2(12, 100), Vector2(3, 10)] as Array[Vector2]
	ResourceSaver.save(v1, CogitoPlayerState.get_file_path("qa_v1"))
	var v1_loaded := CogitoPlayerState.load_from_slot("qa_v1")
	check(v1_loaded != null and v1_loaded.version == CogitoPlayerState.CURRENT_VERSION, "v1 file loads and is migrated in memory")
	CogitoSceneManager.load_player_state(p, "qa_v1")
	await frames(2)
	check(p.global_position.distance_to(Vector3(22, 0.85, 4)) < 0.3, "v1 position applied")
	check(p.player_attributes[0].value_current == 12.0, "v1 attributes applied by order")

	# ---- delete
	for s in CSM_SLOTS:
		CogitoSceneManager.delete_save_slot(s)
	check(!("qa_a" in CogitoSceneManager.list_save_slots()), "delete_save_slot removes the slot")
	check(!FileAccess.file_exists(CogitoSceneState.get_file_path("qa_a", "DemoWorld")), "slot scene states deleted")
