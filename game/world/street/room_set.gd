class_name RoomSet
extends Node3D
## The rooms of one flat or shop as drawn (WP-204): their things in full while the camera is on that storey and near, simply from across
## the street, not at all from the floors above and below. What else belongs to the rooms (their lights) shows with the full drawing.

const HEAD := 1.3       # above and below the storey: from the stair's landings
const EVERY := 0.2

var near_by := 7.0      # from the rooms' walls: in full
var far_by := 34.0      # simply
var rect : Rect2                 # x, z of the rooms (this node's own space)
var from_y := 0.0
var to_y := 3.0
var full : Array[Node3D] = []
var simple : Array[Node3D] = []
var _t := 0.0


func _ready() -> void:
	_t = randf() * EVERY
	look()


func _process(delta: float) -> void:
	_t -= delta
	if _t <= 0.0:
		_t = EVERY
		look()


func look() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := to_local(cam.global_position)
	var off := (Vector2(p.x, p.z) - Vector2(clampf(p.x, rect.position.x, rect.end.x), clampf(p.z, rect.position.y, rect.end.y))).length()
	var level := p.y > from_y - HEAD and p.y < to_y + HEAD
	var near := level and off < near_by
	var some := !near and off < far_by and p.y > from_y - 9.0 and p.y < to_y + 9.0
	for n in full:
		n.visible = near
	for n in simple:
		n.visible = some
