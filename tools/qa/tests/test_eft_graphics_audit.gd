extends "res://tools/qa/test_case.gd"
## WP-140: graphics audit of the Taipei region (story mode) with the playable Taipei 101 storeys loaded.
## - Flicker: no two overlapping surfaces facing the same way lie within GAP of each other (they z-fight:
##   without a reversed depth buffer the depth step is about 1 mm at 30 m and 12 mm at 100 m). Large
##   axis-aligned triangles of every mesh are compared; exact duplicates (which draw the same) are ignored.
## - Mipmaps: every texture on a 3D material (the scene's and the Taipei 101 library's) has mipmaps, or it
##   shimmers and sparkles at a distance.
## - Pop-in: nothing larger than POP_SIZE has a visibility range ending closer than POP_RANGE.
## Set EFT_AUDIT_DUMP=1 to print every finding.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const FLOORS := ["T:1", "P:1", "P:2", "K:-2", "K:-3", "T:33", "T:35", "T:88", "T:89", "T:91", "T:101", "T:102"]
const GAP := 0.005           # surfaces closer than this flicker beyond ~40 m
const MIN_AREA := 0.01       # triangles smaller than this are ignored (detail, not visible flicker)
const MIN_OVERLAP := 0.01    # overlap area (m²) that counts
const MIN_REPORT := 1.0      # total overlap of a pair (m²) that fails the check (smaller: noted as minor)
const CELL := 4.0            # 2D hash cell (m)
const POP_RANGE := 30.0
const POP_SIZE := 1.5
var SLOT := "qa_eft_gfx_%d" % OS.get_process_id()

# Triangle table (parallel arrays).
var _plane : PackedFloat32Array = []   # plane coordinate along the axis
var _poly : Array = []                 # PackedVector2Array in the other two axes
var _owner : PackedInt32Array = []    # index into _owners
var _mat : PackedInt64Array = []       # material instance id (0 = none)
var _key : PackedInt32Array = []       # axis * 2 + (normal sign > 0)
var _owners : Array[String] = []
var _ranges : Array[Vector2] = []    # per owner: visibility range begin, end (0 = no end)
var _invisible_overlap := {}          # material id -> true when two coplanar copies draw identically


func _material(mi: MeshInstance3D, s: int) -> Material:
	if mi.material_override:
		return mi.material_override
	var m := mi.get_surface_override_material(s)
	return m if m else mi.mesh.surface_get_material(s)


func _collect(root: Node) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.skeleton != NodePath("") and mi.get_node_or_null(mi.skeleton) is Skeleton3D:
			continue
		if mi.is_in_group(&"Player") or _under_player(mi):
			continue
		if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue   # only the sun sees it (DrawReach's shapes, KI-078)
		var xf := mi.global_transform
		var owner_i := _owners.size()
		_owners.append(String(root.get_path_to(mi)))
		_ranges.append(Vector2(mi.visibility_range_begin, mi.visibility_range_end))
		for s in mi.mesh.get_surface_count():
			if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arr := mi.mesh.surface_get_arrays(s)
			if arr.is_empty():
				continue
			var v : PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx : PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var m := _material(mi, s)
			var mid : int = m.get_instance_id() if m else 0
			if m and !_invisible_overlap.has(mid):
				var bm := m as BaseMaterial3D
				_invisible_overlap[mid] = bm != null and (bm.albedo_texture == null or (bm.uv1_triplanar and bm.uv1_world_triplanar)) and bm.normal_texture == null
			var count := idx.size() if idx.size() > 0 else v.size()
			var t := 0
			while t + 2 < count:
				var a := xf * v[idx[t] if idx.size() > 0 else t]
				var b := xf * v[idx[t + 1] if idx.size() > 0 else t + 1]
				var c := xf * v[idx[t + 2] if idx.size() > 0 else t + 2]
				t += 3
				var cr := (b - a).cross(c - a)
				var area := cr.length() * 0.5
				if area < MIN_AREA:
					continue
				var nrm := -cr / (area * 2.0)   # Godot's front faces wind clockwise: the cross product points inwards
				var ax := -1
				for i in 3:
					if absf(nrm[i]) > 0.9995:
						ax = i
				if ax < 0:
					continue
				var u := (ax + 1) % 3
				var w := (ax + 2) % 3
				_plane.append((a[ax] + b[ax] + c[ax]) / 3.0)
				_poly.append(PackedVector2Array([Vector2(a[u], a[w]), Vector2(b[u], b[w]), Vector2(c[u], c[w])]))
				_owner.append(owner_i)
				_mat.append(mid)
				_key.append(ax * 2 + (1 if nrm[ax] > 0.0 else 0))


