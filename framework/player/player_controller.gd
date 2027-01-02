@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name PlayerController
extends CharacterBody3D
## Reusable first/third-person character controller.
##
## Based on COGITO's player.gd (itself based on Like475's FPC Advanced). Handles look, walking, sprinting,
## crouching, sliding, jumping, stairs, ladders, headbob, fall damage and footsteps.
## Knows nothing about inventories, items, weapons or quests: gameplay modules extend this class
## (see modules/inventory/player/inventory_player.gd) or listen to its signals.
##
## Tune it per instance with the exported properties, or assign a reusable [PlayerMovementSettings]
## resource to [member movement_settings], which overrides the exported values when the player is ready.

## Emitted when the menu action is pressed while an interface (readable, keypad, inventory…) is open,
## so that interface can close itself.
signal menu_pressed(player_interaction_component: PlayerInteractionComponent)
signal player_state_loaded()
## Used to hide HUD elements like the crosshair when another interface is open.
signal toggled_interface(is_showing_ui: bool)
## Emitted when the health attribute reaches zero.
signal died()
## Emitted for every footstep the player makes (sound or not); games use it for noise (EFT: WP-017).
signal footstep()
## Emitted the frame the player leaves the ground by jumping.
signal jumped()
## Emitted the frame the player touches the ground after being airborne. [param fall_speed] is positive.
signal landed(fall_speed: float)
## Emitted whenever [method get_movement_state] changes. Useful for animation, audio and AI perception.
signal movement_state_changed(previous_state: StringName, new_state: StringName)

## Reference to Pause menu node
@export var pause_menu : NodePath
## Reference to Player HUD node
@export var player_hud : NodePath
## Optional reusable movement preset. When set, its values replace the exported movement values below on ready.
@export var movement_settings : PlayerMovementSettings
# Used for handling input when UI is open/displayed
var is_showing_ui : bool

## Damage the player takes if falling from great height. Leave at 0 if you don't want to use this.
@export var fall_damage : int
## Fall velocity at which fall damage is triggered. This is negative y-Axis. -5 is a good starting point but might be a bit too sensitive.
@export var fall_damage_threshold : float = -5

### PLAYER ATTRIBUTE SYSTEM (optional CogitoAttribute children):
var player_attributes : Array[Node]
var stamina_attribute : CogitoAttribute = null
## Kept for compatibility with modules that look it up (e.g. the immersive_sim visibility attribute).
var visibility_attribute : CogitoAttribute

# Node caching
@onready var player_interaction_component: PlayerInteractionComponent = $PlayerInteractionComponent
@onready var neck: Node3D = $Neck
@onready var head: Node3D = $Neck/Head
@onready var eyes: Node3D = $Neck/Head/Eyes
@onready var camera: Camera3D = $Neck/Head/Eyes/Camera
@onready var animationPlayer: AnimationPlayer = $Neck/Head/Eyes/AnimationPlayer

@onready var standing_collision_shape: CollisionShape3D = $StandingCollisionShape
@onready var crouching_collision_shape: CollisionShape3D = $CrouchingCollisionShape
@onready var crouch_raycast: RayCast3D = $CrouchRayCast
@onready var sliding_timer: Timer = $SlidingTimer
@onready var footstep_timer: Timer = $FootstepTimer
@onready var jump_timer: Timer = $JumpCooldownTimer

# Carryable position for item control.
@onready var carryable_position = %CarryablePosition
@onready var footstep_player = $FootstepPlayer
@onready var footstep_surface_detector : FootstepSurfaceDetector = $FootstepPlayer

@export_group("Audio")
## AudioStream that gets played when the player jumps.
@export var jump_sound : AudioStream
@export var walk_volume_db : float = -38.0
@export var sprint_volume_db : float = -30.0
@export var crouch_volume_db : float = -60.0
## Seconds between footsteps when moving faster than [member FOOTSTEP_FAST_SPEED].
@export var FOOTSTEP_INTERVAL_FAST : float = 0.3
## Seconds between footsteps at lower speeds.
@export var FOOTSTEP_INTERVAL_SLOW : float = 0.6
## Horizontal speed above which the fast footstep interval is used.
@export var FOOTSTEP_FAST_SPEED : float = 3.4

@export_group("Movement Properties")
@export var JUMP_VELOCITY : float= 4.5
@export var CROUCH_JUMP_VELOCITY : float = 3.0
@export var WALKING_SPEED : float = 5.0
@export var SPRINTING_SPEED : float = 8.0
@export var CROUCHING_SPEED : float = 3.0
@export var CROUCHING_DEPTH : float = -0.9
@export var CAN_CROUCH_JUMP = true
@export var MOUSE_SENS : float = 0.25
@export var LERP_SPEED : float = 10.0
@export var AIR_LERP_SPEED : float = 6.0
@export var FREE_LOOK_TILT_AMOUNT : float = 5.0
@export var SLIDING_SPEED : float = 5.0
@export var SLIDE_JUMP_MOD : float = 1.5
## Lower bound applied to the horizontal speed every frame (COGITO default 3.0).
@export var SPEED_CLAMP_MIN : float = 3.0
## Upper bound applied to the horizontal speed every frame (COGITO default 12.0).
@export var SPEED_CLAMP_MAX : float = 12.0
## Vertical look limit in degrees (up and down).
@export var PITCH_LIMIT_DEG : float = 90.0

