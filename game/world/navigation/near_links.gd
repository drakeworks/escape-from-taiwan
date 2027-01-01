class_name NearLinks
extends Node
## WP-240: only the navigation links near the player are on the map. Godot 4.2 searches every polygon of the map for both ends of every link each time anything on
## the map changes (a floor of Taipei 101 coming in, a door opening): with the mall loaded that was 40 of 55 ms, for links kilometres away too.
## A link's own [member NavigationLink3D.enabled] stays its owner's business (a door that is shut, a way not yet found): the server knows it apart from the map.

const ON := 90.0          # m from the player, level
const OFF := 120.0
const EVERY := 0.4

## Links kept off the map: rid -> the instance id of its node.
var away := {}
var _t := 0.0


func _process(delta: float) -> void:
	_t -= delta
	if _t <= 0.0:
		_t = EVERY
		tick()


func tick() -> void:
	var at := _eye()
	if at == Vector3.INF:
		return
	var map := get_viewport().find_world_3d().navigation_map
	for rid : RID in away.keys():
		var n := instance_from_id(away[rid]) as NavigationLink3D
		if n == null or NavigationServer3D.link_get_map(rid).is_valid():      # gone, or its owner has just put it back himself
			away.erase(rid)
		elif n.is_inside_tree() and _far(n, at) < ON:
			NavigationServer3D.link_set_map(rid, map)
			away.erase(rid)
	for rid : RID in NavigationServer3D.map_get_links(map):
		var n := instance_from_id(NavigationServer3D.link_get_owner_id(rid)) as NavigationLink3D
		if n and n.is_inside_tree() and _far(n, at) > OFF:
			NavigationServer3D.link_set_map(rid, RID())
			away[rid] = n.get_instance_id()


static func _far(n: NavigationLink3D, at: Vector3) -> float:
	var a := n.to_global(n.start_position)
	var b := n.to_global(n.end_position)
	return minf(Vector2(a.x - at.x, a.z - at.z).length(), Vector2(b.x - at.x, b.z - at.z).length())


func _eye() -> Vector3:
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	return p.global_position if p else Vector3.INF


## Everything back on the map (the region closes, or a test asks for a way across the whole city).
func all_back() -> void:
	set_process(false)
	var map := get_viewport().find_world_3d().navigation_map
	for rid : RID in away:
		var n := instance_from_id(away[rid]) as NavigationLink3D
		if n and n.is_inside_tree():
			NavigationServer3D.link_set_map(rid, map)
	away.clear()