func _under_player(n: Node) -> bool:
	var p := n.get_parent()
	while p:
		if p.is_in_group(&"Player"):
			return true
		p = p.get_parent()
	return false


## Pairs of overlapping same-facing triangles closer than GAP: {"A | B": [area, gap, point]}.
var _buckets := {}


func _coplanar() -> Dictionary:
	var buckets := _buckets   # Vector3i(key, plane cell, 0) -> Array of tri indices
	for i in _plane.size():
		var k := Vector3i(_key[i], floori(_plane[i] / GAP), 0)
		if !buckets.has(k):
			buckets[k] = []
		buckets[k].append(i)
	var found := {}
	for k in buckets:
		var tris : Array = buckets[k]
		var pool : Array = tris + buckets.get(Vector3i(k.x, k.y + 1, 0), [])
		if pool.size() < 2:
			continue
		var below := tris.size()   # pool[0..below) are in this bucket; pairs inside the next bucket are its own
		var grid := {}
		var big := []
		for x in pool.size():
			var r := _rect(_poly[pool[x]])
			if r.size.x > CELL * 16.0 or r.size.y > CELL * 16.0:
				big.append(x)
				continue
			for gx in range(floori(r.position.x / CELL), floori(r.end.x / CELL) + 1):
				for gy in range(floori(r.position.y / CELL), floori(r.end.y / CELL) + 1):
					var g := Vector2i(gx, gy)
					if !grid.has(g):
						grid[g] = []
					grid[g].append(x)
		for g in grid:
			var cell : Array = grid[g]
			for x in cell.size():
				for y in range(x + 1, cell.size()):
					var xi : int = cell[x]
					var yi : int = cell[y]
					if xi >= below and yi >= below:
						continue
					var ov := _rect(_poly[pool[xi]]).intersection(_rect(_poly[pool[yi]]))
					if Vector2i(floori(ov.position.x / CELL), floori(ov.position.y / CELL)) != g:
						continue   # counted in the cell where the overlap starts
					_test(pool[xi], pool[yi], found)
		for bx in big:
			for x in pool.size():
				if x == bx or (big.has(x) and x < bx) or (bx >= below and x >= below):
					continue
				_test(pool[bx], pool[x], found)
	return found


func _test(i: int, j: int, found: Dictionary) -> void:
	var gap := absf(_plane[i] - _plane[j])
	if gap >= GAP:
		return
	if !_rect(_poly[i]).intersects(_rect(_poly[j])) or !_both_drawn(_owner[i], _owner[j]):
		return
	if _same(_poly[i], _poly[j]) and gap < 0.0005:
		return   # an exact duplicate draws the same pixels
	if _mat[i] == _mat[j] and _invisible_overlap.get(_mat[i], false):
		return   # the same plain or world-mapped material: both draw the same colour
	var area := 0.0
	var at := Vector2.ZERO
	for q in Geometry2D.intersect_polygons(_poly[i], _poly[j]):
		area += _area(q)
		at = _centre(q)
	if area < MIN_OVERLAP:
		return
	var na := _owners[_owner[i]]
	var nb := _owners[_owner[j]]
	var name := ("%s | %s" % [na, nb]) if na <= nb else ("%s | %s" % [nb, na])
	if _owner[i] == _owner[j] and _mat[i] == _mat[j]:
		name += " (same surface)"
	name += " %s" % ["-x", "+x", "-y", "+y", "-z", "+z"][_key[i]]
	var e : Array = found.get(name, [0.0, gap, Vector3.ZERO, [], "%s / %s" % [_mat_name(_mat[i]), _mat_name(_mat[j])], "%s %s" % [_rect(_poly[i]), _rect(_poly[j])]])
	e[0] += area
	e[1] = minf(e[1], gap)
	var wp := _point(_key[i] / 2, maxf(_plane[i], _plane[j]) if _key[i] % 2 == 1 else minf(_plane[i], _plane[j]), at)
	if e[0] == area:
		e[2] = wp   # where the first overlap of this pair was seen
	if (e[3] as Array).size() < 6:
		var n := Vector3.ZERO
		n[_key[i] / 2] = 1.0 if _key[i] % 2 == 1 else -1.0
		(e[3] as Array).append([wp, n])
	found[name] = e


