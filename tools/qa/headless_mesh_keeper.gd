class_name HeadlessMeshKeeper
extends Node
## WP-178 (KI-041, D-241): keeps headless QA logs free of `Parameter "m" is null` (mesh_get_surface_count).
##
## Cause (found with a probe): Godot 4.2's headless (dummy) renderer keeps no dependencies between a mesh and
## the instances that draw it. A MeshInstance3D or CSG shape that holds the last reference to its mesh
## frees the mesh before its own render instance; freeing the instance then asks the freed mesh for its
## surface count, and the dummy storage prints the error. A real renderer clears the instance's mesh when
## the mesh goes, so rendered runs and the game print none. Every district or Taipei 101 node freed
## (unloading a region, rebuilding, the shader warm-up's quads) printed one.
##
## The fix is for headless QA runs only, so the game is unchanged: the test runner and the soak add this
## node, which holds a reference to each mesh a MeshInstance3D or CSG shape uses and lets go of it only
## after that node is gone (a sweep every [constant SWEEP_SECONDS]); before the process quits, it takes
## the meshes off the nodes still alive, so freeing them at exit asks nothing of a freed mesh.

const SWEEP_SECONDS := 1.0

## instance id -> [WeakRef to the node, the mesh it last used]
var held := {}
var released := 0
var _t := 0.0


static func active() -> bool:
	return DisplayServer.get_name() == "headless"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		_on_node_added(n)


func _on_node_added(n: Node) -> void:
	if n is MeshInstance3D:
		_hold(n, (n as MeshInstance3D).mesh)
		_refresh.call_deferred(n)   # builders often set the mesh just after adding the node
	elif n is CSGShape3D:
		_hold_csg.call_deferred(n)   # its mesh is built when it enters the tree


func _hold(n: Node, mesh: Mesh) -> void:
	var id := n.get_instance_id()
	if held.has(id):
		held[id][1] = mesh
	else:
		held[id] = [weakref(n), mesh]


func _refresh(n) -> void:
	if is_instance_valid(n) and (n as MeshInstance3D).mesh != null:
		_hold(n, (n as MeshInstance3D).mesh)


func _hold_csg(n: Node) -> void:
	if is_instance_valid(n):
		var meshes : Array = (n as CSGShape3D).get_meshes()
		_hold(n, meshes[1] if meshes.size() > 1 else null)


func _process(delta: float) -> void:
	_t += delta
	if _t < SWEEP_SECONDS:
		return
	_t = 0.0
	sweep()


## Lets go of the meshes of nodes that are gone, and follows a mesh swapped on a live node.
func sweep() -> void:
	for id in held.keys():
		var e : Array = held[id]
		var n : Node = e[0].get_ref()
		if n == null:
			held.erase(id)
			released += 1
		elif n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			e[1] = (n as MeshInstance3D).mesh


## Before quitting: the live nodes give up their meshes while the meshes are still held.
func before_quit() -> void:
	for id in held.keys():
		var n : Node = held[id][0].get_ref()
		if n is MeshInstance3D:
			(n as MeshInstance3D).mesh = null
		elif n is CSGShape3D:
			(n as CSGShape3D).visible = false


## WP-184 (D-251): frees a node built off the tree (a floor or store built only to be measured) without the
## headless null-mesh error: its mesh nodes give up their meshes first, while the meshes are still alive.
## Safe on any renderer; used by tests in place of `n.free()`.
static func free_offtree(n: Node) -> void:
	if n == null or not is_instance_valid(n):
		return
	strip_meshes(n)
	n.free()


## Takes the meshes off every MeshInstance3D below (and including) [param n], and empties every CSG shape.
static func strip_meshes(n: Node) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).mesh = null
	elif n is CSGShape3D:
		(n as CSGShape3D).visible = false
	elif n is MultiMeshInstance3D:
		(n as MultiMeshInstance3D).multimesh = null
	for c in n.get_children():
		strip_meshes(c)
