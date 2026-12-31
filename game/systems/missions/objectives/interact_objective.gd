extends MissionObjective
class_name InteractObjective
## Interact [member goal] times with objects carrying an ObjectiveTarget with [member target_id] (WP-039).

@export var target_id : StringName


func _init() -> void:
	kind = Kind.MANUAL


func marker_key() -> StringName:
	return marker_id if marker_id != &"" else target_id


func create_watcher(mm: Node, mission_id: StringName) -> RefCounted:
	return _Watcher.new(mm, mission_id, self)


class _Watcher extends ObjectiveWatcher:
	func start(_late: bool) -> void:
		on_event(&"interacted", (objective as InteractObjective).target_id, func(_a, _d): add_progress(1))
