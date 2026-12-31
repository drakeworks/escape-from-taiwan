@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name DistanceActivator
extends Node
## Visibility/activity management for open worlds: puts its [member target] to sleep (processing
## disabled, optionally hidden) when the player is further than [member active_distance], and wakes it
## when the player returns. Checks run on a timer, so thousands of sleeping objects cost almost nothing.
## For "only when on screen" use Godot's VisibleOnScreenEnabler3D instead.

signal activated()
signal deactivated()

## Node to sleep/wake. Defaults to the parent.
@export var target : Node
@export var active_distance : float = 60.0
## Extra distance before sleeping again, to avoid flickering at the boundary.
@export var hysteresis : float = 5.0
@export var hide_when_inactive : bool = false
@export var check_interval : float = 0.5

var is_active : bool = true
var _timer : float = 0.0
var _original_mode : ProcessMode


func _ready() -> void:
	if target == null:
		target = get_parent()
	_original_mode = target.process_mode
	# Keep this node running while the target sleeps.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_timer = randf() * check_interval # spread checks across frames


func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = check_interval
	var player := get_tree().get_first_node_in_group("Player") as Node3D
	var t3d := target as Node3D
	if player == null or t3d == null or get_tree().paused:
		return
	var d := player.global_position.distance_to(t3d.global_position)
	if is_active and d > active_distance + hysteresis:
		set_active(false)
	elif !is_active and d <= active_distance:
		set_active(true)


func set_active(value: bool) -> void:
	if value == is_active:
		return
	is_active = value
	target.process_mode = _original_mode if value else Node.PROCESS_MODE_DISABLED
	if hide_when_inactive and target is Node3D:
		(target as Node3D).visible = value
	if value:
		activated.emit()
	else:
		deactivated.emit()
