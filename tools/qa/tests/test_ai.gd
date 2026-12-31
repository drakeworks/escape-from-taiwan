extends "res://tools/qa/test_case.gd"
## AI: runtime navmesh bake, entity registration, path-finding around obstacles, state machine
## (Idle -> Wander), follow state via EntityRegistry, locomotion animator, distance activator.

func run() -> void:
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	var nav : NavigationAutoBaker = world.get_node("Navigation")
	check(await wait_until(func(): return nav.is_baked, 20.0), "navigation mesh baked at runtime")
	check(nav.navigation_mesh.get_polygon_count() > 10, "navmesh has polygons (%d)" % nav.navigation_mesh.get_polygon_count())
	var a1 : AIAgent = world.get_node("AI/Agent1")
	var a2 : AIAgent = world.get_node("AI/Agent2")
	check(EntityRegistry.count(&"ai") == 2, "both agents registered under &\"ai\"")
	await wait_until(func(): return a2.is_navigation_ready(), 5.0)
	check(a2.is_navigation_ready(), "navigation map ready for agents")

	# State machine: Idle -> Wander happens on its own.
	var sm : StateMachine = a2.get_node("StateMachine")
	var transitions := []
	sm.state_changed.connect(func(from, to): transitions.append(to))
	var start := a2.global_position
	await wait_until(func(): return transitions.has(&"Wander"), 6.0)
	check(transitions.has(&"Wander"), "state machine goes Idle -> Wander")
	# A random wander point can be very close; allow several wander cycles to move the agent.
	await wait_until(func(): return a2.global_position.distance_to(start) > 0.5, 10.0)
	check(a2.global_position.distance_to(start) > 0.5, "wandering agent moves (%.2f m)" % a2.global_position.distance_to(start))

	# Direct navigation around the low wall (z=2, x -4..4): from north side to south side.
	sm.set_physics_process(false) # take manual control
	sm.set_process(false)
	# Agents don't avoid each other (KI-022): park Agent1 (wandering near the ramp) while Agent2 is tested.
	var sm1 : StateMachine = a1.get_node("StateMachine")
	var a1_pos := a1.global_position
	sm1.set_physics_process(false)
	sm1.set_process(false)
	a1.stop()
	a1.global_position = Vector3(14, 0.1, -20)
	a1.velocity = Vector3.ZERO
	a2.global_position = Vector3(0, 0.3, -0.5)
	a2.velocity = Vector3.ZERO
	await frames(5)
	var target := Vector3(0, 0, 5)
	var reached := [false]
	a2.destination_reached.connect(func(): reached[0] = true)
	a2.move_to(target)
	await frames(5)
	var path : PackedVector3Array = a2.nav_agent.get_current_navigation_path()
	var path_len := 0.0
	for i in range(1, path.size()):
		path_len += path[i - 1].distance_to(path[i])
	check(path.size() >= 3 and path_len > 7.0, "path goes around the wall (%d points, %.1f m vs 5.5 m straight)" % [path.size(), path_len])
	await wait_until(func(): return reached[0], 30.0)   # generous: other jobs may share the CPU
	check(reached[0], "destination_reached emitted")
	check(Vector2(a2.global_position.x - target.x, a2.global_position.z - target.z).length() < 1.2, "agent arrived near the target")
	# Step-up: the ramp's side edge (0.26 m at z -12.75) is on the navmesh, so the body must climb it.
	a2.global_position = Vector3(-8.5, 0.1, -12.75)
	a2.velocity = Vector3.ZERO
	await frames(5)
	var step_target := Vector3(-1.0, 0, -12.75)
	reached[0] = false
	a2.move_to(step_target)
	await wait_until(func(): return reached[0], 20.0)
	check(reached[0] and Vector2(a2.global_position.x - step_target.x, a2.global_position.z - step_target.z).length() < 1.2,
		"agent climbs a 0.26 m ledge on its path (at %s)" % a2.global_position)
	var anim : LocomotionAnimator = a2.get_node("LocomotionAnimator")
	a2.move_to(Vector3(8, 0, 8))
	await frames(30)
	check(anim.locomotion_blend > 0.3, "locomotion animator reacts to movement (blend %.2f)" % anim.locomotion_blend)
	a2.stop()
	# Park Agent2 out of the way: agents don't avoid each other (avoidance is off in the demo, KI-022),
	# and a stopped Agent2 on Agent1's follow path would block it.
	a2.global_position = Vector3(12, 0.1, 12)
	a2.velocity = Vector3.ZERO

	# Follow: Agent1 auto-follows the player within 4 m.
	a1.global_position = a1_pos
	a1.velocity = Vector3.ZERO
	sm1.set_physics_process(true)
	sm1.set_process(true)
	await frames(2)
	place_player(p, a1.global_position + Vector3(2.5, 0.6, 0), a1.global_position)
	await wait_until(func(): return sm1.get_current_state_name() == &"Follow", 3.0)
	check(sm1.get_current_state_name() == &"Follow", "agent switches to Follow when the player is near")
	place_player(p, a1.global_position + Vector3(8, 0.6, 0), a1.global_position)
	var d0 := a1.global_position.distance_to(p.global_position)
	await seconds(2.5)
	var d1 := a1.global_position.distance_to(p.global_position)
	check(d1 < d0 - 2.0, "agent follows the player (%.2f -> %.2f m, state %s, active %s, moving %s, speed %.2f)" % [d0, d1, sm1.get_current_state_name(), a1.get_node("DistanceActivator").is_active, a1.is_moving, a1.current_speed])
	place_player(p, Vector3(25, 0.85, 20), Vector3(25, 0.85, 0))
	await wait_until(func(): return sm1.get_current_state_name() != &"Follow", 4.0)
	check(sm1.get_current_state_name() != &"Follow", "agent stops following beyond follow_stop_distance")

	# Distance activator: sleeps far from the player.
	var act : DistanceActivator = a1.get_node("DistanceActivator")
	place_player(p, Vector3(0, 0.85, 110), Vector3(0, 0.85, 0))
	await wait_until(func(): return !act.is_active, 3.0)
	check(!act.is_active and a1.process_mode == Node.PROCESS_MODE_DISABLED, "far agent is put to sleep")
	place_player(p, Vector3(0, 0.85, 8), Vector3(0, 0.85, 0))
	await wait_until(func(): return act.is_active, 3.0)
	check(act.is_active and a1.process_mode != Node.PROCESS_MODE_DISABLED, "agent wakes when the player returns")
