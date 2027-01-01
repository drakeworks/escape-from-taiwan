class_name MeshKit
extends RefCounted
## Procedural mesh builder used by every Taipei 101 generator.
##
## Collects faces per material key and commits them into one ArrayMesh (one surface per material),
## so a whole architectural element costs one draw call per material. Winding is fixed automatically
## from the supplied outward normal, and UVs are box-projected in metres (texture tiling stays
## consistent at any size). Optional collision faces are gathered for a trimesh shape.

var _st : Dictionary = {}        # material key -> [PackedVector3Array verts, normals, PackedVector2Array uvs]
var _materials : Dictionary = {} # material key -> Material
var collision_faces := PackedVector3Array()
var collide := true              # add following faces to collision_faces
## WP-092 stage 2 (D-176): the material key of each collision face (an index into surface_keys), so a footstep can
## tell asphalt from tile on a merged trimesh (the ray's face_index); and the upward-facing quads, as
## [Rect2 (x, z), y, key, collide at the time] in kit space: those that get no collision (built without it, or added
## with collide off) become ground overlays (lanes, markings, rugs).
var surface_keys := PackedStringArray()
var surface_faces := PackedByteArray()
var overlays : Array = []
var _key_ids := {}
var uv_scale := 1.0              # texture repeats per metre
var vertex_count := 0
## Layout audit (WP-136): when true, box() records [log_tag, world AABB] in box_log, so tests can check
## furniture against walls and doorways.
var log_boxes := false
var log_tag := ""
var box_log : Array = []
## When set, what stands behind this kit's large opaque boxes (walls, blocks) is not drawn: build_into gives them to the occlusion culling (KI-078).
var hides := false
var _hiding : Array = []         # [material key, transform, size]


func set_material(key: String, material: Material) -> void:
	_materials[key] = material


func _tool(key: String) -> Array:
	if !_st.has(key):
		_st[key] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array()]
	return _st[key]


func _uv(p: Vector3, n: Vector3) -> Vector2:
	var a := n.abs()
	if a.y >= a.x and a.y >= a.z:
		return Vector2(p.x, p.z) * uv_scale
	if a.x >= a.z:
		return Vector2(p.z, -p.y) * uv_scale
	return Vector2(p.x, -p.y) * uv_scale


## Adds a triangle facing [param n].
func tri(key: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	if (c - a).cross(b - a).dot(n) < 0.0:
		var t := b
		b = c
		c = t
	# Packed arrays instead of SurfaceTool: several times faster from GDScript.
	var st := _tool(key)
	var v : PackedVector3Array = st[0]
	var nn : PackedVector3Array = st[1]
	var uv : PackedVector2Array = st[2]
	v.append(a)
	v.append(b)
	v.append(c)
	nn.append(n)
	nn.append(n)
	nn.append(n)
	uv.append(_uv(a, n))
	uv.append(_uv(b, n))
	uv.append(_uv(c, n))
	vertex_count += 3
	if collide:
		collision_faces.append_array([a, b, c])
		if !_key_ids.has(key):
			_key_ids[key] = mini(surface_keys.size(), 255)
			if surface_keys.size() < 255:
				surface_keys.append(key)
		surface_faces.append(_key_ids[key])


## Adds a convex (or star-shaped around its first point) polygon facing [param n].
func face(key: String, pts: Array, n: Vector3 = Vector3.ZERO) -> void:
	if pts.size() < 3:
		return
	if n == Vector3.ZERO:
		n = (pts[2] - pts[0]).cross(pts[1] - pts[0]).normalized()
	for i in range(1, pts.size() - 1):
		tri(key, pts[0], pts[i], pts[i + 1], n)


## Quad a-b-c-d (any consistent order around the edge) facing [param n].
func quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3 = Vector3.ZERO) -> void:
	if n == Vector3.ZERO:
		n = (c - a).cross(b - a).normalized()
	if n.y > 0.99:
		var r := Rect2(Vector2(a.x, a.z), Vector2.ZERO).expand(Vector2(b.x, b.z)).expand(Vector2(c.x, c.z)).expand(Vector2(d.x, d.z))
		if r.get_area() > 0.04:
			overlays.append([r, (a.y + b.y + c.y + d.y) * 0.25, key, collide])
	tri(key, a, b, c, n)
	tri(key, a, c, d, n)


