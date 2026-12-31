class_name PowerTrail
extends MeshInstance3D
## WP-218: a streak behind something that flies ([member of]): a ribbon through its last places, turned to the eye. In the world, not on the thing.

const POINTS := 14

var of : Node3D
var width := 0.13
## Seconds of its way it shows.
var life := 0.22
var running := false
var _way : Array = []           # [place, time]
var _t := 0.0


func _init() -> void:
	top_level = true
	mesh = ImmediateMesh.new()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://game/systems/powers/fx/trail.gdshader")
	material_override = m


func _ready() -> void:
	global_transform = Transform3D.IDENTITY


func _process(delta: float) -> void:
	_t += delta
	if running and is_instance_valid(of):
		_way.append([of.global_position, _t])
	while !_way.is_empty() and (_t - _way[0][1] > life or _way.size() > POINTS):
		_way.pop_front()
	var im := mesh as ImmediateMesh
	im.clear_surfaces()
	var cam := get_viewport().get_camera_3d()
	if _way.size() < 3 or cam == null:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _way.size():
		var p : Vector3 = _way[i][0]
		var along : Vector3 = _way[mini(i + 1, _way.size() - 1)][0] - _way[maxi(i - 1, 0)][0]
		var side := along.cross(p - cam.global_position)
		side = side.normalized() * width * (0.35 + 0.65 * i / float(_way.size() - 1)) if side.length() > 0.0001 else Vector3.ZERO
		var u := i / float(_way.size() - 1)
		for e in 2:
			im.surface_set_uv(Vector2(u, e))
			im.surface_add_vertex(p + side * (e * 2 - 1))
	im.surface_end()
