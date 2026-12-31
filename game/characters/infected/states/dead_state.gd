class_name InfectedDeadState
extends InfectedState
## Dead: nothing happens until the infected is re-acquired from its pool.

func enter(_previous: StringName, _data: Dictionary) -> void:
	infected().stop()
