class_name InfectedInvestigateState
extends InfectedState
## Walks to the perceived disturbance (a noise's investigate target, or the last known position), looks
## around for a while, then returns home. New noises re-target it; being alerted is handled by Infected.

var point := Vector3.ZERO
var _linger := 0.0
var _arrived := false
var _look_dir := 0.0


func enter(_previous: StringName, data: Dictionary) -> void:
	var per := perception()
	point = data.get("point", per.investigate_target if per.has_investigate else per.last_known_position)
	_arrived = false
	_linger = settings().investigate_linger
	infected().move_to(point)


func retarget(p: Vector3) -> void:
	point = p
	_arrived = false
	_linger = settings().investigate_linger
	infected().move_to(point)


func physics_update(delta: float) -> void:
	var inf := infected()
	if !_arrived:
		if inf.has_arrived():
			_arrived = true
			inf.stop()
			_look_dir = randf_range(-PI, PI)
		return
	# Look around.
	var n : Node3D = inf.facing_node if inf.facing_node else inf
	n.rotation.y = rotate_toward(n.rotation.y, _look_dir, deg_to_rad(settings().turn_speed_deg) * 0.5 * delta)
	if absf(angle_difference(n.rotation.y, _look_dir)) < 0.05:
		_look_dir = randf_range(-PI, PI)
	_linger -= delta
	if _linger <= 0.0:
		transition_to(&"Return")
