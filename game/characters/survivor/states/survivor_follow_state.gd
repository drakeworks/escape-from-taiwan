extends AIFollowState
## Survivor follows the player (WP-052): the framework follow, never giving up on the player, and with
## the threat check.

func enter(previous: StringName, data: Dictionary) -> void:
	super(previous, data)
	if follow_target == null:
		follow_target = (target as Survivor).player()


func physics_update(delta: float) -> void:
	if SurvivorThreat.check(target as Survivor, state_machine):
		return
	if !is_instance_valid(follow_target):
		follow_target = (target as Survivor).player()
		if follow_target == null:
			return
	var agent := target as AIAgent
	_repath -= delta
	if _repath > 0.0:
		return
	_repath = agent.settings.repath_interval
	var d := agent.global_position.distance_to(follow_target.global_position)
	if d <= agent.settings.follow_keep_distance:
		agent.stop()
	else:
		agent.move_to(follow_target.global_position, d > agent.settings.follow_keep_distance * 3.0)