## False for LOD pairs: one is drawn only where the other is not (disjoint visibility ranges).
func _both_drawn(a: int, b: int) -> bool:
	var ra := _ranges[a]
	var rb := _ranges[b]
	if ra.y > 0.0 and ra.y <= rb.x:
		return false
	if rb.y > 0.0 and rb.y <= ra.x:
		return false
	return true


func _mat_name(id: int) -> String:
	var m := instance_from_id(id) as Material if id != 0 else null
	if m == null:
		return "none"
	if m.resource_name != "":
		return m.resource_name
	if m.resource_path != "":
		return m.resource_path.get_file()
	if m is BaseMaterial3D:
		return "#" + (m as BaseMaterial3D).albedo_color.to_html(false)
	return m.get_class()


## True when some sample of the overlap can be seen: a ray from 25 cm in front of it reaches the surface
## (within 2 cm), or meets no collider at all (visual-only surfaces). Overlaps covered by something
## standing on them, or inside walls, are hidden and harmless.
func _visible(space: PhysicsDirectSpaceState3D, samples: Array) -> bool:
	for sm in samples:
		var at : Vector3 = sm[0]
		var n : Vector3 = sm[1]
		if _against_opposite(at, n):
			continue
		if n.y < -0.5 and at.y > -0.1 and at.y < 0.4:
			continue   # an underside at street level can only be seen from under the street
		if n.y < -0.5:
			# A bottom face resting on a floor (furniture, fixtures) is never seen.
			var down := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.1, 0), at - Vector3(0, 0.05, 0)))
			if !down.is_empty() and absf(down.position.y - at.y) < 0.06:
				continue
			# Nor is an underside with no room under it (slab bottoms over the ground or a sealed storey).
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(at - Vector3(0, 0.05, 0), at - Vector3(0, 3.0, 0))).is_empty():
				continue
		# A face looking into a solid (the inside of a box collider) is never seen.
		var pq := PhysicsPointQueryParameters3D.new()
		pq.position = at + n * 0.05
		if !space.intersect_point(pq, 1).is_empty():
			continue
		var q := PhysicsRayQueryParameters3D.create(at + n * 0.25, at - n * 0.02)
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf((hit.position - at).dot(n)) < 0.02:
			return true
	return false


## True when a surface facing the other way lies in the same plane over [param at]: the face is pressed
## against it (a slab edge against a wall's inner face, a wall top against a ceiling) and cannot be seen.
func _against_opposite(at: Vector3, n: Vector3) -> bool:
	var ax := 0 if absf(n.x) > 0.5 else (1 if absf(n.y) > 0.5 else 2)
	var opp := ax * 2 + (0 if n[ax] > 0.0 else 1)
	var u := (ax + 1) % 3
	var w := (ax + 2) % 3
	var p2 := Vector2(at[u], at[w])
	for c in range(floori((at[ax] - 0.01) / GAP), floori((at[ax] + 0.01) / GAP) + 1):
		for t in _buckets.get(Vector3i(opp, c, 0), []):
			if absf(_plane[t] - at[ax]) < 0.01 and Geometry2D.point_is_inside_triangle(p2, _poly[t][0], _poly[t][1], _poly[t][2]):
				return true
	return false


func _point(ax: int, plane: float, c: Vector2) -> Vector3:
	var p := Vector3.ZERO
	p[ax] = plane
	p[(ax + 1) % 3] = c.x
	p[(ax + 2) % 3] = c.y
	return p


func _rect(p: PackedVector2Array) -> Rect2:
	var r := Rect2(p[0], Vector2.ZERO)
	r = r.expand(p[1])
	return r.expand(p[2])