@export_subgroup("Feature toggles")
@export var CAN_JUMP : bool = true
@export var CAN_SPRINT : bool = true
@export var CAN_CROUCH : bool = true
@export var CAN_SLIDE : bool = true
@export var CAN_FREE_LOOK : bool = true
@export var CAN_USE_LADDERS : bool = true

@export_group("Headbob")
@export_enum("Minimal:1", "Average:3", "Full:7") var HEADBOBBLE : int
var WIGGLE_ON_WALKING_SPEED : float = 14.0
var WIGGLE_ON_SPRINTING_SPEED : float = 22.0
var WIGGLE_ON_CROUCHING_SPEED : float = 10.0

@export var WIGGLE_ON_WALKING_INTENSITY : float = 0.1
@export var WIGGLE_ON_SPRINTING_INTENSITY : float = 0.2
@export var WIGGLE_ON_CROUCHING_INTENSITY : float = 0.05
@export var CAN_BUNNYHOP : bool = true
@export var BUNNY_HOP_ACCELERATION : float = 0.1
@export var INVERT_Y_AXIS : bool = false

## STAIR HANDLING STUFF
@export_group("Stair Handling")
var is_step : bool = false
## The last physics frame in which something (a lift) carried the player and set his height itself: no stairs meanwhile.
var carried_frame := -1000
var step_check_height : Vector3 = STEP_HEIGHT_DEFAULT / STEP_CHECK_COUNT
var gravity_vec : Vector3 = Vector3.ZERO
## External shove added on top of the player's own movement ([method push]); m/s, decays at PUSH_DECAY.
var _push := Vector3.ZERO
const PUSH_DECAY := 14.0
var head_offset : Vector3 = Vector3.ZERO
var snap : Vector3 = Vector3.ZERO
## This sets the camera smoothing when going up/down stairs as the player snaps to each stair step.
@export var step_height_camera_lerp : float = 2.5
## This sets the height of what is still considered a step (instead of a wall/edge)
@export var STEP_HEIGHT_DEFAULT : Vector3 = Vector3(0, 0.5, 0)
## This sets the step slope degree check. When set to 0, tiny edges etc might stop the player in it's tracks. 1 seems to work fine.
@export var STEP_MAX_SLOPE_DEGREE : float = 0.0
const STEP_CHECK_COUNT : int = 2
const WALL_MARGIN : float = 0.001

@export_group("Ladder Handling")
var on_ladder : bool = false
@export var CAN_SPRINT_ON_LADDER : bool = false
@export var LADDER_SPEED : float = 2.0
@export var LADDER_SPRINT_SPEED : float = 3.3
@export var LADDER_COOLDOWN : float = 0.5
const LADDER_JUMP_SCALE : float = 0.5
var ladder_on_cooldown : bool = false

@export_group("Gamepad Properties")
@export var JOY_DEADZONE : float = 0.15
@export var JOY_V_SENS : int = 4
@export var JOY_H_SENS : int = 3
## WP-252: beyond the dead zone the stick's answer rises from nothing, by this power: fine near the middle, full speed at the rim.
@export var JOY_CURVE : float = 1.7

var joystick_h_event
var joystick_v_event

var initial_carryable_height #Used to change carryable position based if player is standing or crouching

var config = ConfigFile.new()

var current_speed : float = 5.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var direction : Vector3 = Vector3.ZERO
var is_walking : bool = false
var is_sprinting : bool = false
var is_crouching : bool = false
var is_free_looking : bool  = false
var slide_vector : Vector2 = Vector2.ZERO
var wiggle_vector : Vector2 = Vector2.ZERO
var wiggle_index : float = 0.0
var wiggle_current_intensity : float = 0.0
var bunny_hop_speed : float = SPRINTING_SPEED
var last_velocity : Vector3= Vector3.ZERO
var stand_after_roll : bool = false
var is_movement_paused : bool = false
var is_dead : bool = false
var _was_on_floor : bool = true
var _movement_state : StringName = &"idle"
## Optional object that consumes look input instead of the body/head (e.g. an orbit camera).
## Implements handle_look_input(event) -> bool and handle_joystick_look(h: float, v: float).
var look_input_handler : Object = null
## Optional node whose yaw defines "forward" for movement (orbit cameras). Null = the body.
var move_reference : Node3D = null


func _ready():
	CogitoSceneManager._current_player_node = self
	add_to_group("Player")
	EntityRegistry.register(self, [&"player"])
	player_interaction_component.interaction_raycast = $Neck/Head/Eyes/Camera/InteractionRaycast
	player_interaction_component.exclude_player(get_rid())

	randomize()

	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	if movement_settings:
		movement_settings.apply_to(self)

	_setup_attributes()

	#Set the Headbobble for real, as we can not manipulate vars while their created :/
	WIGGLE_ON_WALKING_SPEED = HEADBOBBLE * 2
	WIGGLE_ON_SPRINTING_SPEED = HEADBOBBLE * 3
	WIGGLE_ON_CROUCHING_SPEED = HEADBOBBLE * 1.5

	_reload_options()

	# Pause Menu setup
	if pause_menu:
		var pause_menu_node = get_node(pause_menu)
		pause_menu_node.resume.connect(_on_pause_menu_resume) # Hookup resume signal from Pause Menu
		pause_menu_node.close_pause_menu() # Making sure pause menu is closed on player scene load
	else:
		print("Player has no reference to pause menu.")

	initial_carryable_height = carryable_position.position.y


