extends MissionObjective
class_name KillInfectedObjective
## Kill [member goal] infected (WP-039); only the player's kills count. With [member area_id] only kills
## inside that ObjectiveArea count.

@export var area_id : StringName


func _init() -> void:
	kind = Kind.MANUAL


func marker_key() -> StringName:
	return marker_id if marker_id != &"" else area_id


func create_watcher(mm: Node, mission_id: StringName) -> RefCounted:
	return _Watcher.new(mm, mission_id, self)


class _Watcher extends ObjectiveWatcher:
	func start(_late: bool) -> void:
		on_event(&"infected_killed", &"", _on_kill)

	func _on_kill(amount: int, data: Dictionary) -> void:
		if !bool(data.get("by_player", false)):
			return
		var aid := (objective as KillInfectedObjective).area_id
		if aid != &"":
			var area := ObjectiveArea.find(mm.get_tree(), aid)
			if area == null or !area.contains(data.get("position", Vector3.INF)):
				return
		add_progress(amount)
