class_name AIIdleState
extends State
## Stands still for a random time from the agent's [AIBehaviourSettings], then transitions to
## [member next_state] (if set). Also checks for a follow target when the settings enable it.

@export var next_state : StringName = &"Wander"
@export var follow_state : StringName = &"Follow"

var _time_left : float


func enter(_previous: StringName, _data: Dictionary) -> void:
	var agent := target as AIAgent
	agent.stop()
	_time_left = randf_range(agent.settings.idle_time_min, agent.settings.idle_time_max)


func physics_update(delta: float) -> void:
	var agent := target as AIAgent
	if AIFollowState.find_follow_target(agent) and state_machine.states.has(follow_state):
		transition_to(follow_state)
		return
	_time_left -= delta
	if _time_left <= 0.0 and next_state != &"" and state_machine.states.has(next_state):
		transition_to(next_state)
