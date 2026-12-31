class_name TaipeiStoryBoundary
extends Node3D
## Story-mode play area of the Taipei region for the MVP (WP-032, PLAN.md): Xinyi South, Xinyi Rd and
## the Taipei 101 block. Invisible walls on the edges plus a line of concrete jersey barriers where the
## edge crosses open ground. Added by TaipeiRegion in story mode only (free roam has no boundary).
## WP-159 (D-228): the area opens when Act 1 ends (OPEN_FLAG): walls and barriers go, so Act 2's sites and the
## road exits can be walked to. Until then nothing widened it, and they could not (test_eft_city_routes).

const AREA := Rect2(-193.0, -126.0, 261.0, 318.0) # x -193..68, z -126..192
const HEIGHT := 30.0
const OPEN_FLAG := "a1_done"

var walls : StaticBody3D
var barriers : Node3D
var is_open := false


func _ready() -> void:
	walls = StaticBody3D.new()
	walls.name = "BoundaryWalls"
	add_child(walls)
	var a := AREA
	var c := a.get_center()
	var t := 1.0
	T101Escalator._add_box(walls, Transform3D(Basis.IDENTITY, Vector3(c.x, HEIGHT * 0.5, a.position.y - t * 0.5)), Vector3(a.size.x + 2.0 * t, HEIGHT, t))
	T101Escalator._add_box(walls, Transform3D(Basis.IDENTITY, Vector3(c.x, HEIGHT * 0.5, a.end.y + t * 0.5)), Vector3(a.size.x + 2.0 * t, HEIGHT, t))
	T101Escalator._add_box(walls, Transform3D(Basis.IDENTITY, Vector3(a.position.x - t * 0.5, HEIGHT * 0.5, c.y)), Vector3(t, HEIGHT, a.size.y))
	T101Escalator._add_box(walls, Transform3D(Basis.IDENTITY, Vector3(a.end.x + t * 0.5, HEIGHT * 0.5, c.y)), Vector3(t, HEIGHT, a.size.y))
	barriers = Node3D.new()
	barriers.name = "JerseyBarriers"
	add_child(barriers)
	_barriers()
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.flag_changed.connect(func(f: String, _v: Variant): if f == OPEN_FLAG: _sync())
		mm.missions_changed.connect(_sync)   # a save's flags
	_sync()


## Walls up until Act 1 is over, then down.
func _sync() -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	set_open(mm != null and bool(mm.get_flag(OPEN_FLAG, false)))


func set_open(on: bool) -> void:
	is_open = on
	walls.collision_layer = 0 if on else 1
	walls.collision_mask = 0 if on else 1
	if barriers:
		barriers.visible = !on


func contains(p: Vector3) -> bool:
	return AREA.has_point(Vector2(p.x, p.z))


## Jersey barriers along the edges (visual). WP-219: not through what stands there already (a taxi, lamp posts, trees): two short ones where a long one
## does not fit, or none.
var left_out := 0


func _barriers() -> void:
	for k in 12:      # until the street's things are solid
		await get_tree().physics_frame
		if !is_inside_tree():
			return
	var q := PhysicsShapeQueryParameters3D.new()
	var room := BoxShape3D.new()
	q.shape = room
	q.collision_mask = 1
	q.exclude = [walls.get_rid()]
	var space := get_world_3d().direct_space_state
	var free := func(x: Transform3D, long: float) -> bool:
		room.size = Vector3(long, 0.7, 0.75)
		q.transform = global_transform * x.translated(Vector3(0, 0.62, 0))
		return space.intersect_shape(q, 1).is_empty()
	var list := []
	var a := AREA
	for edge in [[Vector2(a.position.x, a.position.y), Vector2(a.end.x, a.position.y)],
			[Vector2(a.position.x, a.end.y), Vector2(a.end.x, a.end.y)],
			[Vector2(a.position.x, a.position.y), Vector2(a.position.x, a.end.y)],
			[Vector2(a.end.x, a.position.y), Vector2(a.end.x, a.end.y)]]:
		var p0 : Vector2 = edge[0]
		var p1 : Vector2 = edge[1]
		var d := p0.distance_to(p1)
		var dir := (p1 - p0) / d
		var yaw := atan2(dir.x, dir.y)
		var s := 2.0
		while s < d:
			var p := p0 + dir * s
			var turn := Basis(Vector3.UP, yaw - PI * 0.5)
			var whole := Transform3D(turn, Vector3(p.x, 0.0, p.y))
			if free.call(whole, 4.0):
				list.append([whole, Color.WHITE, Color(1, 1, 1, 0.55)])
			else:
				for h : float in [-1.0, 1.0]:
					var half := Transform3D(turn, Vector3(p.x + dir.x * h * 1.35, 0.0, p.y + dir.y * h * 1.35))
					if free.call(half, 1.35):
						list.append([half * Transform3D(Basis.from_scale(Vector3(0.33, 1.0, 1.0)), Vector3.ZERO), Color.WHITE, Color(1, 1, 1, 0.55)])
					else:
						left_out += 1
			s += 4.05
	StreetKit._copies(barriers, "Rail", StreetKit.part_mesh("guard_rail"), list, 260.0, false)