## Finds CogitoAttribute children (including ones added to an instanced player from a level scene)
## and wires the well-known ones. Override to add your own wiring; call super().
func _setup_attributes() -> void:
	player_attributes = find_children("", "CogitoAttribute", false, false)
	for attribute in player_attributes:
		print("Cogito Attribute found: ", attribute.attribute_name)

		if attribute.attribute_name == "health" and attribute.has_signal("death"): # Detect player death
			attribute.death.connect(_on_death)

		if attribute.attribute_name == "stamina": # Movements that require stamina checks
			stamina_attribute = attribute

		if attribute.attribute_name == "visibility":
			visibility_attribute = attribute

		# Optional cross-attribute wiring (immersive_sim module: sanity reacts to visibility)
		if attribute.attribute_name == "sanity" and visibility_attribute and attribute.has_method("on_visibility_changed"):
			visibility_attribute.attribute_changed.connect(attribute.on_visibility_changed)


## Returns the attribute with the given name, or null.
func get_attribute(attribute_name: String) -> CogitoAttribute:
	for attribute in player_attributes:
		if attribute.attribute_name == attribute_name:
			return attribute
	return null


## Increase an attribute. [param value_type] is a [enum CogitoAttribute.ValueType]
## (CURRENT adds to the current value, MAX raises the maximum).
## Returns false if the attribute doesn't exist or is already full.
func increase_attribute(attribute_name: String, value: float, value_type: int = CogitoAttribute.ValueType.CURRENT) -> bool:
	var attribute := get_attribute(attribute_name)
	if attribute == null:
		print("Player: increase_attribute: no attribute named ", attribute_name)
		return false
	if value_type == CogitoAttribute.ValueType.MAX:
		attribute.value_max += value
		attribute.add(value)
		return true
	if attribute.value_current == attribute.value_max:
		return false
	attribute.add(value)
	return true


func decrease_attribute(attribute_name: String, value: float):
	var attribute := get_attribute(attribute_name)
	if attribute:
		attribute.subtract(value)


## Fall damage on landing; games can route it through their damage system (EFT: Damageable, WP-016).
func take_fall_damage(amount: float) -> void:
	decrease_attribute("health", amount)


func _on_death():
	is_dead = true
	died.emit()


# Methods to pause input (for Menu or Dialogues etc)
func _on_pause_movement():
	if !is_movement_paused:
		is_movement_paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_resume_movement():
	if is_movement_paused:
		is_movement_paused = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

# reload options user may have changed while paused.
func _reload_options():
	var err = config.load(OptionsConstants.config_file_name)
	if err == 0:
		OptionsConstants.drop_nonsense(config)
		print("Player: Options reloaded.")
		INVERT_Y_AXIS = config.get_value(OptionsConstants.section_name, OptionsConstants.invert_vertical_axis_key, INVERT_Y_AXIS)
		MOUSE_SENS = config.get_value(OptionsConstants.section_name, OptionsConstants.mouse_sensitivity_key, MOUSE_SENS)

# Signal from Pause Menu
func _on_pause_menu_resume():
	_reload_options()
	_on_resume_movement()


## EFT: closes an open page that leaves the world running (the map, the standing, routes and journal pages):
## Escape or Start closes it rather than opening the pause menu over it (the routes and journal pages could not be
## closed that way before; found by test_eft_monkey). True if one was open.
func _overlay_page_open() -> bool:
	for n in get_tree().get_nodes_in_group(&"eft_overlay_page"):
		if n.has_method("is_open") and n.is_open():
			return true
	return false


func _close_overlay_page() -> bool:
	for n in get_tree().get_nodes_in_group(&"eft_overlay_page"):
		if n.has_method("is_open") and n.is_open():
			n.close()
			return true
	return false


## Opens the pause menu (if one is assigned).
func open_pause_menu() -> void:
	if pause_menu and !is_movement_paused and !is_dead:
		_on_pause_movement()
		get_node(pause_menu).open_pause_menu()


## Basis used to turn movement input into a world direction.
func get_move_basis() -> Basis:
	if move_reference:
		return Basis(Vector3.UP, move_reference.global_rotation.y)
	return transform.basis