func _same(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for v in a:
		var hit := false
		for w in b:
			if v.distance_squared_to(w) < 1e-6:
				hit = true
		if !hit:
			return false
	return true


func _centre(p: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for v in p:
		c += v
	return c / p.size()


func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	return absf(s) * 0.5


## Textures on 3D materials without mipmaps: [description].
func _no_mipmaps(mats: Array) -> Array:
	var out := []
	var done := {}
	for m in mats:
		var texs := []
		if m is BaseMaterial3D:
			for p in [BaseMaterial3D.TEXTURE_ALBEDO, BaseMaterial3D.TEXTURE_NORMAL, BaseMaterial3D.TEXTURE_ROUGHNESS,
					BaseMaterial3D.TEXTURE_METALLIC, BaseMaterial3D.TEXTURE_EMISSION, BaseMaterial3D.TEXTURE_AMBIENT_OCCLUSION]:
				texs.append((m as BaseMaterial3D).get_texture(p))
		elif m is ShaderMaterial:
			for u in (m as ShaderMaterial).shader.get_shader_uniform_list() if (m as ShaderMaterial).shader else []:
				var v = (m as ShaderMaterial).get_shader_parameter(u.name)
				if v is Texture2D:
					texs.append(v)
		for t in texs:
			if t == null or done.has(t.get_instance_id()):
				continue
			done[t.get_instance_id()] = true
			var ok := true
			if t is NoiseTexture2D:
				ok = (t as NoiseTexture2D).generate_mipmaps
			elif t is ImageTexture:
				var img := (t as ImageTexture).get_image()
				ok = img == null or img.has_mipmaps()
			elif t is CompressedTexture2D and t.resource_path != "":
				var imp := ConfigFile.new()
				if imp.load(t.resource_path + ".import") == OK:
					ok = bool(imp.get_value("params", "mipmaps/generate", false))
			if !ok:
				out.append("%s (%s on %s)" % [t.resource_path if t.resource_path != "" else t.get_class(), m.resource_path.get_file() if m.resource_path != "" else m.get_class(), String(m.resource_name)])
	return out


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene as TaipeiRegion
	var p := find_player()
	p.set_physics_process(false)
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	streamer.forced = FLOORS.duplicate()
	streamer.load_now(FLOORS)
	await frames(5)
	var dump := OS.get_environment("EFT_AUDIT_DUMP") == "1"

	# Flicker.
	var t0 := Time.get_ticks_msec()
	_collect(region)
	var found := _coplanar()
	var space := region.get_world_3d().direct_space_state
	var hidden := 0
	var minor := 0
	for n in found.keys():
		var e : Array = found[n]
		var mats := (e[4] as String).split(" / ")
		if !_visible(space, e[3]):
			found.erase(n)
			hidden += 1
		elif mats[0] == mats[1] or e[0] < MIN_REPORT:
			# The same material on both (only its texture pattern can shimmer) or a sliver: noted, not failed.
			found.erase(n)
			minor += 1
	var names := found.keys()
	names.sort_custom(func(a, b): return found[a][0] > found[b][0])
	var lines := []
	for n in names:
		var e : Array = found[n]
		lines.append("%.2f m² gap %.1f mm at %s facing %s: %s [%s]" % [e[0], e[1] * 1000.0, (e[2] as Vector3).snapped(Vector3.ONE * 0.1), e[3][0][1], n, e[4]])
	if dump:
		for l in lines:
			print("  FLICKER ", l)
		for n in names.slice(0, 12):
			print("  RECTS ", n, " ", found[n][5], " samples ", (found[n][3] as Array).map(func(x): return x[0]))
	check(found.is_empty(), "no visible overlapping same-facing surfaces closer than %.0f mm (%d triangles from %d meshes, %d floors loaded, %d ms; %d hidden and %d minor pairs ignored): %d pairs %s"
		% [GAP * 1000.0, _plane.size(), _owners.size(), streamer.loaded.size(), Time.get_ticks_msec() - t0, hidden, minor, found.size(), lines.slice(0, 8)])

	# Mipmaps.
	var mats := ShaderWarmup.collect(region).values()
	for k in T101Materials.ALL:
		mats.append(T101Materials.get_material(k))
	var bad := _no_mipmaps(mats)
	if dump:
		for b in bad:
			print("  NOMIP ", b)
	check(bad.is_empty(), "every texture on a 3D material has mipmaps (%d materials): %d without %s" % [mats.size(), bad.size(), bad.slice(0, 8)])

	# Pop-in.
	var pops := []
	for n in region.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if g.visibility_range_end <= 0.0 or g.visibility_range_end >= POP_RANGE:
			continue
		var size := g.get_aabb().size.length()
		if size > POP_SIZE:
			pops.append("%s (%.1f m, ends %.0f m)" % [region.get_path_to(g), size, g.visibility_range_end])
	if dump:
		for l in pops:
			print("  POP ", l)
	check(pops.is_empty(), "nothing larger than %.1f m disappears closer than %.0f m: %d %s" % [POP_SIZE, POP_RANGE, pops.size(), pops.slice(0, 8)])
	streamer.forced = []
	CogitoSceneManager.delete_save_slot(SLOT)
