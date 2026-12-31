class_name FreeCamera
extends Node3D
## WP-233: the test menu's own camera: it flies where one looks (W A S D or the left stick, jump up, crouch down, sprint for fast, the wheel for how fast), Zhen stays where
## he is. The menu key or the test menu's key ends it; the action key puts Zhen where the camera is.

signal ended

const TURN := 0.0024

var speed := 6.0
var cam : Camera3D
var _was : Camera3D
var _player : Node3D
var _yaw := 0.0
var _pitch := 0.0
var _mouse := Input.MOUSE_MODE_CAPTURED
var _tip : Label


static func current(tree: SceneTree) -> FreeCamera:
	return tree.get_first_node_in_group(&"free_camera") as FreeCamera


static func start(tree: SceneTree) -> FreeCamera:
	var old := current(tree)
	if old:
		return old
	var from := tree.root.get_viewport().get_camera_3d()
	if from == null or tree.current_scene == null:
		return null
	var f := FreeCamera.new()
	f._was = from
	f._player = tree.get_first_node_in_group(&"Player") as Node3D
	tree.current_scene.add_child(f)
	return f


func _ready() -> void:
	name = "FreeCamera"
	add_to_group(&"free_camera")
	global_transform = Transform3D(Basis.IDENTITY, _was.global_position)
	var e := _was.global_transform.basis.get_euler()
	_yaw = e.y
	_pitch = e.x
	cam = Camera3D.new()
	cam.fov = _was.fov
	cam.near = _was.near
	cam.far = _was.far
	add_child(cam)
	_turn()
	cam.make_current()
	_hold(true)
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	_tip = Label.new()
	_tip.text = "Free camera: W A S D, %s up, %s down, wheel: how fast.  %s: Zhen comes here.  Esc: back." % [InputLabels.label(&"jump"), InputLabels.label(&"crouch"), InputLabels.label(&"interact")]
	_tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 18)
	_tip.add_theme_font_size_override(&"font_size", 15)
	_tip.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.8))
	_tip.add_theme_constant_override(&"outline_size", 5)
	layer.add_child(_tip)
	get_tree().create_timer(6.0).timeout.connect(func() -> void:
		if is_instance_valid(_tip):
			_tip.hide())


## Zhen stands still and hears nothing of the keys meanwhile.
func _hold(on: bool) -> void:
	if !is_instance_valid(_player):
		return
	_player.set("is_showing_ui", on)
	if on:
		_player.call("_on_pause_movement")
		_player.set("velocity", Vector3.ZERO)
	else:
		_player.call("_on_resume_movement")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func stop(bring := false) -> void:
	if bring and is_instance_valid(_player):
		_player.global_position = global_position - Vector3(0, 0.7, 0)
	_hold(false)
	if is_instance_valid(_was) and _was.is_inside_tree():
		_was.make_current()
	remove_from_group(&"free_camera")
	ended.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_yaw -= event.relative.x * TURN
		_pitch = clampf(_pitch - event.relative.y * TURN, -1.55, 1.55)
		_turn()
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		speed = clampf(speed * (1.25 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8), 0.5, 160.0)
	elif event.is_action_pressed(&"menu"):
		stop()
	elif event.is_action_pressed(&"interact"):
		stop(true)
	else:
		return
	get_viewport().set_input_as_handled()


func _turn() -> void:
	basis = Basis.from_euler(Vector3(_pitch, _yaw, 0))


func _process(delta: float) -> void:
	var d := delta / maxf(Engine.time_scale, 0.01)         # at its own pace when the world is slowed
	var look := Input.get_vector("look_left", "look_right", "look_up", "look_down") if InputMap.has_action("look_left") else Vector2.ZERO
	if look != Vector2.ZERO:
		_yaw -= look.x * 2.4 * d
		_pitch = clampf(_pitch - look.y * 2.0 * d, -1.55, 1.55)
		_turn()
	var v := Input.get_vector("left", "right", "forward", "back")
	var dir := basis * Vector3(v.x, 0, v.y)
	if Input.is_action_pressed("jump"):
		dir += Vector3.UP
	if Input.is_action_pressed("crouch"):
		dir += Vector3.DOWN
	global_position += dir.limit_length(1.0) * speed * (6.0 if Input.is_action_pressed("sprint") else 1.0) * d