func _input(event):
	# EFT: a page over the running world (the map, the journal, the household) shows the cursor to click with:
	# moving it turned the view behind the page (WP-195 screen sweep). The stick's look waits too.
	var page_up := (event is InputEventMouseMotion or event is InputEventJoypadMotion) and _overlay_page_open()
	if page_up:
		joystick_h_event = null
		joystick_v_event = null
	elif event is InputEventMouseMotion and !is_movement_paused and look_input_handler and look_input_handler.handle_look_input(event):
		pass
	elif event is InputEventMouseMotion and !is_movement_paused:
		if is_free_looking:
			neck.rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENS))
			neck.rotation.y = clamp(neck.rotation.y, deg_to_rad(-120), deg_to_rad(120))
		else:
			rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENS))

		if INVERT_Y_AXIS:
			head.rotate_x(-deg_to_rad(-event.relative.y * MOUSE_SENS))
		else:
			head.rotate_x(deg_to_rad(-event.relative.y * MOUSE_SENS))
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-PITCH_LIMIT_DEG), deg_to_rad(PITCH_LIMIT_DEG))

	# Checking Analog stick input for mouse look
	if event is InputEventJoypadMotion and !is_movement_paused and !page_up:
		if event.get_axis() == 2:
			joystick_v_event = event
		if event.get_axis() == 3:
			joystick_h_event = event

	# Opens Pause Menu if Menu button is pressed.
	if event.is_action_pressed("menu"):
		if is_showing_ui: #Behaviour when pressing ESC/menu while external UI is open (Readables, Keypad, Inventory etc)
			menu_pressed.emit(player_interaction_component)
		elif _close_overlay_page():
			get_viewport().set_input_as_handled()
		else:
			open_pause_menu()

	_handle_extra_input(event)


## Extension point for subclasses (e.g. the inventory module's inventory toggle).
func _handle_extra_input(_event: InputEvent) -> void:
	pass


## Returns the movement input (x = strafe, y = forward/back). Override for AI control, replays, etc.
func get_move_input() -> Vector2:
	if is_movement_paused:
		return Vector2.ZERO
	return Input.get_vector("left", "right", "forward", "back")


## A coarse, read-only movement state for animation, audio and AI:
## &"idle", &"walk", &"sprint", &"crouch", &"slide", &"air", &"ladder" or &"dead".
func get_movement_state() -> StringName:
	return _movement_state


func _update_movement_state() -> void:
	var new_state : StringName
	if is_dead:
		new_state = &"dead"
	elif on_ladder:
		new_state = &"ladder"
	elif !is_on_floor():
		new_state = &"air"
	elif !sliding_timer.is_stopped():
		new_state = &"slide"
	elif Vector2(velocity.x, velocity.z).length() < 0.2:
		new_state = &"crouch" if is_crouching else &"idle"
	elif is_crouching:
		new_state = &"crouch"
	elif is_sprinting:
		new_state = &"sprint"
	else:
		new_state = &"walk"
	if new_state != _movement_state:
		var previous := _movement_state
		_movement_state = new_state
		movement_state_changed.emit(previous, new_state)


# Cache allocation of test motion parameters.
@onready var _params: PhysicsTestMotionParameters3D = PhysicsTestMotionParameters3D.new()

func params(transform3d, motion):
	var params : PhysicsTestMotionParameters3D = _params
	params.from = transform3d
	params.motion = motion
	params.recovery_as_collision = true
	return params

@onready var self_rid: RID = self.get_rid()
@onready var test_motion_result: PhysicsTestMotionResult3D = PhysicsTestMotionResult3D.new()

func test_motion(transform3d: Transform3D, motion: Vector3) -> bool:
	return PhysicsServer3D.body_test_motion(self_rid, params(transform3d, motion), test_motion_result)

func ladder_buffer_finished():
	ladder_on_cooldown = false

func enter_ladder(ladder: CollisionShape3D, ladderDir: Vector3):
	# called by ladder_area.gd
	if !CAN_USE_LADDERS:
		return
	# try and capture player's intent based on where they're looking
	var look_vector = camera.get_camera_transform().basis
	var looking_away = look_vector.z.dot(ladderDir) < 0.33
	var looking_down = look_vector.z.dot(Vector3.UP) > 0.5
	if looking_down or not looking_away:
		var offset = (global_position - ladder.global_position)
		if offset.dot(ladderDir) < -0.1:
			global_translate(ladderDir*offset.length()/4.0)
		var ladder_timer = get_tree().create_timer(LADDER_COOLDOWN)
		ladder_timer.timeout.connect(ladder_buffer_finished)
		ladder_on_cooldown = true
		on_ladder = true
		return


## WP-121: an action held, or toggled by the InputBindings options (crouch, aiming, sprint); plain hold without them.
func _held(action: StringName) -> bool:
	var ib := get_node_or_null(^"/root/InputBindings")
	return ib.is_held(action) if ib else Input.is_action_pressed(action)


## WP-121: the gamepad look sensitivity option (1.0 without InputBindings).
func _joy_scale() -> float:
	var ib := get_node_or_null(^"/root/InputBindings")
	return float(ib.gamepad_sensitivity) if ib else 1.0


func _process_joystick_look() -> void:
	if (joystick_h_event or joystick_v_event) and _overlay_page_open():
		return
	if is_movement_paused:
		return
	var look := stick_look(Vector2(joystick_v_event.get_axis_value() if joystick_v_event else 0.0, joystick_h_event.get_axis_value() if joystick_h_event else 0.0))
	if look_input_handler:
		look_input_handler.handle_joystick_look(look.y * _joy_scale(), look.x * _joy_scale())
		return
	if look == Vector2.ZERO:
		return
	look *= _joy_scale() * joy_look_factor()
	head.rotate_x(deg_to_rad(look.y * JOY_H_SENS) * (1.0 if INVERT_Y_AXIS else -1.0))
	head.rotation.x = clamp(head.rotation.x, deg_to_rad(-PITCH_LIMIT_DEG), deg_to_rad(PITCH_LIMIT_DEG))
	neck.rotate_y(deg_to_rad(-look.x * JOY_V_SENS))
	neck.rotation.y = clamp(neck.rotation.y, deg_to_rad(-120), deg_to_rad(120))


