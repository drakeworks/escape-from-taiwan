@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name PlayerMovementSettings
extends Resource
## Reusable movement preset for [PlayerController].
##
## Save as a .tres and assign it to [member PlayerController.movement_settings] to share one tuning between
## several player scenes, or to swap presets at runtime with [method apply_to]. Every value maps to the
## exported property of the same meaning on the controller (see [constant PROPERTY_MAP]).

@export_group("Speeds")
@export var walking_speed : float = 5.0
@export var sprinting_speed : float = 8.0
@export var crouching_speed : float = 3.0
@export var sliding_speed : float = 5.0
@export var speed_clamp_min : float = 3.0
@export var speed_clamp_max : float = 12.0
## How quickly the controller reaches the target speed/direction on the ground.
@export var ground_acceleration : float = 10.0
## How quickly the controller changes direction in the air.
@export var air_acceleration : float = 6.0

@export_group("Jumping")
@export var jump_velocity : float = 4.5
@export var crouch_jump_velocity : float = 3.0
@export var slide_jump_multiplier : float = 1.5
@export var can_crouch_jump : bool = true
@export var can_bunnyhop : bool = true
@export var bunnyhop_acceleration : float = 0.1

@export_group("Crouching")
@export var crouching_depth : float = -0.9

@export_group("Look")
@export var mouse_sensitivity : float = 0.25
@export var invert_y_axis : bool = false
@export var pitch_limit_deg : float = 90.0
@export var free_look_tilt : float = 5.0

@export_group("Feature toggles")
@export var can_jump : bool = true
@export var can_sprint : bool = true
@export var can_crouch : bool = true
@export var can_slide : bool = true
@export var can_free_look : bool = true
@export var can_use_ladders : bool = true

@export_group("Stairs and ladders")
@export var step_height : float = 0.5
@export var step_camera_smoothing : float = 2.5
@export var ladder_speed : float = 2.0
@export var ladder_sprint_speed : float = 3.3
@export var can_sprint_on_ladder : bool = false

@export_group("Headbob")
@export_enum("Minimal:1", "Average:3", "Full:7") var headbob : int = 3
@export var headbob_walk_intensity : float = 0.1
@export var headbob_sprint_intensity : float = 0.2
@export var headbob_crouch_intensity : float = 0.05

@export_group("Fall damage")
## 0 disables fall damage.
@export var fall_damage : int = 0
@export var fall_damage_threshold : float = -5.0

## Settings property -> PlayerController property.
const PROPERTY_MAP := {
	"walking_speed": "WALKING_SPEED",
	"sprinting_speed": "SPRINTING_SPEED",
	"crouching_speed": "CROUCHING_SPEED",
	"sliding_speed": "SLIDING_SPEED",
	"speed_clamp_min": "SPEED_CLAMP_MIN",
	"speed_clamp_max": "SPEED_CLAMP_MAX",
	"ground_acceleration": "LERP_SPEED",
	"air_acceleration": "AIR_LERP_SPEED",
	"jump_velocity": "JUMP_VELOCITY",
	"crouch_jump_velocity": "CROUCH_JUMP_VELOCITY",
	"slide_jump_multiplier": "SLIDE_JUMP_MOD",
	"can_crouch_jump": "CAN_CROUCH_JUMP",
	"can_bunnyhop": "CAN_BUNNYHOP",
	"bunnyhop_acceleration": "BUNNY_HOP_ACCELERATION",
	"crouching_depth": "CROUCHING_DEPTH",
	"mouse_sensitivity": "MOUSE_SENS",
	"invert_y_axis": "INVERT_Y_AXIS",
	"pitch_limit_deg": "PITCH_LIMIT_DEG",
	"free_look_tilt": "FREE_LOOK_TILT_AMOUNT",
	"can_jump": "CAN_JUMP",
	"can_sprint": "CAN_SPRINT",
	"can_crouch": "CAN_CROUCH",
	"can_slide": "CAN_SLIDE",
	"can_free_look": "CAN_FREE_LOOK",
	"can_use_ladders": "CAN_USE_LADDERS",
	"step_camera_smoothing": "step_height_camera_lerp",
	"ladder_speed": "LADDER_SPEED",
	"ladder_sprint_speed": "LADDER_SPRINT_SPEED",
	"can_sprint_on_ladder": "CAN_SPRINT_ON_LADDER",
	"headbob": "HEADBOBBLE",
	"headbob_walk_intensity": "WIGGLE_ON_WALKING_INTENSITY",
	"headbob_sprint_intensity": "WIGGLE_ON_SPRINTING_INTENSITY",
	"headbob_crouch_intensity": "WIGGLE_ON_CROUCHING_INTENSITY",
	"fall_damage": "fall_damage",
	"fall_damage_threshold": "fall_damage_threshold",
}


## Copies every value onto [param player]. Safe to call at runtime (e.g. to switch presets).
func apply_to(player: Node) -> void:
	for key in PROPERTY_MAP:
		player.set(PROPERTY_MAP[key], get(key))
	player.set("STEP_HEIGHT_DEFAULT", Vector3(0, step_height, 0))
	player.set("step_check_height", Vector3(0, step_height, 0) / PlayerController.STEP_CHECK_COUNT)
	# Headbob speeds are derived from the headbob level.
	player.set("WIGGLE_ON_WALKING_SPEED", headbob * 2.0)
	player.set("WIGGLE_ON_SPRINTING_SPEED", headbob * 3.0)
	player.set("WIGGLE_ON_CROUCHING_SPEED", headbob * 1.5)
