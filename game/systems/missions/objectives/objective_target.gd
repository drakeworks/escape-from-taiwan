extends Node3D
class_name ObjectiveTarget
## Put under an interactable object (WP-039): when the player interacts with that object, the
## MissionManager reports "interacted" with [member target_id]. Also a marker for the HUD.

@export var target_id : StringName
## Marker height above this node.
@export var marker_offset := Vector3(0, 0.5, 0)


func _ready() -> void:
	add_to_group(ObjectiveArea.GROUP)


func marker_key() -> StringName:
	return target_id


func marker_position() -> Vector3:
	return global_position + marker_offset
