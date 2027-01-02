@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name PlayerCameraController
extends Node
## Adds third-person view and zoom to a [PlayerController] without changing its first-person rig.
##
## The player keeps rotating its body (yaw) and head (pitch) exactly as before. In third person a
## SpringArm3D on the head places a second camera behind the shoulder, so the view orbits with the head
## and never clips through walls. A "body" visual is drawn on its own render layer, which the first-person
## camera ignores. Zoom changes the FOV in first person and the arm length in third person.
##
## ORBIT mode (optional, add it to [member enabled_modes]) is a free third-person camera: the mouse orbits
## the camera around the player, movement is relative to the camera and the body turns to face where it
## walks. It uses its own pivot so the over-the-shoulder rig is untouched.
##
## Input actions (optional, see project.godot): [member toggle_action], [member zoom_in_action],
## [member zoom_out_action].

signal camera_mode_changed(mode: CameraMode)
## The player chose another field of view in the options.
signal fov_changed(fov: float)

enum CameraMode { FIRST_PERSON, THIRD_PERSON, ORBIT }

## Defaults to the parent node.
@export var player : PlayerController
@export var first_person_camera : Camera3D
@export var third_person_camera : Camera3D
@export var third_person_arm : SpringArm3D
## Visual (mesh or model root) that represents the player. Only visible to the third-person camera.
@export var body_visual : Node3D
## Render layer (1-20) used for [member body_visual]. The first-person camera does not render it.
@export_range(1, 20) var body_render_layer : int = 2
@export var initial_mode : CameraMode = CameraMode.FIRST_PERSON
@export var allow_mode_toggle : bool = true
## Modes the toggle action cycles through, in order.
@export var enabled_modes : Array[CameraMode] = [CameraMode.FIRST_PERSON, CameraMode.THIRD_PERSON]

@export_group("Orbit camera")
## Height of the orbit pivot above the player origin.
@export var orbit_height : float = 0.9
@export var orbit_distance_default : float = 4.5
@export var orbit_pitch_min_deg : float = -70.0
@export var orbit_pitch_max_deg : float = 60.0
## How fast the body turns to face its movement in orbit mode (per second).
@export var orbit_turn_speed : float = 10.0

@export_group("Input actions")
@export var toggle_action : String = "camera_toggle"
@export var zoom_in_action : String = "zoom_in"
@export var zoom_out_action : String = "zoom_out"

@export_group("First person zoom")
@export var fov_default : float = 75.0
@export var fov_min : float = 30.0
@export var fov_step : float = 10.0

@export_group("Third person zoom")
@export var distance_default : float = 3.0
@export var distance_min : float = 1.2
@export var distance_max : float = 6.0
@export var distance_step : float = 0.5

@export_group("Behaviour")
## How quickly zoom changes reach their target.
@export var zoom_smoothing : float = 10.0
## In third person, aim the interaction raycast from the camera through the screen centre (crosshair).
@export var align_interaction_ray : bool = true

var mode : CameraMode = CameraMode.FIRST_PERSON
var target_fov : float
var target_distance : float
var _ray : RayCast3D
var _ray_local_transform : Transform3D
var _ray_base_length : float = 2.5
var _orbit_pivot : Node3D
var _orbit_arm : SpringArm3D
var _orbit_camera : Camera3D
var _orbit_yaw := 0.0
var _orbit_pitch := -0.25
var _orbit_target_distance := 4.5


func _ready() -> void:
	if player == null:
		player = get_parent() as PlayerController
	if player == null:
		push_error("PlayerCameraController must be a child of a PlayerController or have `player` set.")
		set_physics_process(false)
		return
	if first_person_camera == null:
		first_person_camera = player.camera
	var cfg := ConfigFile.new()
	if cfg.load(OptionsConstants.config_file_name) == OK:
		OptionsConstants.drop_nonsense(cfg)
		fov_default = cfg.get_value(OptionsConstants.section_name, OptionsConstants.fov_key, fov_default)
	add_to_group(&"field_of_view")      # the options page tells it at once
	target_fov = fov_default
	target_distance = distance_default
	if first_person_camera:
		first_person_camera.fov = fov_default
		first_person_camera.set_cull_mask_value(body_render_layer, false)
	if third_person_camera:
		third_person_camera.set_cull_mask_value(body_render_layer, true)
	if third_person_arm:
		third_person_arm.spring_length = distance_default
		third_person_arm.add_excluded_object(player.get_rid())
	if body_visual is VisualInstance3D:
		_set_layer_recursive(body_visual)
	elif body_visual:
		for child in body_visual.find_children("", "VisualInstance3D", true, false):
			_set_layer_recursive(child)
	# The PlayerController assigns the raycast in its own _ready, which runs after ours.
	_cache_ray.call_deferred()
	set_mode.call_deferred(initial_mode)


