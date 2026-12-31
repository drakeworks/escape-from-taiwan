@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
extends Node3D
class_name CogitoDoor

signal object_state_updated(interaction_text:String)
signal door_state_changed(is_open:bool)

@onready var audio_stream_player_3d = $AudioStreamPlayer3D

@export_group("Audio")
@export var open_sound : AudioStream
@export var close_sound : AudioStream
## Sound that plays when attempting to open while locked.
@export var rattle_sound : AudioStream
@export var unlock_sound : AudioStream

@export_group("Door Parameters")
## Start state of the door (usually closed).
@export var is_open : bool = false
## Text that appears on the interaction prompt when locked.
@export var interaction_text_when_locked : String = "Unlock"
## Text that appears on the interaction prompt when closed.
@export var interaction_text_when_closed : String = "Open"
## Text that appears on the interaction prompt when open.
@export var interaction_text_when_open : String = "Close"
@export var is_locked : bool = false
## Item resource needed to unlock the door (e.g. an InventoryItemPD). Checked through
## PlayerInteractionComponent.try_use_required_item(), so it only works with an item module installed.
## Doors can also be unlocked from code or signals with unlock_door().
@export var key : Resource
## Hint that is displayed if the player attempts to open the door but doesn't have the key item.
@export var key_hint : String
## Other doors that should sync their state (locked, unlocked, open, closed) with this door. Useful for double-doors, etc.
@export var doors_to_sync_with : Array[NodePath]

## If higher than zero, the door will auto-close after this amount of time has passed.
@export var auto_close_time: float

## Use these if you don't have an animation.
@export_subgroup("Tween Parameters")
## Set this to true if you're making a sliding instead of a rotating door.
@export var is_sliding : bool
## Rotation axis to use. True = use Z axis. False = use Y axis:
@export var use_z_axis : bool = false
## Set this to true if the door should swing opposite the direction of the interactor
@export var bidirectional_swing : bool = false
## Rotation Y when the door is open. In degrees.
@export var open_rotation_deg : float = 0.0
## Rotation Y when the door is closed. In degrees.
@export var closed_rotation_deg : float = 0.0
## Local position of transform when closed
@export var closed_position : Vector3
## Local position of transform when open
@export var open_position : Vector3
## Speed in which the door moves between open and closed position. Usually around 0.1.
@export var door_speed : float = .1

@export_subgroup("Animation Parameters")
@export var is_animation_based : bool = false
@export var animation_player : NodePath
@export var opening_animation : String
@export var reverse_opening_anim_for_close : bool = true
@export var closing_animation : String
var anim_player : AnimationPlayer
var is_moving : bool = false
var target_rotation_rad : float 
var _swing_from := 0.0
var _swing_to := 0.0
var _swing_t := -1.0      # seconds into the swing, -1 at rest
var interaction_text
var close_timer : Timer #Used for auto-close

var interaction_nodes : Array[Node]

func _ready():
	add_to_group("interactable")
	add_to_group("save_object_state")
	interaction_nodes = find_children("", "InteractionComponent", true, false) # every attached interaction component, also those added at run time (owned=false: a store's shelves had none; WP-195)
	
	if is_animation_based:
		anim_player = get_node(animation_player)
	
	if use_z_axis:
		target_rotation_rad = rotation.z
	else:
		target_rotation_rad = rotation.y
	if is_open:
		interaction_text = interaction_text_when_open
	elif is_locked:
		interaction_text = interaction_text_when_locked
	else:
		interaction_text = interaction_text_when_closed
		
	object_state_updated.emit(interaction_text)


func interact(interactor: Node3D):
	if !is_locked:
		if !is_open:
			open_door(interactor)
			
			for nodepath in doors_to_sync_with:
				if nodepath != null:
					var object = get_node(nodepath)
					object.open_door()
		else:
			close_door(interactor)
			
			for nodepath in doors_to_sync_with:
				if nodepath != null:
					var object = get_node(nodepath)
					object.close_door()
	else:
		audio_stream_player_3d.stream = rattle_sound
		audio_stream_player_3d.play()
		
		check_for_key(interactor)


