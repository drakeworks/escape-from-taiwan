extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-250: bakes the walkable ground of Taipei's streets between its sites (StreetNav) and saves it to StreetNav.FILE, which the game loads. Until then the sites
## were islands and nobody could ever be on the streets between them. Run again whenever something solid on those streets changes (test_eft_street_danger fails then):
## godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/navmesh/bake_taipei_streets.gd
##
## The whole city is too much for one bake (2.4 M triangles), so only the ground along the corridors goes in, up to HIGH. Over the ground the sites have a mesh of their own
## for lies a plate too low to walk under, so the two never overlap. Where they meet, the places to walk over are written down (StreetNav.seams).
## Lamp posts, trunks and bins are left out: each would make six polygons, and who bumps into one slides round it.

const CELL := 0.25
const TILE := 16.0
const LOW := -0.8
const HIGH := 3.0
const PLATE := 1.25            # a ceiling this low over ground that is a site's
const SEAM_EVERY := 4.0
const SEAM_REACH := 4.0
const THIN := 0.75             # m across: narrower things are left out
## Along the roads (x, z, and how far to either side).
const CORRIDORS := [
	[30.0, [Vector2(-700, 75), Vector2(700, 75)]],                                          # Xinyi Road, end to end
	[30.0, [Vector2(-520, -700), Vector2(-520, 210)]],                                      # Keelung Road
	[24.0, [Vector2(-205, -140), Vector2(-205, 290)]],                                      # Shifu Road, past the hospital
	[24.0, [Vector2(-205, 196), Vector2(0, 196)]],                                          # the way south of Xinyi South
	[24.0, [Vector2(80, -140), Vector2(80, 200)]],                                          # Songzhi Road
	[24.0, [Vector2(-205, -125), Vector2(80, -125)]],                                       # Songshou Road
	[30.0, [Vector2(0, 45), Vector2(66, 0)]],                                               # the tower's plaza
	[24.0, [Vector2(315, 75), Vector2(315, -110)]],                                         # Songren Road to the lab
	[16.0, [Vector2(-4, 96), Vector2(-4, 196)]], [16.0, [Vector2(-112, 96), Vector2(-112, 196)]],   # round Xinyi South
]


func _wanted() -> Dictionary:
	var out := {}
	for c in CORRIDORS:
		var w : float = c[0]
		for i in c[1].size() - 1:
			var a : Vector2 = c[1][i]
			var b : Vector2 = c[1][i + 1]
			var n := maxi(1, ceili(a.distance_to(b) / 4.0))
			for s in n + 1:
				var p := a.lerp(b, float(s) / n)
				for ix in range(floori((p.x - w) / TILE), floori((p.x + w) / TILE) + 1):
					for iz in range(floori((p.y - w) / TILE), floori((p.y + w) / TILE) + 1):
						out[Vector2i(ix, iz)] = true
	return out