func _cache_ray() -> void:
	var pic := player.player_interaction_component
	if pic and pic.interaction_raycast:
		_ray = pic.interaction_raycast
		_ray_local_transform = _ray.transform
		_ray_base_length = absf(_ray.target_position.z)


func _set_layer_recursive(node: Node) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = 1 << (body_render_layer - 1)


## Switches view. Safe to call any time.
func set_mode(new_mode: CameraMode) -> void:
	var was_orbit := mode == CameraMode.ORBIT
	mode = new_mode
	if mode == CameraMode.ORBIT:
		_ensure_orbit_rig()
		if !was_orbit:
			_orbit_yaw = player.global_rotation.y
			_orbit_pitch = -0.25
		player.look_input_handler = self
		player.move_reference = _orbit_pivot
		player.head.rotation.x = 0.0
		_update_orbit_pivot()
		_orbit_camera.make_current()
	else:
		if was_orbit:
			player.look_input_handler = null
			player.move_reference = null
			player.rotation.y = _orbit_yaw
		var third := mode == CameraMode.THIRD_PERSON and third_person_camera != null
		if third:
			third_person_camera.make_current()
		elif first_person_camera:
			first_person_camera.make_current()
	if body_visual:
		body_visual.visible = mode != CameraMode.FIRST_PERSON
	camera_mode_changed.emit(mode)


## Cycles through [member enabled_modes].
func toggle_mode() -> void:
	var modes := enabled_modes if !enabled_modes.is_empty() else [CameraMode.FIRST_PERSON, CameraMode.THIRD_PERSON]
	var i := modes.find(mode)
	set_mode(modes[(i + 1) % modes.size()])


## True for both third-person styles.
func is_third_person() -> bool:
	return mode != CameraMode.FIRST_PERSON


func get_active_camera() -> Camera3D:
	match mode:
		CameraMode.ORBIT: return _orbit_camera
		CameraMode.THIRD_PERSON: return third_person_camera
	return first_person_camera


func _ensure_orbit_rig() -> void:
	if _orbit_pivot:
		return
	_orbit_pivot = Node3D.new()
	_orbit_pivot.name = "OrbitPivot"
	_orbit_pivot.top_level = true
	add_child(_orbit_pivot)
	_orbit_arm = SpringArm3D.new()
	_orbit_arm.name = "OrbitArm"
	_orbit_arm.spring_length = orbit_distance_default
	_orbit_arm.margin = 0.25
	_orbit_arm.collision_mask = third_person_arm.collision_mask if third_person_arm else 1
	_orbit_arm.add_excluded_object(player.get_rid())
	_orbit_pivot.add_child(_orbit_arm)
	_orbit_camera = Camera3D.new()
	_orbit_camera.name = "OrbitCamera"
	_orbit_camera.fov = 70.0
	_orbit_camera.far = first_person_camera.far if first_person_camera else 4000.0
	_orbit_camera.set_cull_mask_value(body_render_layer, true)
	_orbit_arm.add_child(_orbit_camera)
	_orbit_target_distance = orbit_distance_default


func _update_orbit_pivot() -> void:
	_orbit_pivot.global_position = player.global_position + Vector3(0, orbit_height, 0)
	_orbit_pivot.global_rotation = Vector3(_orbit_pitch, _orbit_yaw, 0.0)


## Called by the player while orbiting (see PlayerController.look_input_handler).
func handle_look_input(event: InputEvent) -> bool:
	if mode != CameraMode.ORBIT or not event is InputEventMouseMotion:
		return false
	var sens : float = deg_to_rad(player.MOUSE_SENS)
	_orbit_yaw -= event.relative.x * sens
	var dy : float = event.relative.y * sens
	_orbit_pitch += dy if player.INVERT_Y_AXIS else -dy
	_orbit_pitch = clampf(_orbit_pitch, deg_to_rad(orbit_pitch_min_deg), deg_to_rad(orbit_pitch_max_deg))
	return true