func _physics_process(delta):
	if !is_sliding:
		if is_moving:
			var now := rotation.z if use_z_axis else rotation.y
			if _swing_t < 0.0 or !is_equal_approx(_swing_to, target_rotation_rad):
				_swing_from = now
				_swing_to = target_rotation_rad
				_swing_t = 0.0
			_swing_t += delta
			# It gathers way, swings and comes to rest (it leapt from standing to its full speed in one step: WP-231). A quarter turn takes 0.6 s at the usual speed of 0.1.
			var takes := maxf(0.06 / maxf(door_speed, 0.01) * clampf(absf(wrapf(_swing_to - _swing_from, -PI, PI)) / (PI * 0.5), 0.35, 1.4), 0.02)
			var k := clampf(_swing_t / takes, 0.0, 1.0)
			var at := lerp_angle(_swing_from, _swing_to, 1.0 - pow(1.0 - smoothstep(0.0, 1.0, k), 1.25))
			if use_z_axis:
				rotation.z = at
			else:
				rotation.y = at
		else:
			_swing_t = -1.0
	
		if use_z_axis and abs(rotation.z - target_rotation_rad) <= 0.01: 
			is_moving = false
		if !use_z_axis and abs(rotation.y - target_rotation_rad) <= 0.01: 
			is_moving = false
	
	
## Asks the interactor for the key. Without an item module installed this always fails.
## Seconds between the key's unlock click and the door swinging open (WP-157).
const UNLOCK_TO_OPEN := 0.35
func check_for_key(interactor):
	if key != null and interactor.has_method("try_use_required_item") and interactor.try_use_required_item(key):
		unlock_door()

		for nodepath in doors_to_sync_with:
			if nodepath != null:
				var object = get_node(nodepath)
				object.unlock_door()
		# WP-157 (KI-024): the key opens it too, after the unlock's click (it took a second press). Not if it was
		# shut or locked again meanwhile.
		await get_tree().create_timer(UNLOCK_TO_OPEN).timeout
		if is_inside_tree() and !is_locked and !is_open:
			interact(interactor)
		return

	if key_hint != "":
		interactor.send_hint(null,key_hint) # Sends the key hint with the default hint icon.


func unlock_door():
	audio_stream_player_3d.stream = unlock_sound
	audio_stream_player_3d.play()
	is_locked = false
	interaction_text = interaction_text_when_closed	
	object_state_updated.emit(interaction_text)
	
	
func open_door(interactor: Node3D = null):
	audio_stream_player_3d.stream = open_sound
	audio_stream_player_3d.play()

	if is_animation_based:
		anim_player.play(opening_animation)
	elif !is_sliding:
		target_rotation_rad = deg_to_rad(open_rotation_deg)
		var swing_direction: int = 1

		if bidirectional_swing:
			var offset: Vector3 = interactor.global_transform.origin - global_transform.origin
			var offset_dot_product: float = offset.dot(global_transform.basis.x)
			swing_direction = -1 if offset_dot_product < 0 else 1

		target_rotation_rad = deg_to_rad(open_rotation_deg * swing_direction)
		is_moving = true
	else:
		var tween_door = get_tree().create_tween()
		tween_door.tween_property(self,"position", open_position, door_speed)
	
	is_open = true
	interaction_text = interaction_text_when_open
	object_state_updated.emit(interaction_text)
	door_state_changed.emit(true)
	# Only used if there's an auto close time set.
	if auto_close_time > 0:
		close_timer = Timer.new()
		add_child(close_timer)
		close_timer.wait_time = auto_close_time
		close_timer.one_shot = true
		close_timer.start()
		close_timer.timeout.connect(on_auto_close_time)
		
		
func on_auto_close_time():
	close_door(null)
	
	
func close_door(_interactor: Node3D = null):
	if close_timer: #If there's an auto_close_timer, destroy it.
		close_timer.queue_free()
	
	audio_stream_player_3d.stream = close_sound
	audio_stream_player_3d.play()
	
	if is_animation_based:
		if reverse_opening_anim_for_close:
			anim_player.play_backwards(opening_animation)
		else:
			anim_player.play(closing_animation)
	elif !is_sliding:
		target_rotation_rad = deg_to_rad(closed_rotation_deg)
		is_moving = true
	else:
		# Sliding door close
		var tween_door = get_tree().create_tween()
		tween_door.tween_property(self,"position", closed_position, door_speed)
	is_open = false
	interaction_text = interaction_text_when_closed
	object_state_updated.emit(interaction_text)
	door_state_changed.emit(false)
	
func set_state():
	if is_open:
		interaction_text = interaction_text_when_open
	else:
		interaction_text = interaction_text_when_closed
	if is_locked:
		interaction_text = interaction_text_when_locked
	object_state_updated.emit(interaction_text)
		
	
func save():
	var state_dict = {
		"node_path" : self.get_path(),
		"is_locked" : is_locked,
		"is_open" : is_open,
		"pos_x" : position.x,
		"pos_y" : position.y,
		"pos_z" : position.z,
		"rot_x" : rotation.x,
		"rot_y" : rotation.y,
		"rot_z" : rotation.z,
		
	}
	return state_dict
