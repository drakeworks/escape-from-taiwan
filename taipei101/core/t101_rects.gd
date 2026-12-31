class_name T101Rects
## Small rectangle algebra for floor plates (XZ plane, Rect2 with position = min corner, y = z).
## Used to build slabs with holes (shafts, atrium voids, ramps) as a set of plain rectangles.


## Tiles covering [param outer] minus every rect in [param holes]. Rows of equal cells are merged.
static func subtract(outer: Rect2, holes: Array) -> Array[Rect2]:
	var xs := [outer.position.x, outer.end.x]
	var zs := [outer.position.y, outer.end.y]
	var clipped : Array[Rect2] = []
	for h in holes:
		var c : Rect2 = (h as Rect2).intersection(outer)
		if c.has_area():
			clipped.append(c)
			xs.append_array([c.position.x, c.end.x])
			zs.append_array([c.position.y, c.end.y])
	xs = _unique_sorted(xs)
	zs = _unique_sorted(zs)
	var result : Array[Rect2] = []
	for j in zs.size() - 1:
		var run_start := -1
		for i in xs.size():
			var free := false
			if i < xs.size() - 1:
				var cx : float = (xs[i] + xs[i + 1]) * 0.5
				var cz : float = (zs[j] + zs[j + 1]) * 0.5
				free = true
				for c in clipped:
					if c.has_point(Vector2(cx, cz)) and cx > c.position.x and cz > c.position.y:
						free = false
						break
			if free and run_start < 0:
				run_start = i
			elif !free and run_start >= 0:
				result.append(Rect2(xs[run_start], zs[j], xs[i] - xs[run_start], zs[j + 1] - zs[j]))
				run_start = -1
	return _merge_vertical(result)


static func _unique_sorted(a: Array) -> Array:
	a.sort()
	var out := []
	for v in a:
		if out.is_empty() or absf(v - out[-1]) > 0.001:
			out.append(v)
	return out


static func _merge_vertical(rects: Array[Rect2]) -> Array[Rect2]:
	var out : Array[Rect2] = []
	for r in rects:
		var merged := false
		for i in out.size():
			var o := out[i]
			if absf(o.position.x - r.position.x) < 0.001 and absf(o.size.x - r.size.x) < 0.001 and absf(o.end.y - r.position.y) < 0.001:
				out[i] = Rect2(o.position, Vector2(o.size.x, o.size.y + r.size.y))
				merged = true
				break
		if !merged:
			out.append(r)
	return out


## Rect from min/max corners.
static func mm(x0: float, z0: float, x1: float, z1: float) -> Rect2:
	return Rect2(minf(x0, x1), minf(z0, z1), absf(x1 - x0), absf(z1 - z0))


## Horizontal slab (top at [param y]) covering [param r], [param thick] deep, into [param kit].
static func slab(kit: MeshKit, key: String, r: Rect2, y: float, thick: float, underside_key := "") -> void:
	var c := Vector3(r.get_center().x, y - thick * 0.5, r.get_center().y)
	if underside_key == "":
		kit.box(key, c, Vector3(r.size.x, thick, r.size.y))
		return
	var p := [Vector3(r.position.x, y, r.position.y), Vector3(r.end.x, y, r.position.y),
		Vector3(r.end.x, y, r.end.y), Vector3(r.position.x, y, r.end.y)]
	kit.face(key, p, Vector3.UP)
	var q := []
	for v in p:
		q.append(v - Vector3(0, thick, 0))
	kit.face(underside_key, q, Vector3.DOWN)
