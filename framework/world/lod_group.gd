@tool
@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name LodGroup
extends Node3D
## Level-of-detail foundation using Godot's built-in visibility ranges (no per-frame script cost).
## Put the detail levels as children in order (LOD0 = most detailed); each child is shown between
## consecutive [member distances]. The last level is hidden beyond [member cull_distance] (0 = never).
##
## Imported meshes also get automatic mesh LOD from the engine; use this for swapping whole models
## or impostors, and to cull small props at a distance.

## Switch distances in metres: LOD0 until distances[0], LOD1 until distances[1], …
@export var distances : PackedFloat32Array = [20.0, 60.0]:
	set(v): distances = v; apply()
@export var cull_distance : float = 150.0:
	set(v): cull_distance = v; apply()
## Overlap used for cross-fading between levels (metres).
@export var fade_margin : float = 2.0:
	set(v): fade_margin = v; apply()
@export var fade_mode : GeometryInstance3D.VisibilityRangeFadeMode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF:
	set(v): fade_mode = v; apply()


func _ready() -> void:
	apply()


func _get_levels() -> Array[Node3D]:
	var levels : Array[Node3D] = []
	for child in get_children():
		if child is Node3D:
			levels.append(child)
	return levels


## Applies the ranges to every GeometryInstance3D under each level.
func apply() -> void:
	if !is_inside_tree():
		return
	var levels := _get_levels()
	for i in levels.size():
		var begin := 0.0 if i == 0 else (distances[i - 1] if i - 1 < distances.size() else 0.0)
		var end := 0.0
		if i < distances.size():
			end = distances[i]
		elif i == levels.size() - 1:
			end = cull_distance
		for geo in _geometry_in(levels[i]):
			geo.visibility_range_begin = begin
			geo.visibility_range_begin_margin = fade_margin if i > 0 else 0.0
			geo.visibility_range_end = end
			geo.visibility_range_end_margin = fade_margin if end > 0.0 else 0.0
			geo.visibility_range_fade_mode = fade_mode


func _geometry_in(node: Node) -> Array[GeometryInstance3D]:
	var result : Array[GeometryInstance3D] = []
	if node is GeometryInstance3D:
		result.append(node)
	for child in node.find_children("", "GeometryInstance3D", true, false):
		result.append(child)
	return result


## Index of the level visible from [param from] (for tests/tools). -1 when culled.
func get_level_for_distance(distance: float) -> int:
	var levels := _get_levels()
	for i in levels.size():
		if i < distances.size() and distance < distances[i]:
			return i
	if cull_distance <= 0.0 or distance < cull_distance:
		return levels.size() - 1
	return -1
