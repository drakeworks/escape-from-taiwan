@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name ObjectPool
extends Node
## Reuses instances of one scene instead of instancing/freeing them repeatedly (projectiles, effects,
## debris, ambient props). Acquired nodes are re-parented to the requested parent; released nodes are
## hidden, have processing disabled and are parked under the pool.
##
## Pooled scenes may implement [code]_on_pool_acquire()[/code] and [code]_on_pool_release()[/code] to reset
## themselves. Release from anywhere with [code]ObjectPool.release_node(node)[/code].

signal exhausted()

@export var scene : PackedScene
## Instances created on ready.
@export var prewarm : int = 8
## Hard cap on instances (0 = unlimited). When reached, [method acquire] returns null.
@export var max_size : int = 64
## If set, [method acquire] recycles the oldest active instance instead of failing when the pool is full.
@export var recycle_oldest : bool = false

var _free : Array[Node] = []
var _active : Array[Node] = []

const META_POOL := &"_object_pool"


func _ready() -> void:
	for i in prewarm:
		_free.append(_create())


func _create() -> Node:
	var node := scene.instantiate()
	node.set_meta(META_POOL, self)
	_park(node)
	return node


func _park(node: Node) -> void:
	if node.get_parent():
		node.get_parent().remove_child(node)
	add_child(node)
	node.process_mode = Node.PROCESS_MODE_DISABLED
	if node is Node3D:
		(node as Node3D).visible = false
	if node is RigidBody3D:
		(node as RigidBody3D).freeze = true


## Returns an instance added under [param parent] (default: the current scene), or null if exhausted.
func acquire(parent: Node = null, transform: Transform3D = Transform3D.IDENTITY) -> Node:
	var node : Node = null
	if !_free.is_empty():
		node = _free.pop_back()
	elif max_size <= 0 or total_count() < max_size:
		node = _create()
	elif recycle_oldest and !_active.is_empty():
		node = _active.pop_front()
		_park(node)
	else:
		exhausted.emit()
		return null
	if parent == null:
		parent = get_tree().current_scene
	remove_child(node)
	parent.add_child(node)
	node.process_mode = Node.PROCESS_MODE_INHERIT
	if node is Node3D:
		(node as Node3D).global_transform = transform
		(node as Node3D).visible = true
	if node is RigidBody3D:
		var rb := node as RigidBody3D
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		rb.freeze = false
	_active.append(node)
	if node.has_method("_on_pool_acquire"):
		node._on_pool_acquire()
	return node


## Returns [param node] to this pool.
func release(node: Node) -> void:
	if node not in _active:
		return
	_active.erase(node)
	if node.has_method("_on_pool_release"):
		node._on_pool_release()
	# Deferred: release is often called from physics callbacks, where re-parenting bodies is not allowed.
	_finish_release.call_deferred(node)


func _finish_release(node: Node) -> void:
	if !is_instance_valid(node) or node in _active:
		return
	_park(node)
	_free.append(node)


## Releases a pooled node without knowing its pool. Frees nodes that were not pooled.
static func release_node(node: Node) -> void:
	if node.has_meta(META_POOL) and is_instance_valid(node.get_meta(META_POOL)):
		(node.get_meta(META_POOL) as ObjectPool).release(node)
	else:
		node.queue_free()


func active_count() -> int:
	return _active.size()


func free_count() -> int:
	return _free.size()


func total_count() -> int:
	return _active.size() + _free.size()