## WP-252: what the view makes of the stick at [param raw] (x = turn, y = up and down): the same dead zone in every direction, then from nothing to 1 along
## [member JOY_CURVE].
func stick_look(raw: Vector2) -> Vector2:
	var l := raw.length()
	if l <= JOY_DEADZONE:
		return Vector2.ZERO
	return raw / l * pow(clampf((l - JOY_DEADZONE) / (1.0 - JOY_DEADZONE), 0.0, 1.0), JOY_CURVE)


## Extension point (WP-252): slows the stick's look down for a moment (aiming, somebody under the crosshair). 1 = as it is.
func joy_look_factor() -> float:
	return 1.0


### LADDER MOVEMENT
func _process_on_ladder(_delta):
	var input_dir := get_move_input()

	var ladder_speed = LADDER_SPEED

	if CAN_SPRINT_ON_LADDER and _held(&"sprint") and input_dir.length_squared() > 0.1:
		is_sprinting = true
		if stamina_attribute == null or stamina_attribute.value_current > 0:
			ladder_speed = LADDER_SPRINT_SPEED
	else:
		is_sprinting = false

	var jump = Input.is_action_pressed("jump") and !is_movement_paused

	# Processing analog stick mouselook
	_process_joystick_look()

	var look_vector = camera.get_camera_transform().basis
	var looking_down = look_vector.z.dot(Vector3.UP) > 0.5

	# Applying ladder input_dir to direction
	var y_dir = 1 if looking_down else -1
	direction = (transform.basis * Vector3(input_dir.x,input_dir.y * y_dir,0)).normalized()
	velocity = direction * ladder_speed

	if jump:
		velocity += look_vector * Vector3(JUMP_VELOCITY * LADDER_JUMP_SCALE, JUMP_VELOCITY * LADDER_JUMP_SCALE, JUMP_VELOCITY * LADDER_JUMP_SCALE)

	move_and_slide()

	#Step off ladder when on ground
	if is_on_floor() and not ladder_on_cooldown:
		on_ladder = false
	_update_movement_state()

var jumped_from_slide = false

const HEADROOM_WAIT := 8        # physics frames something must have been overhead before one who stands goes down for it
var _headroom : PhysicsShapeQueryParameters3D
var _overhead := 0


## WP-236 (KI-075): whether something fixed is where the upper half of the standing body would be. [member crouch_raycast] sees only what is above its middle: beside a shelf or under a
## railing the body stood up into it and was shoved aside, or stayed with its head in it. A little of the shape's size is left out, so that a wall one leans on is not overhead.
func _low_overhead() -> bool:
	if !is_on_floor() and !is_crouching:
		_overhead = 0
		return false
	if _headroom == null:
		var whole := standing_collision_shape.shape as BoxShape3D
		if whole == null:
			return false
		var upper := BoxShape3D.new()
		upper.size = Vector3(whole.size.x - 0.10, whole.size.y * 0.5 - 0.06, whole.size.z - 0.10)
		_headroom = PhysicsShapeQueryParameters3D.new()
		_headroom.shape = upper
		_headroom.margin = 0.0
		_headroom.exclude = [self_rid]
	_headroom.collision_mask = collision_mask
	_headroom.transform = global_transform * Transform3D(Basis(), standing_collision_shape.position + Vector3(0, (standing_collision_shape.shape as BoxShape3D).size.y * 0.25, 0))
	for hit in get_world_3d().direct_space_state.intersect_shape(_headroom, 4):
		if hit.collider is StaticBody3D:
			_overhead += 1
			return is_crouching or _overhead >= HEADROOM_WAIT
	_overhead = 0
	return false


