class_name PlayerNoise
extends Node
## The player's noises (WP-017): footsteps by movement state, jumps and landings. Child "Noise" of the
## EFT player; driven by the player's signals (footstep, jumped, landed), no per-frame work.

## Footstep radius (m) by movement state.
@export var footstep_radius := {&"crouch": 2.0, &"walk": 6.0, &"idle": 4.0, &"sprint": 14.0, &"slide": 10.0}
@export var jump_radius := 5.0
## Landing radius = base + per m/s of fall speed, capped.
@export var landing_base := 4.0
@export var landing_per_speed := 1.2
@export var landing_max := 18.0

var player : PlayerController


func _ready() -> void:
	player = get_parent() as PlayerController
	if player == null:
		return
	player.footstep.connect(_on_footstep)
	player.jumped.connect(_on_jumped)
	player.landed.connect(_on_landed)


func footstep_radius_for(state: StringName) -> float:
	return float(footstep_radius.get(state, footstep_radius[&"walk"]))


## The gait of the step being taken (the movement state is updated after footsteps in a frame, so
## the player's flags are read directly).
func current_gait() -> StringName:
	if player.is_crouching:
		return &"crouch"
	if player.is_sprinting:
		return &"sprint"
	if !player.sliding_timer.is_stopped():
		return &"slide"
	return &"walk"


func _on_footstep() -> void:
	var r := footstep_radius_for(current_gait())
	NoiseSystem.emit_noise(player.global_position, r, clampf(r / 14.0, 0.05, 1.0), NoiseEvent.Type.FOOTSTEP, player)


func _on_jumped() -> void:
	NoiseSystem.emit_noise(player.global_position, jump_radius, 0.3, NoiseEvent.Type.JUMP, player)


func _on_landed(fall_speed: float) -> void:
	if fall_speed < 3.0:
		return
	var r := minf(landing_base + fall_speed * landing_per_speed, landing_max)
	NoiseSystem.emit_noise(player.global_position, r, clampf(r / landing_max, 0.1, 1.0), NoiseEvent.Type.LANDING, player)
