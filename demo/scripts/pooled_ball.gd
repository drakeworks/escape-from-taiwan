extends RigidBody3D
## Demo: a pooled physics ball that returns itself to its ObjectPool after a few seconds.

@export var lifetime : float = 6.0
var _time_left : float


func _on_pool_acquire() -> void:
	_time_left = lifetime
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		set_physics_process(false)
		ObjectPool.release_node(self)