func run() -> void:
	StreetNav.use = false
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(RegionManager.get_definition(&"taipei").scene_path)
	await wait_for_scene("TaipeiRegion", 90.0)
	var root := get_tree().current_scene as Node3D
	MissionManager.set_flag(TaipeiStoryBoundary.OPEN_FLAG, true)      # the play area's walls are gone
	await seconds(6.0)
	check(root.story_boundary.is_open, "the play area is open")
	var map := root.get_world_3d().navigation_map
	print("STREETS %d thin things left out" % _leave_out_thin(root))
	var nm := StreetNav.blank()
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, root)
	var verts := src.get_vertices()
	var ids := src.get_indices()
	var want := _wanted()
	print("STREETS parsed %d triangles" % (ids.size() / 3))
	# Only what is low; the ground itself only along the roads, but every wall (a house whose far side is missing would be ground inside).
	var keep := PackedVector3Array()
	for t in range(0, ids.size(), 3):
		var a := _v(verts, ids[t])
		var b := _v(verts, ids[t + 1])
		var c := _v(verts, ids[t + 2])
		if minf(a.y, minf(b.y, c.y)) > HIGH or maxf(a.y, maxf(b.y, c.y)) < LOW:
			continue
		if maxf(a.y, maxf(b.y, c.y)) - minf(a.y, minf(b.y, c.y)) > 0.3:
			keep.append_array(PackedVector3Array([a, c, b]))
			continue
		var lo := Vector2(minf(a.x, minf(b.x, c.x)), minf(a.z, minf(b.z, c.z)))
		var hi := Vector2(maxf(a.x, maxf(b.x, c.x)), maxf(a.z, maxf(b.z, c.z)))
		if hi.x - lo.x > 90.0 or hi.y - lo.y > 90.0:      # the city's big ground slabs: cut to the tiles wanted
			_cut_up([a, c, b], want, keep)        # (add_faces turns each triangle round)
			continue
		var hit := false
		for ix in range(floori(lo.x / TILE), floori(hi.x / TILE) + 1):
			for iz in range(floori(lo.y / TILE), floori(hi.y / TILE) + 1):
				if want.has(Vector2i(ix, iz)): hit = true
		if hit:
			keep.append_array(PackedVector3Array([a, c, b]))
	print("STREETS kept %d triangles" % (keep.size() / 3))
	# A plate over what the sites have already.
	var plates := 0
	for r in NavigationServer3D.map_get_regions(map):
		var o := instance_from_id(NavigationServer3D.region_get_owner_id(r)) as NavigationRegion3D
		if o == null or o.navigation_mesh == null:
			continue
		var vs := o.navigation_mesh.get_vertices()
		for i in o.navigation_mesh.get_polygon_count():
			var poly := o.navigation_mesh.get_polygon(i)
			var pts := []
			for k in poly: pts.append(o.global_transform * vs[k])
			if pts.any(func(q): return q.y < LOW or q.y > 2.0):
				continue
			for k in range(1, pts.size() - 1):
				for three in [[pts[0], pts[k], pts[k + 1]], [pts[0], pts[k + 1], pts[k]]]:
					for q in three: keep.append(Vector3(q.x, PLATE, q.z))
			plates += 1
	print("STREETS %d plates over the sites' own ground" % plates)
	var few := NavigationMeshSourceGeometryData3D.new()
	few.add_faces(keep, Transform3D.IDENTITY)
	nm.filter_baking_aabb = AABB(Vector3(-700, LOW - 0.5, -700), Vector3(1400, HIGH - LOW + 0.5, 1400))
	var t0 := Time.get_ticks_msec()
	NavigationServer3D.bake_from_source_geometry_data(nm, few)
	print("STREETS baked %d polygons in %.1f s" % [nm.get_polygon_count(), (Time.get_ticks_msec() - t0) / 1000.0])
	var out := StreetNav.tidy_up(nm, PLATE - 0.3, Vector3(-300, 0, 75))
	NavigationAutoBaker.tidy(out, Transform3D.IDENTITY, map)
	_seams(out, root, map)
	StreetNav.remember(out)
	var l : PackedVector3Array = out.get_meta(&"seams")
	print("STREETS %d polygons, %d ways over to %s" % [out.get_polygon_count(), l.size() / 2, out.get_meta(&"sites")])
	if OS.get_environment("DRAW") != "":      # for a picture of it: corners in x, z
		var vs2 := out.get_vertices()
		for i in out.get_polygon_count():
			print("POLY " + " ".join(Array(out.get_polygon(i)).map(func(k): return "%.2f %.2f" % [vs2[k].x, vs2[k].z])))
		for i in range(0, l.size(), 2): print("LINK %.2f %.2f %.2f %.2f" % [l[i].x, l[i].z, l[i + 1].x, l[i + 1].z])
	check(out.get_polygon_count() > 100, "there is ground on the streets")
	check(ResourceSaver.save(out, StreetNav.FILE, ResourceSaver.FLAG_COMPRESS) == OK, "saved")
	StreetNav.use = true


static func _v(v: PackedFloat32Array, i: int) -> Vector3:
	return Vector3(v[i * 3], v[i * 3 + 1], v[i * 3 + 2])


## A big triangle, as the pieces of it that lie in tiles wanted.
func _cut_up(tri: Array, want: Dictionary, keep: PackedVector3Array) -> void:
	var clip := load("res://tools/qa/tests/test_eft_city_routes.gd")
	for k : Vector2i in want:
		var poly := tri.duplicate()
		for side in [[0, k.x * TILE, 1.0], [0, (k.x + 1) * TILE, -1.0], [2, k.y * TILE, 1.0], [2, (k.y + 1) * TILE, -1.0]]:
			poly = clip._clip_side(poly, side[0], side[1], side[2])
			if poly.size() < 3: break
		for i in range(1, poly.size() - 1):
			keep.append_array(PackedVector3Array([poly[0], poly[i], poly[i + 1]]))