func handle_joystick_look(h: float, v: float) -> void:
	if mode != CameraMode.ORBIT:
		return
	_orbit_yaw -= deg_to_rad(v * player.JOY_V_SENS)
	_orbit_pitch = clampf(_orbit_pitch + deg_to_rad(h * player.JOY_H_SENS) * (1.0 if player.INVERT_Y_AXIS else -1.0), deg_to_rad(orbit_pitch_min_deg), deg_to_rad(orbit_pitch_max_deg))


func get_orbit_yaw() -> float:
	return _orbit_yaw


## Positive steps zoom in, negative steps zoom out.
func zoom(steps: float) -> void:
	if mode == CameraMode.ORBIT:
		_orbit_target_distance = clampf(_orbit_target_distance - steps * distance_step, distance_min, distance_max * 1.5)
	elif is_third_person():
		target_distance = clampf(target_distance - steps * distance_step, distance_min, distance_max)
	else:
		target_fov = clampf(target_fov - steps * fov_step, fov_min, fov_default)


## Another field of view from now on; how far the player has zoomed in stays.
func set_fov(fov: float) -> void:
	var zoomed := minf(target_fov - fov_default, 0.0)
	fov_default = clampf(fov, OptionsConstants.FOV_MIN, OptionsConstants.FOV_MAX)
	target_fov = maxf(fov_default + zoomed, fov_min)
	if first_person_camera:
		first_person_camera.fov = target_fov
	fov_changed.emit(fov_default)


func reset_zoom() -> void:
	target_fov = fov_default
	target_distance = distance_default
	_orbit_target_distance = orbit_distance_default


func _unhandled_input(event: InputEvent) -> void:
	if player == null or player.is_movement_paused:
		return
	if allow_mode_toggle and InputMap.has_action(toggle_action) and event.is_action_pressed(toggle_action):
		toggle_mode()
	elif InputMap.has_action(zoom_in_action) and event.is_action_pressed(zoom_in_action):
		zoom(1)
	elif InputMap.has_action(zoom_out_action) and event.is_action_pressed(zoom_out_action):
		zoom(-1)


func _physics_process(delta: float) -> void:
	var t := clampf(delta * zoom_smoothing, 0.0, 1.0)
	if first_person_camera:
		first_person_camera.fov = lerpf(first_person_camera.fov, target_fov, t)
	if third_person_arm:
		third_person_arm.spring_length = lerpf(third_person_arm.spring_length, target_distance, t)
	if mode == CameraMode.ORBIT and _orbit_pivot:
		_orbit_arm.spring_length = lerpf(_orbit_arm.spring_length, _orbit_target_distance, t)
		_update_orbit_pivot()
		# Face the direction of travel.
		var v := Vector2(player.velocity.x, player.velocity.z)
		if v.length() > 0.3 and !player.is_movement_paused:
			player.rotation.y = lerp_angle(player.rotation.y, atan2(-v.x, -v.y), clampf(delta * orbit_turn_speed, 0.0, 1.0))
		player.head.rotation.x = lerpf(player.head.rotation.x, 0.0, t)
	_update_interaction_ray()


func _process(_delta: float) -> void:
	# Smooth camera follow at render rate.
	if mode == CameraMode.ORBIT and _orbit_pivot:
		_update_orbit_pivot()


func _update_interaction_ray() -> void:
	if _ray == null or !is_instance_valid(_ray):
		return
	var pic := player.player_interaction_component
	var reach : float = pic.interaction_distance if pic.interaction_distance > 0 else _ray_base_length
	var cam := get_active_camera()
	if is_third_person() and align_interaction_ray and cam:
		# Cast from the camera; extend by the camera's distance so reach is measured from the player.
		_ray.global_transform = cam.global_transform
		var arm : SpringArm3D = _orbit_arm if mode == CameraMode.ORBIT else third_person_arm
		var arm_length : float = arm.get_hit_length() if arm else 0.0
		_ray.target_position = Vector3(0, 0, -(reach + arm_length))
	else:
		_ray.transform = _ray_local_transform
		_ray.target_position = Vector3(0, 0, -reach)
