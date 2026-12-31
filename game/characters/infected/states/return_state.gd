class_name InfectedReturnState
extends InfectedState
## Walks back to the home position, then idles.

func enter(_previous: StringName, _data: Dictionary) -> void:
	var inf := infected()
	if inf.global_position.distance_to(inf.home_position) <= settings().arrive_distance + 0.5:
		transition_to.call_deferred(&"Idle")
		return
	inf.move_to(inf.home_position)


func physics_update(_delta: float) -> void:
	if infected().has_arrived():
		transition_to(&"Idle")
