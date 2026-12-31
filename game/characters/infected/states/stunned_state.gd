class_name InfectedStunnedState
extends InfectedState
## Stands still after a heavy hit for stun_time, then resumes: chase if alerted, else investigate where
## the hit came from (data "point"), else return.

var _time := 0.0
var _point := Vector3.ZERO
var _has_point := false


func enter(_previous: StringName, data: Dictionary) -> void:
	_time = float(data.get("time", settings().stun_time))
	_has_point = data.has("point")
	_point = data.get("point", Vector3.ZERO)
	var inf := infected()
	inf.stop()
	# A stagger stops it dead (the agent would otherwise decelerate gradually).
	inf.velocity.x = 0.0
	inf.velocity.z = 0.0
	inf.current_speed = 0.0


func physics_update(delta: float) -> void:
	_time -= delta
	if _time > 0.0:
		return
	if perception().state == Perception.Alert.ALERTED:
		transition_to(&"Chase")
	elif _has_point:
		transition_to(&"Investigate", {"point": _point})
	else:
		transition_to(&"Return")
