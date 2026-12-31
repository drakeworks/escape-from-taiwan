extends "res://tools/qa/test_case.gd"
## Player controller: gravity, walking, sprinting, jumping/landing, crouching, stairs, mouse look,
## movement settings resource and feature toggles.

func run() -> void:
	await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	check(p != null, "player exists in demo world")
	check(p.movement_settings != null and p.fall_damage == p.movement_settings.fall_damage, "movement settings resource applied on ready")
	check(EntityRegistry.is_registered(p, &"player"), "player registered in EntityRegistry")

	# Gravity + collision: drop from 4 m onto flat ground.
	p.global_position = Vector3(20, 4, 8)
	p.velocity = Vector3.ZERO
	var landed_speed := [0.0]
	p.landed.connect(func(s): landed_speed[0] = s)
	await frames(3)
	check(!p.is_on_floor(), "airborne after being lifted")
	await wait_until(func(): return p.is_on_floor(), 4.0)
	await frames(2)
	check(p.is_on_floor(), "falls and lands on the ground")
	check(absf(p.global_position.y - 0.8) < 0.15, "rests on ground at collider height (y=%.2f)" % p.global_position.y)
	check(landed_speed[0] > 3.0, "landed signal reports fall speed (%.1f)" % landed_speed[0])
	await frames(10)

	# Walking forward (-Z, player faces -Z).
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -10))
	await frames(5)
	var start := p.global_position
	Input.action_press("forward")
	await frames(60)
	var walk_speed := Vector2(p.velocity.x, p.velocity.z).length()
	Input.action_release("forward")
	var moved := start.distance_to(p.global_position)
	check(moved > 3.0, "walks forward (%.2f m in 1 s)" % moved)
	check(p.global_position.z < start.z - 3.0, "moves in facing direction")
	check(absf(walk_speed - p.WALKING_SPEED) < 0.6, "walking speed ~%.1f (got %.2f)" % [p.WALKING_SPEED, walk_speed])
	check(p.get_movement_state() == &"walk", "movement state reports walk")
	await frames(30)
	check(Vector2(p.velocity.x, p.velocity.z).length() < 0.5, "stops when input released")

	# Sprinting (uses stamina attribute).
	var stamina := p.get_attribute("stamina")
	check(stamina != null, "stamina attribute added from the level is found (owned=false)")
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -10))
	var stamina_before : float = stamina.value_current
	Input.action_press("forward")
	Input.action_press("sprint")
	await frames(50)
	var sprint_speed := Vector2(p.velocity.x, p.velocity.z).length()
	check(p.is_sprinting and sprint_speed > p.WALKING_SPEED + 1.5, "sprints faster than walking (%.2f)" % sprint_speed)
	check(p.get_movement_state() == &"sprint", "movement state reports sprint")
	check(stamina.value_current < stamina_before, "sprinting drains stamina")
	Input.action_release("sprint")
	Input.action_release("forward")
	await frames(30)

	# Jump.
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -10))
	await frames(10)
	var jumped := [false]
	p.jumped.connect(func(): jumped[0] = true)
	var y0 := p.global_position.y
	Input.action_press("jump")
	await frames(3)
	Input.action_release("jump")
	var peak := y0
	for i in 40:
		await get_tree().physics_frame
		peak = maxf(peak, p.global_position.y)
	check(jumped[0], "jumped signal emitted")
	check(peak > y0 + 0.6, "jump rises (%.2f m)" % (peak - y0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	check(p.is_on_floor(), "lands after jump")

	# Feature toggle: CAN_JUMP=false.
	p.CAN_JUMP = false
	await frames(40)
	y0 = p.global_position.y
	Input.action_press("jump")
	await frames(15)
	Input.action_release("jump")
	check(p.global_position.y < y0 + 0.1, "CAN_JUMP=false prevents jumping")
	p.CAN_JUMP = true

	# Crouch.
	Input.action_press("crouch")
	await frames(30)
	check(p.is_crouching, "crouches while crouch held")
	check(p.crouching_collision_shape.disabled == false and p.standing_collision_shape.disabled, "switches to crouch collider")
	check(p.head.position.y < -0.5, "camera lowers when crouching")
	Input.action_release("crouch")
	await frames(40)
	check(!p.is_crouching and p.standing_collision_shape.disabled == false, "stands up again")

	# Stairs: 0.25 m steps at x=-10, rising toward -Z from z=-6.
	place_player(p, Vector3(-10, 0.85, -4), Vector3(-10, 0.85, -14))
	await frames(10)
	Input.action_press("forward")
	await wait_until(func(): return p.global_position.z < -10.5, 6.0)
	Input.action_release("forward")
	await frames(20)
	check(p.global_position.y > 2.0, "climbs stairs to the 1.5 m platform (y=%.2f)" % p.global_position.y)

	# Mouse look.
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -10))
	await frames(2)
	var yaw0 := p.rotation.y
	var pitch0 : float = p.head.rotation.x
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(100, 40)
	send(motion)
	await frames(2)
	check(absf(p.rotation.y - yaw0) > 0.2, "mouse X rotates the body")
	check(absf(p.head.rotation.x - pitch0) > 0.05, "mouse Y pitches the head")
	for i in 20:
		var m := InputEventMouseMotion.new()
		m.relative = Vector2(0, 400)
		send(m)
	await frames(2)
	check(absf(p.head.rotation.x) <= deg_to_rad(p.PITCH_LIMIT_DEG) + 0.001, "pitch is clamped")

	# Runtime preset swap.
	var fast := PlayerMovementSettings.new()
	fast.walking_speed = 9.0
	fast.apply_to(p)
	check(p.WALKING_SPEED == 9.0, "PlayerMovementSettings.apply_to changes the controller at runtime")