## Where the streets' ground meets a site's: a place to walk over every few metres of the seam, if nothing stands between.
func _seams(nm: NavigationMesh, root: Node3D, map: RID) -> void:
	var vs := nm.get_vertices()
	var seen := {}
	for i in nm.get_polygon_count():
		var p := nm.get_polygon(i)
		for k in p.size():
			var key := Vector2i(mini(p[k], p[(k + 1) % p.size()]), maxi(p[k], p[(k + 1) % p.size()]))
			seen[key] = int(seen.get(key, 0)) + 1
	var out := PackedVector3Array()
	var of := PackedInt32Array()
	var sites := PackedStringArray()
	var space := root.get_world_3d().direct_space_state
	var body := CapsuleShape3D.new()
	body.radius = 0.45         # (a brute has to pass)
	body.height = 1.3
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = body
	for key : Vector2i in seen:
		if seen[key] != 1: continue
		var a := vs[key.x]
		var b := vs[key.y]
		var n := maxi(1, ceili(a.distance_to(b) / 1.0))
		for s in n + 1:
			var at := a.lerp(b, float(s) / n)
			var to := NavigationServer3D.map_get_closest_point(map, at)
			if Vector2(to.x - at.x, to.z - at.z).length() > SEAM_REACH or absf(to.y - at.y) > 0.6: continue
			var near := false
			for i in range(0, out.size(), 2):
				if out[i].distance_to(at) < SEAM_EVERY: near = true; break
			if near: continue
			q.transform = Transform3D(Basis(), at + Vector3(0, 0.75, 0))
			q.motion = to - at
			if !space.intersect_shape(q, 1).is_empty() or space.cast_motion(q)[0] < 1.0: continue
			var o := instance_from_id(NavigationServer3D.region_get_owner_id(NavigationServer3D.map_get_closest_point_owner(map, to))) as Node
			var site := String(root.get_path_to(o))
			if !(site in sites): sites.append(site)
			out.append_array(PackedVector3Array([at, to]))
			of.append(sites.find(site))
	# A site's ground may lie in pieces of its own (the station's stairs, and the strip of road above it): which of its seams lead to the same one.
	var part := PackedInt32Array()
	var heads := []                # [a seam, its site, its part]
	for i in of.size():
		var found := -1
		for h in heads:
			if h[1] == of[i]:
				var w := NavigationServer3D.map_get_path(map, out[i * 2 + 1], out[h[0] * 2 + 1], true)
				if !w.is_empty() and w[-1].distance_to(out[h[0] * 2 + 1]) < 1.0:
					found = h[2]
					break
		if found < 0:
			found = heads.filter(func(h): return h[1] == of[i]).size()
			heads.append([i, of[i], found])
		part.append(found)
	print("STREETS pieces: %s" % [heads.map(func(h): return "%s %d at %s (%d)" % [sites[h[1]].get_slice("/", 0), h[2], out[h[0] * 2 + 1].snapped(Vector3.ONE), range(of.size()).filter(func(i): return of[i] == h[1] and part[i] == h[2]).size()])])
	nm.set_meta(&"seam_part", part)
	nm.set_meta(&"seams", out)
	nm.set_meta(&"seam_of", of)
	nm.set_meta(&"sites", sites)


## Takes what is no wider than THIN out of the collision (this run only).
func _leave_out_thin(root: Node) -> int:
	var n := 0
	for c in root.find_children("*", "CollisionShape3D", true, false):
		var shape := (c as CollisionShape3D).shape
		var size := Vector3(9, 9, 9)
		if shape is BoxShape3D: size = (shape as BoxShape3D).size * (c as Node3D).global_basis.get_scale()
		elif shape is CylinderShape3D: size = Vector3(shape.radius * 2.0, shape.height, shape.radius * 2.0)
		elif shape is CapsuleShape3D: size = Vector3(shape.radius * 2.0, shape.height, shape.radius * 2.0)
		if maxf(size.x, size.z) < THIN and c.get_parent() is StaticBody3D:
			(c as CollisionShape3D).disabled = true
			n += 1
	return n
