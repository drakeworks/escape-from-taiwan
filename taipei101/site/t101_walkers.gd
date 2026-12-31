class_name T101Walkers
extends Node3D
## Simple ambient pedestrians: people walking round closed loops (pavements, mall galleries, observatory
## ring). One MultiMesh for bodies (per-person clothing colour) and one for heads. They pause when the
## player stands in their way. Updates only while the camera is within [member active_distance].

@export var active_distance := 110.0

var _loops : Array = []        # PackedVector3Array loops (closed)
var _lengths : Array = []
var _people : Array = []       # [loop index, s, speed, dir, phase, offset]
var _bodies : MultiMesh
var _heads : MultiMesh
var _centre := Vector3.ZERO
var _radius := 0.0

const CLOTHES := [Color(0.15, 0.17, 0.22), Color(0.85, 0.85, 0.82), Color(0.55, 0.12, 0.12), Color(0.2, 0.3, 0.5),
	Color(0.45, 0.42, 0.35), Color(0.1, 0.1, 0.1), Color(0.6, 0.5, 0.3), Color(0.3, 0.45, 0.35), Color(0.75, 0.6, 0.65)]
const SKIN := [Color(0.93, 0.78, 0.65), Color(0.85, 0.68, 0.52), Color(0.72, 0.55, 0.4), Color(0.55, 0.4, 0.3)]

## WP-138: false after the outbreak (set by [TaipeiRegion]): no ambient people anywhere, [method create]
## returns null. The standalone showcase keeps them.
static var enabled := true
static var _body_mesh : Mesh
static var _head_mesh : Mesh


static func clear_cache() -> void:
	_body_mesh = null
	_head_mesh = null


## [param loops]: closed polylines (world space, at walking height). [param spacing]: metres per person.
static func create(parent: Node3D, loops: Array, spacing := 20.0, seed_value := 1) -> T101Walkers:
	if !enabled:
		return null
	var w := T101Walkers.new()
	w.name = "Walkers"
	parent.add_child(w)
	w._setup(loops, spacing, seed_value)
	return w


func _setup(loops: Array, spacing: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var aabb := AABB()
	var first := true
	for loop in loops:
		var pts : PackedVector3Array = loop
		if pts.size() < 2:
			continue
		var length := 0.0
		for i in pts.size():
			length += pts[i].distance_to(pts[(i + 1) % pts.size()])
			if first:
				aabb = AABB(pts[i], Vector3.ZERO)
				first = false
			aabb = aabb.expand(pts[i])
		_loops.append(pts)
		_lengths.append(length)
		var n := maxi(1, int(length / spacing))
		for k in n:
			_people.append([_loops.size() - 1, rng.randf() * length, rng.randf_range(1.0, 1.55), 1.0 if rng.randf() < 0.5 else -1.0,
				rng.randf() * TAU, rng.randf_range(-0.9, 0.9)])
	_centre = aabb.get_center()
	_radius = aabb.size.length() * 0.5
	if _body_mesh == null:
		var cm := CapsuleMesh.new()
		cm.radius = 0.21
		cm.height = 1.45
		cm.radial_segments = 8
		cm.rings = 2
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.85
		cm.material = mat
		_body_mesh = cm
		var sm := SphereMesh.new()
		sm.radius = 0.11
		sm.height = 0.22
		sm.radial_segments = 8
		sm.rings = 4
		sm.material = mat
		_head_mesh = sm
	_bodies = _mm(_body_mesh, "Bodies")
	_heads = _mm(_head_mesh, "Heads")
	for i in _people.size():
		_bodies.set_instance_color(i, CLOTHES[rng.randi() % CLOTHES.size()])
		_heads.set_instance_color(i, SKIN[rng.randi() % SKIN.size()])
	_update(0.0, null)


func _mm(mesh: Mesh, n: String) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = _people.size()
	var mmi := MultiMeshInstance3D.new()
	mmi.name = n
	mmi.multimesh = mm
	mmi.visibility_range_end = active_distance + 40.0
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mm


func count() -> int:
	return _people.size()


## Position of person [param i] (for tests).
func person_position(i: int) -> Vector3:
	if i >= _people.size():
		return Vector3.ZERO
	var p : Array = _people[i]
	var at : Array = _point(_loops[p[0]], p[1])
	return at[0]


func _point(loop: PackedVector3Array, s: float) -> Array:
	var n := loop.size()
	for i in n:
		var a := loop[i]
		var b := loop[(i + 1) % n]
		var l := a.distance_to(b)
		if s <= l or i == n - 1:
			var d := (b - a) / maxf(l, 0.001)
			return [a + d * minf(s, l), d]
		s -= l
	return [loop[0], Vector3.FORWARD]


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_to(_centre) > _radius + active_distance:
		return
	var player := get_tree().get_first_node_in_group(&"Player") as Node3D
	_update(delta, player)


func _update(delta: float, player: Node3D) -> void:
	var pp := player.global_position if player else Vector3(1e9, 0, 0)
	for i in _people.size():
		var p : Array = _people[i]
		var loop : PackedVector3Array = _loops[p[0]]
		var length : float = _lengths[p[0]]
		var at : Array = _point(loop, p[1])
		var dir : Vector3 = at[1] * p[3]
		var side := Vector3.UP.cross(dir).normalized()
		var pos : Vector3 = at[0] + side * p[5]
		# Pause if the player is just ahead.
		var to_player := pp - pos
		var blocked := to_player.length() < 1.6 and to_player.dot(dir) > 0.0 and absf(to_player.y) < 2.0
		if !blocked:
			p[1] = fposmod(p[1] + p[2] * p[3] * delta, length)
			p[4] += delta * p[2] * 5.5
		var bob := absf(sin(p[4])) * 0.04
		var basis := Basis.looking_at(dir if dir.length() > 0.01 else Vector3.FORWARD, Vector3.UP)
		var sway := Basis(dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD, sin(p[4]) * 0.04)
		_bodies.set_instance_transform(i, Transform3D(sway * basis, pos + Vector3(0, 0.75 + bob, 0)))
		_heads.set_instance_transform(i, Transform3D(basis, pos + Vector3(0, 1.6 + bob, 0) + sway * Vector3(0, 0.12, 0)))


## Rectangle loop at height [param y], inset by [param inset].
static func rect_loop(r: Rect2, y: float, inset := 0.0) -> PackedVector3Array:
	var q := r.grow(-inset)
	return PackedVector3Array([Vector3(q.position.x, y, q.position.y), Vector3(q.end.x, y, q.position.y),
		Vector3(q.end.x, y, q.end.y), Vector3(q.position.x, y, q.end.y)])