## A box that is only solid: collision with [param key]'s surface, nothing drawn (WP-202: under a model).
func solid_box(key: String, center: Vector3, size: Vector3, basis := Basis.IDENTITY) -> void:
	var k := MeshKit.new()
	k.box(key, center, size, basis)
	collision_faces.append_array(k.collision_faces)
	if !_key_ids.has(key):
		_key_ids[key] = mini(surface_keys.size(), 255)
		if surface_keys.size() < 255:
			surface_keys.append(key)
	for i in k.surface_faces.size():
		surface_faces.append(_key_ids[key])


## Axis-aligned or rotated box.
func box(key: String, center: Vector3, size: Vector3, basis := Basis.IDENTITY, skip_bottom := false) -> void:
	var h := size * 0.5
	if hides and size.x * size.y * size.z / minf(size.x, minf(size.y, size.z)) > HIDES_FROM:
		_hiding.append([key, Transform3D(basis, center), size])
	var c := [
		Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, -h.y, h.z), Vector3(-h.x, -h.y, h.z),
		Vector3(-h.x, h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z)]
	for i in 8:
		c[i] = center + basis * c[i]
	if log_boxes:
		var bb := AABB(c[0], Vector3.ZERO)
		for p in c:
			bb = bb.expand(p)
		box_log.append([log_tag, bb])
	var faces := [
		[[0, 1, 2, 3], Vector3.DOWN], [[4, 5, 6, 7], Vector3.UP],
		[[0, 1, 5, 4], Vector3.FORWARD], [[3, 2, 6, 7], Vector3.BACK],
		[[0, 3, 7, 4], Vector3.LEFT], [[1, 2, 6, 5], Vector3.RIGHT]]
	for f in faces:
		if skip_bottom and f[1] == Vector3.DOWN:
			continue
		var idx : Array = f[0]
		quad(key, c[idx[0]], c[idx[1]], c[idx[2]], c[idx[3]], (basis * f[1]).normalized())


## Box from two corners (axis aligned).
func box_between(key: String, a: Vector3, b: Vector3) -> void:
	box(key, (a + b) * 0.5, (b - a).abs())


## Prism between two parallel horizontal polygons (XZ, same vertex count, counter-clockwise from above).
## Polygons may differ in size (tapered/flared walls).
func loft(key: String, bottom: PackedVector2Array, y0: float, top: PackedVector2Array, y1: float, cap_bottom := false, cap_top := false) -> void:
	var n := bottom.size()
	var centre := Vector3.ZERO
	for p in bottom:
		centre += Vector3(p.x, 0, p.y)
	centre /= n
	for i in n:
		var j := (i + 1) % n
		var a := Vector3(bottom[i].x, y0, bottom[i].y)
		var b := Vector3(bottom[j].x, y0, bottom[j].y)
		var c := Vector3(top[j].x, y1, top[j].y)
		var d := Vector3(top[i].x, y1, top[i].y)
		var nrm := (b - a).cross(d - a).normalized()
		var mid := (a + b) * 0.5
		var out := Vector3(mid.x - centre.x, 0, mid.z - centre.z)
		if nrm.dot(out) < 0.0:
			nrm = -nrm
		quad(key, a, b, c, d, nrm)
	if cap_bottom:
		cap(key, bottom, y0, Vector3.DOWN)
	if cap_top:
		cap(key, top, y1, Vector3.UP)


## Horizontal polygon cap (handles concave polygons via Geometry2D triangulation).
func cap(key: String, poly: PackedVector2Array, y: float, n: Vector3) -> void:
	var idx := Geometry2D.triangulate_polygon(poly)
	for i in range(0, idx.size(), 3):
		var a := Vector3(poly[idx[i]].x, y, poly[idx[i]].y)
		var b := Vector3(poly[idx[i + 1]].x, y, poly[idx[i + 1]].y)
		var c := Vector3(poly[idx[i + 2]].x, y, poly[idx[i + 2]].y)
		tri(key, a, b, c, n)


