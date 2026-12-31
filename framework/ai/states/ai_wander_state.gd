class_name AIWanderState
extends State
## Walks to a random reachable point within the settings' wander radius around the agent's home
## position, then returns to [member next_state]. Gives up after [member timeout] seconds.

@export var next_state : StringName = &"Idle"
@export var follow_state : StringName = &"Follow"
@export var timeout : float = 15.0

var _elapsed : float


func enter(_previous: StringName, _data: Dictionary) -> void:
	var agent := target as AIAgent
	_elapsed = 0.0
	if !agent.is_navigation_ready():
		transition_to.call_deferred(next_state)
		return
	agent.move_to(agent.get_random_reachable_point(agent.home_position, agent.settings.wander_radius))


func physics_update(delta: float) -> void:
	var agent := target as AIAgent
	if AIFollowState.find_follow_target(agent) and state_machine.states.has(follow_state):
		transition_to(follow_state)
		return
	_elapsed += delta
	if agent.has_arrived() or _elapsed > timeout:
		transition_to(next_state)
