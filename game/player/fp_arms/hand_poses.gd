class_name HandPoses
extends RefCounted
## WP-147 (D-213), WP-220: how a hand closes round an item's handle. The handle is read from the item's own model: the smallest mesh part that holds the grip point is the
## handle; its long axis says how it is held (along the weapon: a fist; upright: a grip, with the first finger along the frame on a gun), its cross-section how thick it is. An
## item can name its poses instead (meta fp_hand_pose, fp_hand_pose_l). Works on the mesh's bounds (primitive and imported meshes alike), so no model needs marking up.
## [constant GRIPS] is worked out by tools/assets/powers/fit_grips.py on the very arm that is shown.

## Fists by name, and the handle radius each stands for.
const FIST_RADIUS := {&"thin": 0.0135, &"medium": 0.019, &"thick": 0.026}
## In the hand's own space (wrist at the origin, fingers to -Z, its back +Y, the thumb on -X): the handle's middle, its axis towards the thumb's side, and the fingers' joints
## (PowerHands.POSES has the same five numbers a finger). By the handle's radius in metres; and round the upright grip of a pistol.
const GRIPS := {
	0.0100: {"at": Vector3(0.0040, -0.0265, -0.0795), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[46, 86, 36, -4, 0], [70, 84, 48, -1, 0], [76, 70, 62, 3, 0], [72, 58, 48, 8, 0], [11, 31.2, 1.7, 8.1, 15.5]]},
	0.0135: {"at": Vector3(0.0040, -0.0301, -0.0804), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[40, 74, 36, -4, 0], [64, 72, 46, -1, 0], [68, 60, 54, 3, 0], [64, 44, 50, 8, 0], [8.1, 34.7, 4.8, 7.3, -0.8]]},
	0.0170: {"at": Vector3(0.0040, -0.0336, -0.0813), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[36, 62, 36, -4, 0], [58, 60, 48, -1, 0], [62, 50, 52, 3, 0], [56, 38, 42, 8, 0], [22, 7.1, 2.7, 11.8, -2.9]]},
	0.0200: {"at": Vector3(0.0040, -0.0370, -0.0820), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[34, 48, 44, -4, 0], [54, 48, 52, -1, 0], [58, 40, 52, 3, 0], [52, 28, 44, 8, 0], [26.5, 2.3, 1, 15.8, -0.9]]},
	0.0230: {"at": Vector3(0.0040, -0.0400, -0.0828), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[32, 38, 48, -4, 0], [50, 42, 50, -1, 0], [54, 34, 50, 3, 0], [48, 20, 46, 8, 0], [25.6, 5.9, 0.7, 19.8, 0]]},
	0.0265: {"at": Vector3(0.0040, -0.0435, -0.0836), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[28, 36, 36, -4, 0], [46, 34, 50, -1, 0], [50, 26, 50, 3, 0], [42, 22, 32, 8, 0], [20.6, 8.9, 9.5, 24, 0.2]]},
	0.0310: {"at": Vector3(0.0040, -0.0480, -0.0848), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[26, 26, 36, -4, 0], [42, 26, 48, -1, 0], [44, 24, 40, 3, 0], [38, 14, 34, 8, 0], [26.2, 0, 0.7, 28.2, 0.2]]},
	0.0360: {"at": Vector3(0.0040, -0.0533, -0.0860), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[24, 16, 38, -4, 0], [38, 18, 46, -1, 0], [40, 18, 36, 3, 0], [34, 10, 28, 8, 0], [24.1, 9.9, 2, 34.4, -0.5]]},
	0.0450: {"at": Vector3(0.0040, -0.0622, -0.0883), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[20, 10, 28, -4, 0], [32, 12, 36, -1, 0], [34, 10, 32, 3, 0], [26, 12, 16, 8, 0], [21.9, 0, 0, 40, -0.2]]},
	0.0580: {"at": Vector3(0.0040, -0.0755, -0.0915), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[14, 12, 8, -4, 0], [24, 12, 18, -1, 0], [26, 8, 20, 3, 0], [20, 8, 8, 8, 0], [11.7, 2.3, 17.4, 40, -42.6]]},
	0.0750: {"at": Vector3(0.0040, -0.0923, -0.0958), "axis": Vector3(-0.9397, 0.0000, -0.3420), "fingers": [[8, 10, 8, -4, 0], [18, 8, 12, -1, 0], [18, 8, 12, 3, 0], [12, 8, 8, 8, 0], [-2.8, 10.3, 55.8, 0.8, 42.5]]},
	&"grip": {"at": Vector3(0.0080, -0.0327, -0.0700), "axis": Vector3(-0.9781, 0.0000, -0.2079), "fingers": [[44, 66, 28, -4, 0], [60, 62, 48, -1, 0], [60, 52, 58, 3, 0], [46, 52, 18, 7, 0], [8.3, 46.7, 27.8, 40, 32.6]]},
	&"trigger": {"at": Vector3(0.0080, -0.0327, -0.0700), "axis": Vector3(-0.9781, 0.0000, -0.2079), "fingers": [[16, 26, 14, 7, 0], [60, 62, 48, -1, 0], [60, 52, 58, 3, 0], [46, 52, 18, 7, 0], [5.9, 22.4, 30.9, 33.3, 26.6]]},
}
## A handle within this angle of upright (the model's Y) is held like a pistol grip.
const UPRIGHT_DOT := 0.6
## Guns (RangedWieldable) held without a trigger.
const NO_TRIGGER := [&"weapon.slingshot"]
## The handle at [param point] (in [param model]'s space): {radius, axis (model space, unit), part}; or an empty
## dictionary when no part holds the point. Box-like parts: the long side is the axis; the radius is the mean of
## the other two half-sides, a little out for the corners.
static func handle_at(model: Node3D, point: Vector3, margin := 0.008) -> Dictionary:
	# A built model is one mesh and says itself where its handles are (WP-200): markers with a size.
	var marked := false
	for n : Marker3D in model.find_children("Handle*", "Marker3D", true, false):
		if n.has_meta(&"size"):
			marked = true
			var sz : Vector3 = n.get_meta(&"size")
			if AABB(sz * -0.5, sz).grow(margin).has_point(_rel(n, model).affine_inverse() * point):
				return _as_handle(sz, bool(n.get_meta(&"round", false)), _rel(n, model).basis, n.name)
	if marked:
		return {}
	var best := {}
	var best_vol := INF
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or !m.visible:
			continue
		var t := _rel(m, model)
		var local := t.affine_inverse() * point
		var box := m.mesh.get_aabb()
		if !box.grow(margin).has_point(local):
			continue
		var vol := box.size.x * box.size.y * box.size.z
		if vol >= best_vol:
			continue
		best_vol = vol
		best = _as_handle(box.size, m.mesh is CylinderMesh or m.mesh is CapsuleMesh, t.basis, m.name)
	return best