## Horizontal ring between an outer and an inner polygon with the same vertex count (slab around a void).
func ring_cap(key: String, outer: PackedVector2Array, inner: PackedVector2Array, y: float, n: Vector3) -> void:
	assert(outer.size() == inner.size(), "ring_cap needs matching outlines")
	for i in outer.size():
		var j := (i + 1) % outer.size()
		quad(key, Vector3(outer[i].x, y, outer[i].y), Vector3(outer[j].x, y, outer[j].y),
			Vector3(inner[j].x, y, inner[j].y), Vector3(inner[i].x, y, inner[i].y), n)


## Vertical wall along a 2D polyline (XZ), from y0 to y1, with thickness.
func wall(key: String, a: Vector2, b: Vector2, y0: float, y1: float, thickness: float) -> void:
	var dir := (b - a)
	var length := dir.length()
	if length < 0.001:
		return
	var mid := (a + b) * 0.5
	var basis := Basis(Vector3.UP, -atan2(dir.y, dir.x))
	box(key, Vector3(mid.x, (y0 + y1) * 0.5, mid.y), Vector3(length, y1 - y0, thickness), basis)


## Vertical cylinder / cone frustum.
func cylinder(key: String, base: Vector3, r0: float, r1: float, h: float, segments := 16, caps := true) -> void:
	var prev0 := Vector3.ZERO
	var prev1 := Vector3.ZERO
	for i in segments + 1:
		var ang := TAU * i / segments
		var dir := Vector3(cos(ang), 0, sin(ang))
		var p0 := base + dir * r0
		var p1 := base + dir * r1 + Vector3(0, h, 0)
		if i > 0:
			var mid_dir := Vector3(cos(ang - PI / segments), 0, sin(ang - PI / segments))
			quad(key, prev0, p0, p1, prev1, (mid_dir + Vector3(0, (r0 - r1) / maxf(h, 0.001), 0)).normalized())
			if caps:
				tri(key, base + Vector3(0, h, 0), prev1, p1, Vector3.UP)
				tri(key, base, prev0, p0, Vector3.DOWN)
		prev0 = p0
		prev1 = p1


## Cylinder between two arbitrary points (beams, cables, railings). Open at the ends unless [param caps] (a wheel, an
## engine, anything whose end is seen: without them one looks in at its far side, WP-196).
func tube(key: String, a: Vector3, b: Vector3, radius: float, segments := 6, caps := false) -> void:
	var axis := b - a
	var length := axis.length()
	if length < 0.0001:
		return
	var up := axis / length
	var side := up.cross(Vector3.UP if absf(up.y) < 0.95 else Vector3.RIGHT).normalized()
	var fwd := up.cross(side)
	for i in segments:
		var a0 := TAU * i / segments
		var a1 := TAU * (i + 1) / segments
		var d0 := side * cos(a0) + fwd * sin(a0)
		var d1 := side * cos(a1) + fwd * sin(a1)
		quad(key, a + d0 * radius, a + d1 * radius, b + d1 * radius, b + d0 * radius, (d0 + d1).normalized())
		if caps:
			tri(key, a, a + d0 * radius, a + d1 * radius, -up)
			tri(key, b, b + d0 * radius, b + d1 * radius, up)


## A wire from [param a] to [param b] (WP-248): one strip, which its shader (assets/street/cable.gdshader) turns to the eye. For it the normal is the
## wire's direction at either end ([param da], [param db]), UV.x the strip's edge (-1 or 1) and UV.y the radius. Never solid.
func wire(key: String, a: Vector3, b: Vector3, radius: float, da := Vector3.ZERO, db := Vector3.ZERO) -> void:
	var straight := (b - a).normalized()
	if straight == Vector3.ZERO:
		return
	if da == Vector3.ZERO:
		da = straight
	if db == Vector3.ZERO:
		db = straight
	var st := _tool(key)
	var v : PackedVector3Array = st[0]
	var n : PackedVector3Array = st[1]
	var uv : PackedVector2Array = st[2]
	for c : Array in [[a, da, -1.0], [a, da, 1.0], [b, db, 1.0], [a, da, -1.0], [b, db, 1.0], [b, db, -1.0]]:
		v.append(c[0])
		n.append(c[1])
		uv.append(Vector2(c[2], radius))
	vertex_count += 6


