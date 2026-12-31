extends MissionObjective
class_name ReturnToSafehouseObjective
## Enter a safe zone (WP-039): any, or the one named [member zone_name]. In a sequential mission it is
## done at once if the player is already inside when it becomes active.

@export var zone_name := ""


func _init() -> void:
	kind = Kind.MANUAL


func create_watcher(mm: Node, mission_id: StringName) -> RefCounted:
	return _Watcher.new(mm, mission_id, self)


class _Watcher extends ObjectiveWatcher:
	func start(late: bool) -> void:
		var zn := (objective as ReturnToSafehouseObjective).zone_name
		on_event(&"safe_zone_entered", StringName(zn), func(_a, _d): set_progress(1))
		var p : Node = mm.player()
		if late and p and SafeZone.player_is_safe(p):
			set_progress(1)
