@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name EnvironmentZone
extends Area3D
## Blends the world's [EnvironmentController] to [member preset] while the player is inside.

@export var preset : EnvironmentPreset
## Empty = first node in the "environment_controller" group.
@export var controller : EnvironmentController


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _get_controller() -> EnvironmentController:
	if controller == null:
		controller = get_tree().get_first_node_in_group(&"environment_controller") as EnvironmentController
	return controller


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player") and _get_controller() and preset:
		controller.push_preset(preset)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player") and _get_controller() and preset:
		controller.pop_preset(preset)