## UV sphere.
func sphere(key: String, center: Vector3, radius: float, rings := 12, segments := 24) -> void:
	for r in rings:
		var t0 := PI * r / rings
		var t1 := PI * (r + 1) / rings
		for s in segments:
			var p0 := TAU * s / segments
			var p1 := TAU * (s + 1) / segments
			var v := [
				Vector3(sin(t0) * cos(p0), cos(t0), sin(t0) * sin(p0)),
				Vector3(sin(t0) * cos(p1), cos(t0), sin(t0) * sin(p1)),
				Vector3(sin(t1) * cos(p1), cos(t1), sin(t1) * sin(p1)),
				Vector3(sin(t1) * cos(p0), cos(t1), sin(t1) * sin(p0))]
			var n : Vector3 = (v[0] + v[1] + v[2] + v[3]).normalized()
			if r == 0:
				tri(key, center + v[0] * radius, center + v[2] * radius, center + v[3] * radius, n)
			elif r == rings - 1:
				tri(key, center + v[0] * radius, center + v[1] * radius, center + v[2] * radius, n)
			else:
				quad(key, center + v[0] * radius, center + v[1] * radius, center + v[2] * radius, center + v[3] * radius, n)


## Extrudes a 2D profile (in a vertical plane: x along [param along], y up) by [param depth] along the
## plane normal. Used for ornaments (ruyi, coins, signs).
func extrude_profile(key: String, profile: PackedVector2Array, origin: Vector3, along: Vector3, depth: float) -> void:
	var right := along.normalized()
	var normal := right.cross(Vector3.UP).normalized()
	var front : Array = []
	var back : Array = []
	for p in profile:
		var w := origin + right * p.x + Vector3.UP * p.y
		front.append(w + normal * depth * 0.5)
		back.append(w - normal * depth * 0.5)
	var idx := Geometry2D.triangulate_polygon(profile)
	for i in range(0, idx.size(), 3):
		tri(key, front[idx[i]], front[idx[i + 1]], front[idx[i + 2]], normal)
		tri(key, back[idx[i]], back[idx[i + 1]], back[idx[i + 2]], -normal)
	var n := profile.size()
	for i in n:
		var j := (i + 1) % n
		var e : Vector3 = front[j] - front[i]
		var side := e.cross(normal).normalized()
		quad(key, front[i], front[j], back[j], back[i], side)


## Builds the ArrayMesh (one surface per material key).
func commit() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for key in _st:
		var st : Array = _st[key]
		if (st[0] as PackedVector3Array).is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = st[0]
		arrays[Mesh.ARRAY_NORMAL] = st[1]
		arrays[Mesh.ARRAY_TEX_UV] = st[2]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var idx := mesh.get_surface_count() - 1
		if _materials.has(key):
			mesh.surface_set_material(idx, _materials[key])
		mesh.surface_set_name(idx, key)
	return mesh


## MeshInstance3D (+ optional StaticBody3D with a trimesh collider) under [param parent].
func build_into(parent: Node3D, node_name: String, with_collision := true, layer := 1) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = commit()
	if mi.mesh.get_surface_count() >= 4:   # for one shadow of it all (DrawReach): its corners, before they are on the graphics card only
		var corners := {}
		for key in _st:
			corners[key] = _st[key][0]
		mi.set_meta(&"corners", corners)
	parent.add_child(mi)
	if with_collision and collision_faces.size() > 0:
		split_large_faces()
		var body := StaticBody3D.new()
		body.name = node_name + "_Collision"
		body.collision_layer = layer
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(collision_faces)
		T101Shapes.attach(body, shape)   # no CollisionShape3D node: floors build on a worker thread (WP-051)
		mark_surfaces(body)
		parent.add_child(body)
	_build_hiding(mi)
	# Flat tops that get no collision here are ground overlays (a kit may set collide = false only after adding).
	var flat := overlays.filter(func(o): return !with_collision or !o[3])
	if !flat.is_empty():
		mi.set_meta(&"surface_overlays", flat)
		mi.add_to_group(&"surface_overlays")
	return mi


## A box hides what is behind it when its largest side has more than this (m2).
const HIDES_FROM := 9.0

## How many boxes go into one occluder. Below 1,024 corners the engine moves them itself; above, it asks its worker threads to help, and
## when it is already on one of those (many occluders new at once) all of them wait for each other for good (Godot 4.2, two cores).
const HIDES_TOGETHER := 100

