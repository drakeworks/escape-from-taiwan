class_name InfectedSearchState
extends InfectedState
## Lost the target: walks to points around the last known position for search_time, then returns home.

var _time := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = settings().search_time
	_next_point()


func _next_point() -> void:
	var inf := infected()
	var per := perception()
	inf.move_to(inf.get_random_reachable_point(per.last_known_position, settings().search_radius))


func physics_update(delta: float) -> void:
	_time -= delta
	if _time <= 0.0:
		transition_to(&"Return")
		return
	if infected().has_arrived():
		_next_point()
