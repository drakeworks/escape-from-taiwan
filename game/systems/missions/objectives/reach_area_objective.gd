extends MissionObjective
class_name ReachAreaObjective
## Enter the ObjectiveArea with [member area_id] (WP-039).

@export var area_id : StringName


func _init() -> void:
	kind = Kind.MANUAL


func marker_key() -> StringName:
	return marker_id if marker_id != &"" else area_id


func create_watcher(mm: Node, mission_id: StringName) -> RefCounted:
	return _Watcher.new(mm, mission_id, self)


class _Watcher extends ObjectiveWatcher:
	func start(_late: bool) -> void:
		var o := objective as ReachAreaObjective
		on_event(&"area_entered", o.area_id, func(_a, _d): set_progress(1))
		var area := ObjectiveArea.find(mm.get_tree(), o.area_id)
		var p : Node = mm.player()
		if area and p is Node3D and area.contains((p as Node3D).global_position):
			set_progress(1)   # already standing in it
