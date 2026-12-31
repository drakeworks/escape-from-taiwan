class_name InfectedState
extends State
## Base for infected behaviour states (WP-023, D-045): typed access to the infected, its settings and
## its perception.

func infected() -> Infected:
	return target as Infected


func settings() -> InfectedSettings:
	return (target as Infected).infected_settings()


func perception() -> Perception:
	return (target as Infected).perception


## Turns the model toward [param point] (no movement).
func face(point: Vector3, delta: float) -> void:
	var inf := infected()
	var to := point - inf.global_position
	to.y = 0.0
	if to.length() < 0.05:
		return
	var n : Node3D = inf.facing_node if inf.facing_node else inf
	n.rotation.y = rotate_toward(n.rotation.y, atan2(-to.x, -to.z), deg_to_rad(settings().turn_speed_deg) * delta)