static var _sections := {}

## How thick [param model] is at [param point] across [param axis] (model space): {radius, centre}, read from its triangles; empty when the point lies in nothing.
## For a hand laid where no handle is marked: a fore-end, the body of an extinguisher. Read once for each place.
static func section_at(model: Node3D, point: Vector3, axis: Vector3) -> Dictionary:
	var id := [model.scene_file_path if model.scene_file_path != "" else str(model.get_instance_id()), point.snapped(Vector3.ONE * 0.002), axis.snapped(Vector3.ONE * 0.02)]
	if _sections.has(id):
		return _sections[id]
	const RAYS := 16
	var u := axis.cross(Vector3.UP if absf(axis.y) < 0.8 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var dirs := []
	for k in RAYS:
		dirs.append(Vector2.from_angle(TAU * k / RAYS))
	var sums := PackedVector2Array()       # by ray: the way out, over the three cuts
	sums.resize(RAYS)
	var counts := PackedInt32Array()
	counts.resize(RAYS)
	for cut in [-0.025, 0.0, 0.025]:
		var hits := []                     # by ray: [distance, out (1) or in (-1)]
		for k in RAYS:
			hits.append([])
		for mi : MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null or !mi.visible:
				continue
			var t := _rel(mi, model)
			var f := mi.mesh.get_faces()
			var o : Vector3 = t.affine_inverse() * (point + axis * float(cut))
			var n := (t.basis.inverse() * axis).normalized()
			for i in range(0, f.size(), 3):
				var da := (f[i] - o).dot(n)
				var db := (f[i + 1] - o).dot(n)
				var dc := (f[i + 2] - o).dot(n)
				if (da > 0.0) == (db > 0.0) and (db > 0.0) == (dc > 0.0):
					continue
				var ends := []
				for e in [[i, i + 1, da, db], [i + 1, i + 2, db, dc], [i + 2, i, dc, da]]:
					if (e[2] > 0.0) != (e[3] > 0.0):
						var q : Vector3 = t * f[e[0]].lerp(f[e[1]], e[2] / (e[2] - e[3])) - point
						ends.append(Vector2(q.dot(u), q.dot(v)))
				var face := t.basis * (f[i + 2] - f[i]).cross(f[i + 1] - f[i])      # Godot's front faces go round clockwise
				var out := Vector2(face.dot(u), face.dot(v))
				for k in RAYS:
					var x = Geometry2D.segment_intersects_segment(Vector2.ZERO, (dirs[k] as Vector2) * 0.25, ends[0], ends[1])
					if x != null:
						hits[k].append([(x as Vector2).length(), 1 if out.dot(dirs[k]) > 0.0 else -1])
		for k in RAYS:
			var deep := 0
			for h in hits[k]:
				deep += h[1]               # as many solids hold the point as there are ways out without a way in
			if deep <= 0:
				continue
			hits[k].sort_custom(func(a, b): return a[0] < b[0])
			for h in hits[k]:
				deep -= h[1]
				if deep <= 0:
					sums[k] += (dirs[k] as Vector2) * float(h[0])
					counts[k] += 1
					break
	var mid := Vector2.ZERO
	var rim := []
	for k in RAYS:
		if counts[k] > 0:
			rim.append(sums[k] / counts[k])
			mid += rim[-1]
	var got := {}
	if rim.size() >= RAYS / 2:
		mid /= rim.size()
		var a := Vector3.ZERO                  # the circle nearest to the rim (least squares): x², xy, y² about the mean...
		var c := Vector2.ZERO                  # ...and the cubes
		for x : Vector2 in rim:
			var d := x - mid
			a += Vector3(d.x * d.x, d.x * d.y, d.y * d.y)
			c += d * d.length_squared() * 0.5
		var det := a.x * a.z - a.y * a.y
		if absf(det) > 1e-14:
			mid += Vector2(c.x * a.z - c.y * a.y, c.y * a.x - c.x * a.y) / det
		var r := 0.0
		for x in rim:
			r += (x - mid).length() / rim.size()
		got = {"radius": r, "centre": point + u * mid.x + v * mid.y}
	_sections[id] = got
	return got


static func _as_handle(sz: Vector3, round_part: bool, turned: Basis, part: String) -> Dictionary:
	var long := 0 if sz.x >= sz.y and sz.x >= sz.z else (1 if sz.y >= sz.z else 2)
	var other := []
	for k in 3:
		if k != long:
			other.append(sz[k] * 0.5)
	var axis := Vector3.ZERO
	axis[long] = 1.0
	var r : float = (other[0] + other[1]) * 0.5 * (1.0 if round_part else 1.12)
	return {"radius": r, "axis": (turned * axis).normalized(), "part": part}


## The fist for a handle of radius [param r]: the nearest of FIST_RADIUS.
static func fist_for(r: float) -> StringName:
	var best := &"medium"
	for k in FIST_RADIUS:
		if absf(FIST_RADIUS[k] - r) < absf(FIST_RADIUS[best] - r):
			best = k
	return best


## The pose for a handle: a fist by size, or round an upright one a grip (a trigger on a gun). No part at the
## grip: a gun's right hand is at the stock's wrist on the trigger; anything else gets the middle fist.
static func pose_for(handle: Dictionary, gun: bool, right: bool) -> StringName:
	if handle.is_empty():
		return &"trigger" if gun and right else &"medium"
	var up := absf((handle.axis as Vector3).dot(Vector3.UP)) > UPRIGHT_DOT
	if up and right:
		return &"trigger" if gun else &"grip"
	return fist_for(handle.radius)


## The poses for [param w] (a wieldable with a CatalogVisual "visual"): {R, L}. [param left_point] is the left
## hand's grip (global) or null.
static func for_wieldable(w: Node3D, left_point: Variant) -> Dictionary:
	var out := {&"R": &"medium", &"L": &"medium"}
	if w.has_meta(&"fp_hand_pose"):
		out[&"R"] = StringName(w.get_meta(&"fp_hand_pose"))
	if w.has_meta(&"fp_hand_pose_l"):
		out[&"L"] = StringName(w.get_meta(&"fp_hand_pose_l"))
	var v := w.get("visual") as CatalogVisual
	if v == null or v.model == null:
		return out
	var id := v.catalog_id
	var gun := w is RangedWieldable and !(id in NO_TRIGGER)
	var g := v.socket(&"grip")
	if g and !w.has_meta(&"fp_hand_pose"):
		out[&"R"] = pose_for(handle_at(v.model, v.model.to_local(g.global_position)), gun, true)
	if left_point != null and !w.has_meta(&"fp_hand_pose_l"):
		out[&"L"] = pose_for(handle_at(v.model, v.model.to_local(left_point as Vector3)), gun, false)
	return out


## The hand round a handle: an entry of GRIPS; a fist between the two radii nearest to [param radius].
static func grip(pose: StringName, radius: float) -> Dictionary:
	if GRIPS.has(pose):
		return GRIPS[pose]
	var rs := GRIPS.keys().filter(func(k): return k is float)
	var r := clampf(radius, rs[0], rs[-1])
	for i in range(1, rs.size()):
		if r <= rs[i]:
			var a : Dictionary = GRIPS[rs[i - 1]]
			var b : Dictionary = GRIPS[rs[i]]
			var k : float = (r - rs[i - 1]) / (rs[i] - rs[i - 1])
			var f := []
			for n in 5:
				var row := []
				for j in 5:
					row.append(lerpf(a.fingers[n][j], b.fingers[n][j], k))
				f.append(row)
			return {"at": (a.at as Vector3).lerp(b.at, k), "axis": a.axis, "fingers": f}
	return GRIPS[rs[-1]]


## The handles of [param w] at its two grips, {R, L}: {pose, radius, axis (global; a fist's towards [param tip], a grip's up the weapon),
## at (global: the handle's middle there)}.
static func handles(w: Node3D, right: Variant, left: Variant, tip: Variant) -> Dictionary:
	var poses := for_wieldable(w, left)
	var out := {}
	var v := w.get("visual") as CatalogVisual
	var up := w.global_transform.basis.y.normalized()
	var ahead : Vector3 = ((tip as Vector3) - (right as Vector3)).normalized() if tip != null and right != null else -w.global_transform.basis.z.normalized()
	for side in [&"R", &"L"]:
		var p : Variant = right if side == &"R" else left
		var pose : StringName = poses[side]
		var h := handle_at(v.model, v.model.to_local(p as Vector3)) if v and v.model and p != null else {}
		var upright := pose in [&"grip", &"trigger"]
		var axis := up if upright else ahead
		if !h.is_empty():
			var a := (v.model.global_transform.basis * (h.axis as Vector3)).normalized()
			if absf(a.dot(axis)) > 0.55:         # a part that lies quite another way is not what the hand closes round
				axis = a if a.dot(axis) > 0.0 else -a
		var r : float = h.radius if !h.is_empty() else FIST_RADIUS.get(pose, 0.019)
		if !upright and w.has_meta(&"fp_hand_pose" if side == &"R" else &"fp_hand_pose_l"):
			r = FIST_RADIUS.get(pose, r)
		var at : Variant = p
		if h.is_empty() and !upright and v and v.model and p != null:
			var to := v.model.global_transform
			var cut := section_at(v.model, v.model.to_local(p as Vector3), (to.basis.inverse() * axis).normalized())
			if !cut.is_empty():
				r = float(cut.radius) * to.basis.get_scale().x
				at = to * (cut.centre as Vector3)
		out[side] = {"pose": pose, "radius": r, "axis": axis, "at": at}
	return out


static func _rel(n: Node, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != null and n != top:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t
