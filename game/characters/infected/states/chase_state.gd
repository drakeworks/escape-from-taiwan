class_name InfectedChaseState
extends InfectedState
## Runs at the target: repaths every chase_repath_interval to the target while seen, else to the last
## known position. At attack range it hands over to Attack (WP-024). Gives up past the leash. Losing the
## target (perception drops from alerted) is handled by Infected (→ Search). If it makes no progress
## for blocked_time, emits Infected.path_blocked (door hook).

var _repath := 0.0
var _stuck := 0.0
var _last_pos := Vector3.ZERO


func enter(_previous: StringName, _data: Dictionary) -> void:
	# Chasers may path through closed breakable doors (DoorNavLink.BREAK_LAYER, WP-010).
	infected().nav_agent.navigation_layers = 1 | DoorNavLink.BREAK_LAYER
	_repath = 0.0
	_stuck = 0.0
	_last_pos = infected().global_position


func exit(_next: StringName) -> void:
	infected().nav_agent.navigation_layers = 1


func physics_update(delta: float) -> void:
	var inf := infected()
	var per := perception()
	var s := settings()
	if s.leash_distance > 0.0 and inf.global_position.distance_to(inf.home_position) > s.leash_distance:
		transition_to(&"Return")
		return
	var goal : Vector3 = per.target.global_position if per.can_see_target and per.target else per.last_known_position
	var flat := goal - inf.global_position
	flat.y = 0.0
	if per.can_see_target and flat.length() <= s.attack_range:
		inf.stop()
		# Hold at attack range instead of sliding into the target, then attack (WP-024).
		inf.velocity.x = 0.0
		inf.velocity.z = 0.0
		inf.current_speed = 0.0
		face(goal, delta)
		_stuck = 0.0
		if state_machine.states.has(&"Attack"):
			transition_to(&"Attack")
		return
	_repath -= delta
	if _repath <= 0.0:
		_repath = s.chase_repath_interval
		inf.move_to(goal + flock_offset(goal), true)
	# Door / obstacle hook.
	if inf.global_position.distance_to(_last_pos) < 0.05 * delta * 60.0 and inf.is_moving:
		_stuck += delta
		if _stuck >= s.blocked_time:
			_stuck = 0.0
			inf.path_blocked.emit(goal)
			if state_machine.current_state != self:
				return   # a handler moved it on (BreakDoor, WP-010): this update is over
	else:
		_stuck = 0.0
	_last_pos = inf.global_position
	if !per.can_see_target and inf.has_arrived():
		transition_to(&"Search")


## Group movement (WP-027): far from the target a chaser aims a little to one side (a stable per-body
## lane, so a group fans out) and away from infected close by; the offset fades out between 8 m and 4 m
## so the last stretch goes straight at the target.
func flock_offset(goal: Vector3) -> Vector3:
	var inf := infected()
	var s := settings()
	var to := goal - inf.global_position
	to.y = 0.0
	var dist := to.length()
	if dist < 4.0 or (s.flock_spread <= 0.0 and s.separation_radius <= 0.0):
		return Vector3.ZERO
	var fade := clampf((dist - 4.0) / 4.0, 0.0, 1.0)
	var side := Vector3(-to.z, 0.0, to.x) / dist
	var lane := (float(inf.get_instance_id() % 7) / 3.0 - 1.0) * s.flock_spread
	var away := Vector3.ZERO
	if s.separation_radius > 0.0:
		for other in EntityRegistry.get_entities(&"infected"):
			if other == inf or !(other is Node3D):
				continue
			var d := inf.global_position - (other as Node3D).global_position
			d.y = 0.0
			var l := d.length()
			if l > 0.001 and l < s.separation_radius:
				away += d / l * (s.separation_radius - l)
	return (side * lane + away) * fade
