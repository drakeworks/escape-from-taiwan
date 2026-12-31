extends "res://tools/qa/test_case.gd"
## The world's edge (WP-196, D-268), in play, through the player's own keys: over New Taipei's railing into the river
## and back on the bank; a fall off the world; a car driven into the river, back on its wheels ashore with its driver;
## Taipei's west side walled, a cordon to be seen there and none across the exit road.

var edge : WorldEdge
var p : PlayerController


func _load(id: StringName) -> void:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 200.0)
	await seconds(2.0)
	p = find_player()
	edge = WorldEdge.find(get_tree())


func press_jump() -> void:
	await get_tree().process_frame   # pressed between ticks, as a real key is (pressed late in a tick, the next misses it)
	press(&"jump")
	await frames(4)
	release(&"jump")
	await seconds(0.8)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.switch_active_slot_to("qa_edge_%d" % OS.get_process_id())
	CogitoSceneManager.saving_enabled = false
	await _load(&"new_taipei")
	check(edge != null, "New Taipei has its edge")
	place_player(p, Vector3(59.0, 0.95, 20.0), Vector3(80.0, 0.95, 20.0))
	await seconds(1.5)
	var st = p.stamina_attribute
	press(&"forward")
	for i in 6:
		await press_jump()
		if p.global_position.x > 62.0:
			break
	var in_river := p.global_position.x > 62.0
	release(&"forward")
	await wait_until(func(): return edge.rescues > 0, 6.0)
	await seconds(1.2)
	check(in_river and edge.rescues == 1 and p.global_position.x < 62.0 and p.global_position.y > 0.6 and p.is_on_floor(),
		"over the railing into the river (%s), and back on the bank (%s)" % [in_river, p.global_position])
	check(st == null or st.value_current < st.value_max * 0.6, "out of breath")
	var h0 : float = p.get_attribute("health").value_current
	var here := p.global_position
	await seconds(1.5)
	p.set_physics_process(true)
	p.global_position = Vector3(-480.0 - 30.0, -6.0, 0.0)   # outside, below: nothing there
	p.velocity = Vector3.ZERO
	await wait_until(func(): return edge.rescues > 1, 8.0)
	await seconds(1.2)
	check(edge.rescues == 2 and p.global_position.distance_to(here) < 3.0 and is_equal_approx(p.get_attribute("health").value_current, h0), "a fall off the world ends where one last stood, unhurt")
	# The car: flat out at the river.
	var car : DrivableCar = null
	for c in get_tree().get_nodes_in_group(&"drivable_cars"):
		car = c
	if car == null:
		car = DrivableCar.new()
		get_tree().current_scene.add_child(car)
	car.locked_text = ""
	car.freeze = false
	car.global_transform = Transform3D(Basis.IDENTITY, Vector3(30.0, 0.9, 40.0))
	PhysicsServer3D.body_set_state(car.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, car.global_transform)
	await seconds(3.0)
	place_player(p, car.global_position + Vector3(0, 0.2, 2.5), car.global_position)
	await seconds(0.6)
	car.enter(p)
	await seconds(0.5)
	check(car.is_driving(), "in the car")
	# (the furthest a drive goes is the railing: put over it, as a crash through or a shove would)
	var n := edge.rescues
	car.global_transform = Transform3D(car.global_basis, Vector3(80.0, 0.0, 40.0))
	PhysicsServer3D.body_set_state(car.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, car.global_transform)
	await wait_until(func(): return edge.rescues > n, 6.0)
	await seconds(2.0)
	check(edge.rescues == n + 1 and car.global_position.x < 62.0 and car.global_basis.y.y > 0.9 and car.is_driving(), "a car in the river is back ashore on its wheels, its driver in it (%s)" % car.global_position)
	car.exit()
	await seconds(0.5)
	check(!car.is_driving() and p.global_position.distance_to(car.global_position) < 5.0, "and one can get out")
	await _load(&"taipei")
	check(edge != null and edge.walls != null, "Taipei has its walls")
	await place_player(p, Vector3(-692.0, 0.95, 150.0), Vector3(-720.0, 0.95, 150.0))
	await seconds(0.5)
	press(&"forward")
	press(&"sprint")
	for i in 5:
		await tap(&"jump")
		await seconds(0.6)
	release(&"forward")
	release(&"sprint")
	check(p.global_position.x > -701.0 and p.global_position.y > 0.5, "running and jumping at Taipei's west side stays in the city (%s)" % p.global_position)
	var cordon := edge.get_node_or_null(^"Cordon")
	var n_seen := 0
	var in_gap := 0
	if cordon:
		for mi in cordon.get_children():
			for i in (mi as MultiMeshInstance3D).multimesh.instance_count:
				var at : Vector3 = mi.position + mi.multimesh.get_instance_transform(i).origin
				n_seen += 1
				if at.x < -690.0 and absf(at.z - 75.0) < 18.0:
					in_gap += 1
	check(n_seen > 3000 and in_gap == 0, "a cordon round the city (%d pieces), none across Xinyi Road's exit (%d)" % [n_seen, in_gap])
	CogitoSceneManager.saving_enabled = true
