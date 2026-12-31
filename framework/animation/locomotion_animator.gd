@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name LocomotionAnimator
extends Node
## Animation foundation: maps a moving body's speed (and, for players, movement state) to animations.
##
## Works with whatever the model provides:
## [br]- an AnimationTree: writes the normalised speed (0 idle … 1 walk … 2 run) to [member blend_parameter];
## [br]- an AnimationPlayer: plays [member idle_animation] / [member walk_animation] / [member run_animation];
## [br]- neither (placeholder geometry): procedurally bobs [member bob_target] so motion is still readable.

## Body to read velocity from. Defaults to the parent.
@export var body : CharacterBody3D
@export var walk_speed : float = 2.0
@export var run_speed : float = 4.5

@export_group("AnimationTree")
@export var animation_tree : AnimationTree
@export var blend_parameter : String = "parameters/locomotion/blend_position"

@export_group("AnimationPlayer")
@export var animation_player : AnimationPlayer
@export var idle_animation : StringName = &"idle"
@export var walk_animation : StringName = &"walk"
@export var run_animation : StringName = &"run"
@export var air_animation : StringName = &""
@export var blend_time : float = 0.2

@export_group("Procedural bob (placeholders)")
@export var bob_target : Node3D
@export var bob_height : float = 0.06
@export var bob_frequency : float = 2.2

## 0 idle, 1 walking, 2 running (continuous).
var locomotion_blend : float = 0.0
## Optional: speed (m/s) -> blend (0 idle, 1 walk, 2 run), for a model that knows its own gait. Without it the blend follows the speed in straight lines.
var blend_from_speed : Callable
var _bob_phase : float = 0.0
var _bob_origin : Vector3


func _ready() -> void:
	if body == null:
		body = get_parent() as CharacterBody3D
	if bob_target:
		_bob_origin = bob_target.position


func _physics_process(delta: float) -> void:
	if body == null:
		return
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	if blend_from_speed.is_valid():
		locomotion_blend = blend_from_speed.call(speed)
	elif speed <= walk_speed:
		locomotion_blend = speed / maxf(walk_speed, 0.01)
	else:
		locomotion_blend = 1.0 + clampf((speed - walk_speed) / maxf(run_speed - walk_speed, 0.01), 0.0, 1.0)

	if animation_tree:
		animation_tree.set(blend_parameter, locomotion_blend)
	elif animation_player:
		_update_player()

	if bob_target:
		if speed > 0.1 and body.is_on_floor():
			_bob_phase += delta * bob_frequency * TAU * clampf(speed / maxf(walk_speed, 0.01), 0.5, 2.0)
			bob_target.position = _bob_origin + Vector3(0, absf(sin(_bob_phase)) * bob_height, 0)
		else:
			bob_target.position = bob_target.position.lerp(_bob_origin, clampf(delta * 10.0, 0.0, 1.0))


func _update_player() -> void:
	var anim : StringName
	if !body.is_on_floor() and air_animation != &"":
		anim = air_animation
	elif locomotion_blend < 0.1:
		anim = idle_animation
	elif locomotion_blend < 1.5:
		anim = walk_animation
	else:
		anim = run_animation
	if animation_player.has_animation(anim) and animation_player.current_animation != anim:
		animation_player.play(anim, blend_time)