func _physics_process(delta):
	if on_ladder:
		_process_on_ladder(delta)
		return

	var is_falling: bool = false

	# Getting input direction
	var input_dir := get_move_input()
	# WP-173 (D-239): sprint held, or toggled (a toggle ends when the move input stops).
	if input_dir.length_squared() < 0.01:
		var ib := get_node_or_null(^"/root/InputBindings")
		if ib and ib.get("sprint_toggle"):
			ib.release(&"sprint")
	var wants_sprint : bool = CAN_SPRINT and _held(&"sprint")
	var wants_crouch : bool = CAN_CROUCH and _held(&"crouch") and !is_movement_paused   # WP-121: hold or toggle
	var wants_jump : bool = CAN_JUMP and Input.is_action_pressed("jump") and !is_movement_paused

	# LERP the up/down rotation of whatever you're carrying.
	carryable_position.rotation.z = lerp_angle(carryable_position.rotation.z, head.rotation.x, 5 * delta)

	# Processing analog stick mouselook
	_process_joystick_look()

	if stand_after_roll:
		head.position.y = lerp(head.position.y, 0.0, delta * LERP_SPEED)
		standing_collision_shape.disabled = true
		crouching_collision_shape.disabled = false
		stand_after_roll = false

	var crouched_jump = false
	if is_on_floor():
		# reset our slide-jump state
		jumped_from_slide = false
	else:
		# if we're jumping from a pure crouch (no slide), then we want to lock our crouch state
		crouched_jump = is_crouching and not jumped_from_slide

	if crouched_jump or (not jumped_from_slide and is_on_floor() and wants_crouch or crouch_raycast.is_colliding() or _low_overhead()):
		# should we be sliding?
		if CAN_SLIDE and is_sprinting and input_dir != Vector2.ZERO and is_on_floor():
			sliding_timer.start()
			slide_vector = input_dir
		elif !wants_sprint:
			sliding_timer.stop()

		# are we sliding or slide-jumping? if so, don't adjust our speed
		if not jumped_from_slide and sliding_timer.is_stopped():
			current_speed = lerp(current_speed, CROUCHING_SPEED, delta * LERP_SPEED)

		head.position.y = lerp(head.position.y, CROUCHING_DEPTH, delta * LERP_SPEED)
		carryable_position.position.y = lerp(carryable_position.position.y, initial_carryable_height-.8, delta * LERP_SPEED)
		standing_collision_shape.disabled = true
		crouching_collision_shape.disabled = false
		wiggle_current_intensity = WIGGLE_ON_CROUCHING_INTENSITY
		wiggle_index += WIGGLE_ON_CROUCHING_SPEED * delta
		is_walking = false
		is_sprinting = false
		is_crouching = true
	else:
		head.position.y = lerp(head.position.y, 0.0, delta * LERP_SPEED)
		carryable_position.position.y = lerp(carryable_position.position.y, initial_carryable_height, delta * LERP_SPEED)
		if head.position.y < CROUCHING_DEPTH/4:
			# still transitioning from state
			crouching_collision_shape.disabled = false
			standing_collision_shape.disabled = true
		else:
			standing_collision_shape.disabled = false
			crouching_collision_shape.disabled = true
		sliding_timer.stop()
		# Prevent sprinting if player is out of stamina.
		if wants_sprint and (!stamina_attribute or stamina_attribute.value_current > 0):
			if !Input.is_action_pressed("jump") and CAN_BUNNYHOP:
				bunny_hop_speed = SPRINTING_SPEED
				current_speed = lerp(current_speed, bunny_hop_speed, delta * LERP_SPEED)
			elif !Input.is_action_pressed("jump") and !CAN_BUNNYHOP:
				current_speed = lerp(current_speed, SPRINTING_SPEED, delta * LERP_SPEED)
			wiggle_current_intensity = WIGGLE_ON_SPRINTING_INTENSITY
			wiggle_index += WIGGLE_ON_SPRINTING_SPEED * delta
			is_walking = false
			is_sprinting = true
			is_crouching = false
		else:
			current_speed = lerp(current_speed, WALKING_SPEED, delta * LERP_SPEED)
			wiggle_current_intensity = WIGGLE_ON_WALKING_INTENSITY
			wiggle_index += WIGGLE_ON_WALKING_SPEED * delta
			is_walking = true
			is_sprinting = false
			is_crouching = false

	if (CAN_FREE_LOOK and Input.is_action_pressed("free_look")) or !sliding_timer.is_stopped() and !is_movement_paused:
		is_free_looking = true
		if sliding_timer.is_stopped():
			eyes.rotation.z = -deg_to_rad(
				neck.rotation.y * FREE_LOOK_TILT_AMOUNT
			)
		else:
			eyes.rotation.z = lerp(
				eyes.rotation.z,
				deg_to_rad(4.0),
				delta * LERP_SPEED
			)
	else:
		is_free_looking = false
		if neck.rotation.y != 0.0:   # WP-196: re-setting an unchanged rotation every step let rounding shrink the body
			rotation.y += neck.rotation.y
			neck.rotation.y = 0
		eyes.rotation.z = lerp(
			eyes.rotation.z,
			0.0,
			delta*LERP_SPEED
		)


	### STAIR FLOOR SNAP
		#jumping and gravity
	if is_on_floor():
		snap = -get_floor_normal()
		gravity_vec = Vector3.ZERO
	else:
		snap = Vector3.DOWN
		gravity_vec = Vector3.DOWN * gravity * delta
	###

	# Landing: detected on the transition from air to floor, independent of movement input.
	if is_on_floor() and !_was_on_floor:
		_on_landed()

	if not is_on_floor():
		pass
	elif sliding_timer.is_stopped() and input_dir != Vector2.ZERO:
		wiggle_vector.y = sin(wiggle_index)
		wiggle_vector.x = sin(wiggle_index / 2) + 0.5
		eyes.position.y = lerp(
			eyes.position.y,
			(wiggle_vector.y - 1.0) * (wiggle_current_intensity / 2.0),   # WP-196: a dip, never above the resting eye (the head's top is 5 cm over it)
			delta * LERP_SPEED
		)
		eyes.position.x = lerp(
			eyes.position.x,
			wiggle_vector.x * wiggle_current_intensity,
			delta * LERP_SPEED
		)
	else:
		snap = -get_floor_normal()
		eyes.position.y = lerp(eyes.position.y, 0.0, delta * LERP_SPEED)
		eyes.position.x = lerp(eyes.position.x, 0.0, delta * LERP_SPEED)

	if wants_jump and is_on_floor() and jump_timer.is_stopped():
		jump_timer.start() # prevent spam
		var doesnt_need_stamina = not stamina_attribute or stamina_attribute.value_current >= stamina_attribute.jump_exhaustion
		var crouch_jump = not is_crouching or CAN_CROUCH_JUMP

		var jump_vel = CROUCH_JUMP_VELOCITY if is_crouching else JUMP_VELOCITY

		if doesnt_need_stamina and crouch_jump:
			# If Stamina Component is used, this checks if there's enough stamina to jump and denies it if not.
			if stamina_attribute:
				decrease_attribute("stamina",stamina_attribute.jump_exhaustion)
			snap = Vector3.ZERO
			is_falling = true

			animationPlayer.play("jump")
			if jump_sound:
				Audio.play_sound(jump_sound)
			if !sliding_timer.is_stopped():
				# if we're doing a slide jump, use our standard JUMP_VELOCITY
				velocity.y = JUMP_VELOCITY * SLIDE_JUMP_MOD
				jumped_from_slide = true
				sliding_timer.stop()
			else:
				velocity.y = jump_vel

			if platform_on_leave != PLATFORM_ON_LEAVE_DO_NOTHING:
				var platform_velocity = get_platform_velocity()
				# TODO: Make PLATFORM_ON_LEAVE_ADD_VELOCITY work... somehow.
				# Velocity X and Z gets overridden later, so you immediately lose the velocity
				if PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY:
					platform_velocity.x = 0
					platform_velocity.z = 0
				velocity += platform_velocity

			if is_sprinting and CAN_BUNNYHOP:
				bunny_hop_speed += BUNNY_HOP_ACCELERATION
			# NOTE: COGITO doubled SPRINTING_SPEED here when bunnyhop was disabled (unbounded growth). Removed.

			if is_crouching:
				#temporarily switch colliders to process jump correctly
				standing_collision_shape.disabled = false
				crouching_collision_shape.disabled = true
			jumped.emit()
		elif not doesnt_need_stamina:
			print("Not enough stamina to jump.")

	if sliding_timer.is_stopped():
		if is_on_floor():
			direction = lerp(
				direction,
				(get_move_basis() * Vector3(input_dir.x, 0, input_dir.y)).normalized(),
				delta * LERP_SPEED
			)
		elif input_dir != Vector2.ZERO:
			direction = lerp(
				direction,
				(get_move_basis() * Vector3(input_dir.x, 0, input_dir.y)).normalized(),
				delta * AIR_LERP_SPEED
			)
	else:
		direction = (get_move_basis() * Vector3(slide_vector.x, 0.0, slide_vector.y)).normalized()
		current_speed = (sliding_timer.time_left / sliding_timer.wait_time + 0.5) * SLIDING_SPEED

	current_speed = clamp(current_speed, SPEED_CLAMP_MIN, SPEED_CLAMP_MAX)

	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	last_velocity = velocity


	# STAIR HANDLING
	is_step = false
	# EFT (WP-240): in a moving lift the floor the physics server shows is a step behind; taken for a stair, it drew him down and sent his eyes up through the roof.
	var carried := Engine.get_physics_frames() - carried_frame <= 2

	if gravity_vec.y >= 0 and !carried:
		for i in range(STEP_CHECK_COUNT):
			var step_height: Vector3 = STEP_HEIGHT_DEFAULT - i * step_check_height
			var transform3d: Transform3D = global_transform
			var motion: Vector3 = step_height

			var is_player_collided: bool = test_motion(transform3d, motion)

			if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).y < 0:
				continue

			if not is_player_collided:
				transform3d.origin += step_height
				motion = velocity * delta
				is_player_collided = test_motion(transform3d, motion)
				if not is_player_collided:
					transform3d.origin += motion
					motion = -step_height
					is_player_collided = test_motion(transform3d, motion)
					if is_player_collided:
						if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).angle_to(Vector3.UP) <= deg_to_rad(STEP_MAX_SLOPE_DEGREE):
							head_offset = -test_motion_result.get_remainder()
							is_step = true
							global_transform.origin += -test_motion_result.get_remainder()
							break
				else:
					var wall_collision_normal: Vector3 = test_motion_result.get_collision_normal(0)

					transform3d.origin += test_motion_result.get_collision_normal(0) * WALL_MARGIN
					motion = (velocity * delta).slide(wall_collision_normal)
					is_player_collided = test_motion(transform3d, motion)
					if not is_player_collided:
						transform3d.origin += motion
						motion = -step_height
						is_player_collided = test_motion(transform3d, motion)
						if is_player_collided:
							if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).angle_to(Vector3.UP) <= deg_to_rad(STEP_MAX_SLOPE_DEGREE):
								head_offset = -test_motion_result.get_remainder()
								is_step = true
								global_transform.origin += -test_motion_result.get_remainder()
								break
			else:
				var wall_collision_normal: Vector3 = test_motion_result.get_collision_normal(0)
				transform3d.origin += test_motion_result.get_collision_normal(0) * WALL_MARGIN
				motion = step_height
				is_player_collided = test_motion(transform3d, motion)
				if not is_player_collided:
					transform3d.origin += step_height
					motion = (velocity * delta).slide(wall_collision_normal)
					is_player_collided = test_motion(transform3d, motion)
					if not is_player_collided:
						transform3d.origin += motion
						motion = -step_height
						is_player_collided = test_motion(transform3d, motion)
						if is_player_collided:
							if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).angle_to(Vector3.UP) <= deg_to_rad(STEP_MAX_SLOPE_DEGREE):
								head_offset = -test_motion_result.get_remainder()
								is_step = true
								global_transform.origin += -test_motion_result.get_remainder()
								break


	if not is_step and is_on_floor() and !carried:
		var step_height: Vector3 = STEP_HEIGHT_DEFAULT
		var transform3d: Transform3D = global_transform
		var motion: Vector3 = velocity * delta
		var is_player_collided: bool = test_motion(transform3d, motion)

		if not is_player_collided:
			transform3d.origin += motion
			motion = -step_height
			is_player_collided = test_motion(transform3d, motion)
			if is_player_collided:
				if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).angle_to(Vector3.UP) <= deg_to_rad(STEP_MAX_SLOPE_DEGREE):
					head_offset = test_motion_result.get_travel()
					is_step = true
					global_transform.origin += test_motion_result.get_travel()
			else:
				is_falling = true
		else:
			if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).y == 0:
				var wall_collision_normal: Vector3 = test_motion_result.get_collision_normal(0)
				transform3d.origin += test_motion_result.get_collision_normal(0) * WALL_MARGIN
				motion = (velocity * delta).slide(wall_collision_normal)
				is_player_collided = test_motion(transform3d, motion)
				if not is_player_collided:
					transform3d.origin += motion
					motion = -step_height
					is_player_collided = test_motion(transform3d, motion)
					if is_player_collided:
						if test_motion_result.get_collision_count() > 0 and test_motion_result.get_collision_normal(0).angle_to(Vector3.UP) <= deg_to_rad(STEP_MAX_SLOPE_DEGREE):
							head_offset = test_motion_result.get_travel()
							is_step = true
							global_transform.origin += test_motion_result.get_travel()
					else:
						is_falling = true


	if is_step and !is_falling:
		head.position.y -= head_offset.y   # WP-196: the height only: the sideways part (a wall's push) added up for good
		head.position.y = lerp(head.position.y, 0.0, delta * step_height_camera_lerp)
	else:
		head_offset = head_offset.lerp(Vector3.ZERO, delta * LERP_SPEED)
		head.position.y = lerp(head.position.y, 0.0, delta * step_height_camera_lerp)

	velocity += gravity_vec
	if _push != Vector3.ZERO:   # external shove (knockback, blasts): decays over a fraction of a second
		velocity.x += _push.x
		velocity.z += _push.z
		if _push.y > 0.0:
			velocity.y = maxf(velocity.y, _push.y)
			_push.y = 0.0
		_push = _push.move_toward(Vector3.ZERO, PUSH_DECAY * delta)

	if is_falling:
		snap = Vector3.ZERO

	_was_on_floor = is_on_floor()
	var height := global_position.y
	move_and_slide()
	if carried:
		global_position.y = height      # (the same stale floor would hold him down)

	_process_footsteps()
	_update_movement_state()


