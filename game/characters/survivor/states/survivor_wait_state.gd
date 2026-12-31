extends State
## Survivor holds position (WP-052). Looks for threats: fights an infected that comes close, flees when hurt.

func enter(_previous: StringName, _data: Dictionary) -> void:
	(target as AIAgent).stop()


func physics_update(_delta: float) -> void:
	SurvivorThreat.check(target as Survivor, state_machine)