## The large opaque boxes as occluders under [param mi]: each a little smaller than it is drawn, so nothing on its face is lost.
func _build_hiding(mi: MeshInstance3D) -> void:
	var clear := {}
	for b : Array in _hiding:
		if !clear.has(b[0]):
			clear[b[0]] = !_seen_through(_materials.get(b[0]))
	var solid := _hiding.filter(func(b: Array) -> bool: return clear[b[0]])
	for from in range(0, solid.size(), HIDES_TOGETHER):
		var verts := PackedVector3Array()
		var idx := PackedInt32Array()
		for b : Array in solid.slice(from, from + HIDES_TOGETHER):
			var h : Vector3 = b[2] * 0.5
			for a in 3:
				h[a] = maxf(h[a] - 0.05, h[a] * 0.4)
			var at := verts.size()
			for i in 8:
				verts.append((b[1] as Transform3D) * Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
			for i : int in [0, 1, 3, 0, 3, 2, 4, 6, 7, 4, 7, 5, 0, 4, 5, 0, 5, 1, 2, 3, 7, 2, 7, 6, 0, 2, 6, 0, 6, 4, 1, 5, 7, 1, 7, 3]:
				idx.append(at + i)
		var occ := OccluderInstance3D.new()
		occ.name = "Hides%d" % (from / HIDES_TOGETHER)
		var arr := ArrayOccluder3D.new()
		arr.set_arrays(verts, idx)
		occ.occluder = arr
		mi.add_child(occ)


static func _seen_through(m: Material) -> bool:
	if m is BaseMaterial3D:
		return (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	if m is ShaderMaterial and (m as ShaderMaterial).shader:
		return (m as ShaderMaterial).shader.code.contains("ALPHA") or (m as ShaderMaterial).shader.code.contains("discard")
	return m == null


## No collision triangle longer than this (m). WP-196: on faces hundreds of metres long the physics engine's distances
## are too coarse: one landing in a hundred on Taipei's outer roads ended 6 cm in the ground, and a few in a row went
## through it.
const MAX_FACE := 40.0

## Halves the collision's triangles across their longest side until none is over MAX_FACE long (the picture's stay).
func split_large_faces() -> void:
	var keyed := surface_faces.size() * 3 == collision_faces.size()
	var out := PackedVector3Array()
	var out_keys := PackedByteArray()
	var any := false
	var lim := MAX_FACE * MAX_FACE
	for f in range(0, collision_faces.size(), 3):
		var a := collision_faces[f]
		var b := collision_faces[f + 1]
		var c := collision_faces[f + 2]
		if a.distance_squared_to(b) <= lim and b.distance_squared_to(c) <= lim and c.distance_squared_to(a) <= lim:
			out.append(a)
			out.append(b)
			out.append(c)
			if keyed:
				out_keys.append(surface_faces[f / 3])
			continue
		any = true
		var todo := [[a, b, c]]
		while !todo.is_empty():
			var t : Array = todo.pop_back()
			var ab : float = (t[0] as Vector3).distance_squared_to(t[1])
			var bc : float = (t[1] as Vector3).distance_squared_to(t[2])
			var ca : float = (t[2] as Vector3).distance_squared_to(t[0])
			var most := maxf(ab, maxf(bc, ca))
			if most <= lim:
				out.append_array(PackedVector3Array(t))
				if keyed:
					out_keys.append(surface_faces[f / 3])
			elif most == ab:
				var m : Vector3 = (t[0] + t[1]) * 0.5
				todo.append([t[0], m, t[2]])
				todo.append([m, t[1], t[2]])
			elif most == bc:
				var m : Vector3 = (t[1] + t[2]) * 0.5
				todo.append([t[1], m, t[0]])
				todo.append([m, t[2], t[0]])
			else:
				var m : Vector3 = (t[2] + t[0]) * 0.5
				todo.append([t[2], m, t[1]])
				todo.append([m, t[0], t[1]])
	if any:
		collision_faces = out
		if keyed:
			surface_faces = out_keys


## Puts the collision faces' material keys on [param body] (WP-092): meta "surface_keys" and "surface_faces".
func mark_surfaces(body: Node) -> void:
	if surface_faces.size() * 3 == collision_faces.size():
		body.set_meta(&"surface_keys", surface_keys)
		body.set_meta(&"surface_faces", surface_faces)
