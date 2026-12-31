extends Node3D
## Demo: spawns pooled physics balls when interacted with (wired to a Cogito button's
## objects_call_interact). Shows ObjectPool usage; not part of the framework.

@export var pool : ObjectPool
@export var launch_impulse : float = 3.0
@export var balls_per_press : int = 5


func interact(_interactor = null) -> void:
	for i in balls_per_press:
		var offset := Vector3(randf_range(-0.3, 0.3), i * 0.35, randf_range(-0.3, 0.3))
		var ball := pool.acquire(get_tree().current_scene, Transform3D(Basis.IDENTITY, global_position + offset))
		if ball is RigidBody3D:
			ball.apply_central_impulse(Vector3(randf_range(-1, 1), 1.0, randf_range(-1, 1)).normalized() * launch_impulse)
