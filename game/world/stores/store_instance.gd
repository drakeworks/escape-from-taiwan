class_name StoreInstance
extends Node3D
## A built convenience store (WP-033, D-036). Hooks for later packages: brand, power state, areas,
## doors, containers and appliances. Created by StoreBuilder.build().

signal power_changed(on: bool)

var brand : StoreBrand
var layout : StoreLayout
## Area name -> Rect2 in local floor coordinates (x across, y = z, front at y = 0, inside negative).
var areas := {}
## Module records {type, size} for checks (WP-033 module table).
var modules : Array = []
var power_on := true
## Built in the outbreak state (StoreBuilder.build(..., true)).
var outbreak := false
## 0 = closed, 1 = fully open.
var door_open := 0.0

## Nodes switched by power; set by the builder.
var lights : Array[Light3D] = []
var emergency_lights : Array[Light3D] = []
## [MeshInstance3D, powered material, unpowered material]
var lit_surfaces : Array = []
var door_leaves : Array[Node3D] = []
var _door_closed_x : Array[float] = []


func containers(area: StringName = &"") -> Array:
	var out := []
	for c in find_children("*", "", true, false):
		# The store's loot containers: not an outpost's locker (player storage, WP-118).
		if c is LootContainer and !(c as LootContainer).persistent_storage and (area == &"" or c.get_meta(&"store_area", &"") == area):
			out.append(c)
	return out


func appliances() -> Array:
	return find_children("*", "StoreAppliance", true, false)


func set_power(on: bool) -> void:
	power_on = on
	for l in lights:
		l.visible = on
	for l in emergency_lights:
		l.visible = !on
	for e in lit_surfaces:
		(e[0] as MeshInstance3D).material_override = e[1] if on else e[2]
	power_changed.emit(on)


## Slides the shop door leaves (0 closed .. 1 open). The outbreak state leaves them stuck part-open.
func set_door_open(f: float) -> void:
	door_open = clampf(f, 0.0, 1.0)
	if layout == null:
		return
	var travel := layout.door_width * 0.5 - 0.05
	for i in door_leaves.size():
		var dir := -1.0 if i == 0 else 1.0
		var leaf := door_leaves[i]
		leaf.position.x = _door_closed_x[i] + dir * travel * door_open


## Rough draw-call count of the store's visible geometry (surfaces of meshes and multimeshes).
func draw_call_estimate() -> int:
	var n := 0
	for c in find_children("*", "", true, false):
		if c is MeshInstance3D and c.is_visible_in_tree() and c.mesh:
			n += c.mesh.get_surface_count()
		elif c is MultiMeshInstance3D and c.is_visible_in_tree() and c.multimesh and c.multimesh.mesh and c.multimesh.instance_count > 0:
			n += c.multimesh.mesh.get_surface_count()
	return n


## Local floor point (x, z) -> world position.
func to_world_floor(p: Vector2, y := 0.0) -> Vector3:
	return to_global(Vector3(p.x, y, p.y))


## [param who] is in the shop: on the sales floor or behind the counter.
func has_customer(who: Node3D) -> bool:
	if layout == null or !areas.has(&"sales_floor"):
		return false
	var l := to_local(who.global_position)
	return (areas[&"sales_floor"] as Rect2).has_point(Vector2(l.x, l.z)) and l.y > -0.5 and l.y < 3.0


## Somebody has made it an outpost.
func is_safe() -> bool:
	for c in get_children():
		if c is StoreOutpost:
			return (c as StoreOutpost).is_claimed()
	return false