## Called once when the player touches the ground after being airborne.
func _on_landed() -> void:
	var fall_speed : float = -last_velocity.y
	if last_velocity.y <= -7.5:
		head.position.y = lerp(head.position.y, CROUCHING_DEPTH, get_physics_process_delta_time() * LERP_SPEED)
		standing_collision_shape.disabled = false
		crouching_collision_shape.disabled = true
		animationPlayer.play("roll")
	elif last_velocity.y <= -5.0:
		animationPlayer.play("landing")

	# Taking fall damage
	if fall_damage > 0 and last_velocity.y <= fall_damage_threshold:
		take_fall_damage(fall_damage)
	landed.emit(fall_speed)


# FOOTSTEP SOUNDS SYSTEM = CHECK IF ON GROUND AND MOVING
func _process_footsteps() -> void:
	if not (is_on_floor() and velocity.length() >= 0.2):
		return
	if not sliding_timer.is_stopped():
		return # No slide sound yet.
	if footstep_timer.time_left > 0:
		return
	#dynamic volume for footsteps
	if is_walking:
		footstep_player.volume_db = walk_volume_db
	elif is_crouching:
		footstep_player.volume_db = crouch_volume_db
	elif is_sprinting:
		footstep_player.volume_db = sprint_volume_db
	footstep_surface_detector.play_footstep()
	footstep.emit()
	if velocity.length() >= FOOTSTEP_FAST_SPEED:
		footstep_timer.start(FOOTSTEP_INTERVAL_FAST)
	else:
		footstep_timer.start(FOOTSTEP_INTERVAL_SLOW)

func _on_sliding_timer_timeout():
	is_free_looking = false

func _on_animation_player_animation_finished(anim_name):
	stand_after_roll = anim_name == 'roll' and !is_crouching


## Shoves the player (knockback from a heavy hit, a blast): [param v] in m/s, added on top of movement
## and decaying over a fraction of a second; an upward part lifts the player off the ground.
func push(v: Vector3) -> void:
	_push += v
