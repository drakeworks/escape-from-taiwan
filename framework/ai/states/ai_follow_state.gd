class_name AIFollowState
extends State
## Follows a Node3D (passed as data["target"], or the nearest entity of the settings' follow_category
## within follow_start_distance), keeping follow_keep_distance. Returns to [member next_state] when the
## target is lost or further than follow_stop_distance. Generic: escorting, herding, chasing all build on it.

@export var next_state : StringName = &"Idle"

var follow_target : Node3D
var _repath : float


## Returns a follow target if the agent's settings allow auto-following and one is in range.
static func find_follow_target(agent: AIAgent) -> Node3D:
	var s := agent.settings
	if s.follow_start_distance <= 0.0:
		return null
	return EntityRegistry.get_nearest(s.follow_category, agent.global_position, s.follow_start_distance, agent)


func enter(_previous: StringName, data: Dictionary) -> void:
	follow_target = data.get("target", null)
	if follow_target == null:
		follow_target = find_follow_target(target as AIAgent)
	_repath = 0.0


func physics_update(delta: float) -> void:
	var agent := target as AIAgent
	if !is_instance_valid(follow_target):
		transition_to(next_state)
		return
	var d := agent.global_position.distance_to(follow_target.global_position)
	if d > agent.settings.follow_stop_distance:
		transition_to(next_state)
		return
	_repath -= delta
	if _repath > 0.0:
		return
	_repath = agent.settings.repath_interval
	if d <= agent.settings.follow_keep_distance:
		agent.stop()
	else:
		var run := d > agent.settings.follow_keep_distance * 3.0
		agent.move_to(follow_target.global_position, run)
