extends Node
## Base class for headless functional tests. See tools/qa/test_runner.gd.

var failed := false
var fail_count := 0


func check(condition: bool, label: String) -> void:
	if condition:
		print("  ok   ", label)
	else:
		failed = true
		fail_count += 1
		print("  FAIL ", label)


## Waits [param n] physics ticks, then one complete process frame. Under load Godot runs several physics
## ticks per process frame, so state updated in _process (interaction prompts, HUD) can lag physics;
## finishing on a full process frame keeps checks after frames() deterministic (KI-001).
func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame


func seconds(t: float) -> void:
	await get_tree().create_timer(t, true, true).timeout


## Changes the current scene and waits until it has been ready for a few frames.
func open_scene(path: String) -> Node:
	var packed: PackedScene = load(path)
	var scene := packed.instantiate()
	var old := get_tree().current_scene
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	if old and old != self and old.name != "test_runner":
		old.queue_free()
	await frames(5)
	return scene


## Presses an action: sets the polled state and sends the event through the viewport (_input,
## GUI, _unhandled_input). Headless Godot does not dispatch Input.parse_input_event to nodes.
func press(action: String) -> void:
	Input.action_press(action)
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	send(ev)


func release(action: String) -> void:
	Input.action_release(action)
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = false
	send(ev)


func send(event: InputEvent) -> void:
	get_tree().root.push_input(event)


func tap(action: String) -> void:
	press(action)
	await frames(2)
	release(action)
	await frames(2)


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Waits until [param condition] returns true or [param timeout] seconds pass. Returns the final result.
func wait_until(condition: Callable, timeout: float = 5.0) -> bool:
	var t := 0.0
	while t < timeout:
		if condition.call():
			return true
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	return condition.call()


## The current scene's instance id (0 while there is none). Compare scenes by id in wait_until lambdas: a captured
## scene is freed when the game changes region, and a lambda reading a freed capture errors.
func _scene_id() -> int:
	var cs := get_tree().current_scene
	return cs.get_instance_id() if cs else 0


func find_player() -> PlayerController:
	return get_tree().get_first_node_in_group("Player") as PlayerController


## Places the player at [param pos] (feet on the ground plus collider offset) looking at [param target].
func place_player(player: Node3D, pos: Vector3, target: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	var flat := Vector3(target.x, pos.y, target.z)
	if flat.distance_to(pos) > 0.01:
		player.look_at(flat, Vector3.UP)
	# Pitch the head so the eye ray hits the target.
	var eye : Vector3 = player.head.global_position
	var to := target - eye
	var horiz := Vector2(to.x, to.z).length()
	player.head.rotation.x = atan2(to.y, horiz)
	player.neck.rotation = Vector3.ZERO


func key_event(physical_keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = physical_keycode
	ev.pressed = pressed
	Input.parse_input_event(ev)


## Waits for a scene change triggered through the loading screen.
func wait_for_scene(scene_name: String, timeout: float = 10.0) -> Node:
	# By the computer's clock: a region loads on a thread, and a run with --fixed-fps is over before it is there (WP-243).
	var limit := Time.get_ticks_msec() + int(timeout * 1000.0)
	while !(get_tree().current_scene != null and get_tree().current_scene.name == scene_name) and Time.get_ticks_msec() < limit:
		var began := Time.get_ticks_msec()
		await get_tree().process_frame
		OS.delay_msec(clampi(16 - (Time.get_ticks_msec() - began), 0, 16))
	# ... and for its walking surface, by the clock: on a busy machine it came after the first checks (0266).
	var until := Time.get_ticks_msec() + 30000
	while get_tree().current_scene and Time.get_ticks_msec() < until and !get_tree().current_scene.find_children("*", "NavigationAutoBaker", true, false).all(func(b): return b.is_baked or !b.bake_on_ready):
		await get_tree().process_frame
	await frames(10)
	return get_tree().current_scene
