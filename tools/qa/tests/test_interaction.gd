extends "res://tools/qa/test_case.gd"
## Interaction framework: detection, prompts, distance, switch, carrying, readable UI + menu close,
## button -> object pool, feedback signal, locked door without an item module.

func run() -> void:
	var world := await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	var pic := p.player_interaction_component
	var hud := world.get_node("Player_HUD") as PlayerHudManager
	await frames(5)

	var performed := []
	pic.interaction_performed.connect(func(node, action): performed.append([node, action]))

	# --- Switch (lamp)
	var lamp := world.get_node("Objects/Lamp")
	place_player(p, Vector3(10, 0.85, -6.2), Vector3(10, 1.2, -8))
	await frames(5)
	check(pic.object_detected, "lamp detected by interaction ray")
	check(hud.prompt_area.get_child_count() > 0, "HUD shows an interaction prompt")
	var was_on : bool = lamp.is_on
	tap("interact")
	await frames(3)
	check(lamp.is_on != was_on, "interact toggles the lamp switch")
	check(!performed.is_empty() and performed.back()[1] == "interact", "interaction_performed signal emitted")
	tap("interact")
	await frames(3)
	check(lamp.is_on == was_on, "interact toggles it back")

	# --- Interaction distance
	pic.set_interaction_distance(1.0)
	await frames(5)
	check(!pic.object_detected, "object 1.8 m away not detected with 1 m interaction distance")
	tap("interact")
	await frames(3)
	check(lamp.is_on == was_on, "no interaction beyond interaction distance")
	pic.set_interaction_distance(2.5)
	await frames(5)
	check(pic.object_detected, "detected again with 2.5 m distance")

	# --- Carrying a physics box
	var box := world.get_node("Objects/Box1") as RigidBody3D
	await wait_until(func(): return box.sleeping or box.linear_velocity.length() < 0.05, 3.0)
	var bpos := box.global_position
	place_player(p, bpos + Vector3(0, 0.6, 1.6), bpos)
	await frames(5)
	check(pic.object_detected, "box detected")
	tap("interact2")
	await frames(5)
	check(pic.is_carrying, "interact2 (carry) picks up the carryable box")
	# Walk backwards while carrying: the box follows.
	Input.action_press("back")
	await frames(40)
	Input.action_release("back")
	await frames(10)
	check(box.global_position.distance_to(bpos) > 1.0, "carried box follows the player (%.2f m)" % box.global_position.distance_to(bpos))
	tap("interact2")
	await frames(5)
	check(!pic.is_carrying, "interact2 again drops/throws it")

	# --- Readable notice (UI interaction + menu closes it)
	var notice := world.get_node("Objects/Notice")
	var readable : ReadableComponent = notice.get_node("ReadableComponent")
	place_player(p, notice.global_position + Vector3(0, -0.5, 1.5), notice.global_position)
	await frames(5)
	check(pic.object_detected, "notice detected")
	tap("interact")
	await frames(3)
	check(readable.is_open and readable.readable_ui.visible, "readable UI opens")
	check(p.is_showing_ui and p.is_movement_paused, "player input paused while UI open")
	check(!hud.crosshair.visible, "crosshair hidden while UI open")
	tap("menu")
	await frames(3)
	check(!readable.is_open, "menu action closes the readable")
	check(!p.is_showing_ui and !p.is_movement_paused, "player input resumed")
	check(!get_tree().paused, "menu while a UI is open does not open the pause menu")

	# --- Button -> ObjectPool spawner
	var pool := world.get_node("Objects/PoolSpawner/BallPool") as ObjectPool
	var button := world.get_node("Objects/PoolButton")
	check(pool.free_count() == 10 and pool.active_count() == 0, "pool prewarmed with 10 instances")
	place_player(p, button.global_position + Vector3(0, 0.3, 1.4), button.global_position)
	await frames(5)
	check(pic.object_detected, "button detected")
	tap("interact")
	await frames(10)
	check(pool.active_count() == 5, "button spawns 5 pooled objects (%d active)" % pool.active_count())
	check(pool.total_count() == 10, "no new instances created while free ones exist")
	await seconds(7.0)
	check(pool.active_count() == 0 and pool.free_count() == 10, "pooled objects return to the pool after their lifetime")

	# --- Locked door without an item module: stays locked, shows the hint.
	var interior := await open_scene("res://demo/demo_interior.tscn")
	p = find_player()
	pic = p.player_interaction_component
	var door : CogitoDoor = interior.get_node("Objects/Door/Door")
	var hints := []
	pic.hint_prompt.connect(func(icon, text): hints.append(text))
	door.is_locked = true
	door.key = Resource.new()
	door.key_hint = "Needs a key"
	place_player(p, Vector3(0, 0.85, 2.6), Vector3(0, 1.0, 1.0))
	await frames(5)
	check(pic.object_detected, "door detected")
	tap("interact")
	await frames(3)
	check(door.is_locked and !door.is_open, "locked door stays locked without an item system")
	check("Needs a key" in hints, "key hint shown")
	door.unlock_door()
	tap("interact")
	await frames(30)
	check(door.is_open, "unlocked door opens on interact")
	# Look at the swung-open door panel to close it.
	place_player(p, Vector3(0, 0.85, 2.6), door.get_node("CollisionShape3D").global_position)
	await frames(5)
	tap("interact")
	await frames(30)
	check(!door.is_open, "door closes on interact")
