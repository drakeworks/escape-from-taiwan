extends "res://tools/qa/test_case.gd"
## WP-159 (KI-045): Taipei's streets between its sites. The whole city is too big to bake for the player in one go
## (2.4 M source triangles, minutes), so a player-size navigation mesh is baked in tiles along the main roads only
## (the corridors below, which name no route: they only say which ground is baked), on a map of its own, and the
## paths are searched on it:
## - from Xinyi South (where a story starts) to each site's start on the street (the same starts as
##   test_eft_region_routes, whose site meshes carry on from there), to each road exit and to each arrival;
## - the region is loaded in story mode, as the player meets it, with every door open, and Act 1 marked done: the
##   play area's walls (TaipeiStoryBoundary) stand until then (checked first), with only the MRT and the east plaza
##   inside them.
## A path counts when both ends lie on the mesh near the point asked for and the path ends at the target's mesh point.

const T := 32.0          # tile size (m)
const Y0 := -4.0         # tiles' height range: the streets, kerbs, stairs' tops and forecourts
const Y1 := 14.0
const REACH := 20.0      # tiles within this distance of a corridor are baked
const NEAR := 2.5        # a start or target must be within this of the mesh
const END_TOL := 1.0
const MARGIN := 1.0      # each tile is baked this much wider, then cut back

## Corridors (polylines in x, z) along the roads (T101SiteLayout.ROADS) and into each site's street.
const CORRIDORS := [
	[Vector2(-40, 150), Vector2(-40, 75)],                                         # Lane A north to Xinyi Road
	[Vector2(-700, 75), Vector2(700, 75)],                                          # Xinyi Road, end to end
	[Vector2(-520, -700), Vector2(-520, 160)],                                      # Keelung Road
	[Vector2(-520, -10), Vector2(-640, -10)],                                       # into the night market
	[Vector2(-520, 153), Vector2(-670, 153)],                                       # Anhe's lane
	[Vector2(315, 75), Vector2(315, -30), Vector2(338, -30)],                       # Songren Road to the lab's street
	[Vector2(-205, 75), Vector2(-205, 204), Vector2(-150, 204)],                    # Shifu Road to the hospital
	[Vector2(-40, 150), Vector2(-40, 204), Vector2(-150, 204)],                     # south from Xinyi South to the hospital
	[Vector2(-185, 75), Vector2(-185, 101)],                                        # the MRT entrance
	[Vector2(80, 75), Vector2(80, 0), Vector2(56, 0)],                              # Songzhi Road to the east plaza
]

var report := {}


func _targets(root: Node) -> Array:
	var out := []
	var starts : Dictionary = load("res://tools/qa/tests/test_eft_region_routes.gd").site_starts()
	for k in starts:
		if k != "XinyiSouth":
			out.append(["site", k, starts[k]])
	for e in get_tree().get_nodes_in_group(&"travel_exits"):
		if root.is_ancestor_of(e):
			out.append(["exit", String(e.name), (e as Node3D).global_position])
	for c in root.get("connectors"):
		if String(c.name) != "XinyiSouthSafehouse":
			out.append(["arrival", String(c.name), (c as Node3D).global_position])
	return out


func _tiles() -> Dictionary:
	var tiles := {}
	for poly in CORRIDORS:
		for i in poly.size() - 1:
			var a : Vector2 = poly[i]
			var b : Vector2 = poly[i + 1]
			var n := maxi(1, ceili(a.distance_to(b) / 4.0))
			for s in n + 1:
				var p := a.lerp(b, float(s) / n)
				for dx in [-REACH, 0.0, REACH]:
					for dz in [-REACH, 0.0, REACH]:
						tiles[Vector2i(floori((p.x + dx) / T), floori((p.y + dz) / T))] = true
	return tiles


## [param nm]'s polygons cut to [param rect] (x, z): each convex polygon clipped against the four sides.
static func _clip(nm: NavigationMesh, rect: Rect2) -> NavigationMesh:
	var out := NavigationMesh.new()
	out.cell_size = nm.cell_size
	out.cell_height = nm.cell_height
	out.agent_radius = nm.agent_radius
	out.agent_height = nm.agent_height
	var verts := nm.get_vertices()
	var ov := PackedVector3Array()
	for i in nm.get_polygon_count():
		var poly := []
		for v in nm.get_polygon(i):
			poly.append(verts[v])
		for side in [[0, rect.position.x, 1.0], [0, rect.end.x, -1.0], [2, rect.position.y, 1.0], [2, rect.end.y, -1.0]]:
			poly = _clip_side(poly, side[0], side[1], side[2])
			if poly.size() < 3:
				break
		var clean := []
		for v in poly:
			if clean.is_empty() or (v as Vector3).distance_to(clean[clean.size() - 1]) > 0.001:
				clean.append(v)
		if clean.size() > 1 and (clean[0] as Vector3).distance_to(clean[clean.size() - 1]) <= 0.001:
			clean.pop_back()
		poly = clean
		if poly.size() < 3:
			continue
		var ids := PackedInt32Array()
		for v in poly:
			ids.append(ov.size())
			ov.append(v)
		out.add_polygon(ids)
	out.set_vertices(ov)
	return out


## Keeps the part of [param poly] where sign * (v[axis] - at) >= 0. A crossing point is worked out from the edge's
## ends in a fixed order, so the two polygons sharing an edge get the same point.
static func _clip_side(poly: Array, axis: int, at: float, sign: float) -> Array:
	var res := []
	for i in poly.size():
		var a : Vector3 = poly[i]
		var b : Vector3 = poly[(i + 1) % poly.size()]
		var ina := sign * (a[axis] - at) >= 0.0
		var inb := sign * (b[axis] - at) >= 0.0
		if ina:
			res.append(a)
		if ina != inb:
			var lo := a if a < b else b
			var hi := b if a < b else a
			var t := (at - lo[axis]) / (hi[axis] - lo[axis])
			var x := lo.lerp(hi, t)
			x[axis] = at
			res.append(x)
	return res


## The ground under [param at] (a ray down 4 m from half a metre above), 0.1 m up; [param at] if none.
func _floor(at: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 0.5, 0), at + Vector3(0, -4.0, 0), 1)
	var hit : Dictionary = get_tree().current_scene.get_world_3d().direct_space_state.intersect_ray(q)
	return at if hit.is_empty() else (hit.position as Vector3) + Vector3(0, 0.1, 0)


func run() -> void:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(&"taipei")
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 120.0)
	await frames(30)
	var root := get_tree().current_scene
	var p := find_player()
	for d in root.find_children("*", "CogitoDoor", true, false):
		d.is_locked = false
		d.open_door(p)
	await seconds(2.5)

	# Story mode walls Xinyi South in until Act 1 ends (TaipeiStoryBoundary); Act 2's sites and the exits lie outside.
	var boundary : TaipeiStoryBoundary = root.story_boundary
	check(boundary != null and !boundary.is_open and boundary.walls.collision_layer == 1,
		"a new story starts inside the play area's walls")
	var mm := get_node("/root/MissionManager")
	mm.set_flag(TaipeiStoryBoundary.OPEN_FLAG, true)
	var opened := boundary.is_open and boundary.walls.collision_layer == 0 and !boundary.barriers.visible
	boundary.set_open(false)
	mm.missions_changed.emit()   # as a save's flags arrive
	check(opened and boundary.is_open, "the walls and barriers go when Act 1 ends, and stay gone after a load")
	await frames(3)

	var nm := NavigationMesh.new()

	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	var src := NavigationMeshSourceGeometryData3D.new()
	var t0 := Time.get_ticks_msec()
	NavigationServer3D.parse_source_geometry_data(nm, src, root)
	print("CITY parsed %d triangles in %d ms" % [src.get_indices().size() / 3, Time.get_ticks_msec() - t0])

	var pmap := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(pmap, 0.1)
	NavigationServer3D.map_set_cell_height(pmap, 0.1)
	NavigationServer3D.map_set_edge_connection_margin(pmap, 0.3)
	NavigationServer3D.map_set_active(pmap, true)
	var tiles := _tiles()
	var polys := 0
	t0 = Time.get_ticks_msec()
	for k in tiles:
		var tm := NavigationMesh.new()
		tm.cell_size = 0.1
		tm.cell_height = 0.1
		tm.agent_radius = 0.3
		tm.agent_height = 1.8
		tm.agent_max_climb = 0.4
		tm.agent_max_slope = 40.0
		tm.sample_partition_type = NavigationMesh.SAMPLE_PARTITION_LAYERS
		# Godot 4.2 has no border_size: each tile is baked a metre wider (its edge eroded by the agent's radius)
		# and cut back to its square, so neighbouring tiles meet edge to edge and the map joins them.
		var rect := Rect2(k.x * T, k.y * T, T, T)
		tm.filter_baking_aabb = AABB(Vector3(rect.position.x - MARGIN, Y0, rect.position.y - MARGIN), Vector3(T + 2.0 * MARGIN, Y1 - Y0, T + 2.0 * MARGIN))
		NavigationServer3D.bake_from_source_geometry_data(tm, src)
		var cut := _clip(tm, rect)
		if cut.get_polygon_count() == 0:
			continue
		polys += cut.get_polygon_count()
		var reg := NavigationServer3D.region_create()
		NavigationServer3D.region_set_map(reg, pmap)
		NavigationServer3D.region_set_navigation_mesh(reg, cut)
	print("CITY baked %d tiles, %d polygons in %d ms" % [tiles.size(), polys, Time.get_ticks_msec() - t0])
	await frames(3)
	NavigationServer3D.map_force_update(pmap)

	var start : Vector3 = load("res://tools/qa/tests/test_eft_region_routes.gd").site_starts()["XinyiSouth"]
	start = _floor(start)
	var s := NavigationServer3D.map_get_closest_point(pmap, start)
	check(s.distance_to(start) < NEAR, "Xinyi South's start is on the street mesh (%.1f m off)" % s.distance_to(start))
	var lost := []
	var reached := []
	for t in _targets(root):
		var at := _floor(t[2])
		var cp := NavigationServer3D.map_get_closest_point(pmap, at)
		var key := "%s/%s" % [t[0], t[1]]
		if Vector2(cp.x - at.x, cp.z - at.z).length() > NEAR or absf(cp.y - at.y) > NEAR:
			lost.append("%s off the mesh (%.1f m)" % [key, cp.distance_to(at)])
			continue
		var path := NavigationServer3D.map_get_path(pmap, s, cp, true)
		if path.size() > 1 and path[path.size() - 1].distance_to(cp) <= END_TOL:
			reached.append(key)
		else:
			lost.append("%s: the path ends %s, %.0f m short" % [key, path[path.size() - 1].snapped(Vector3.ONE) if path.size() > 0 else "nowhere", path[path.size() - 1].distance_to(cp) if path.size() > 0 else -1.0])
	print("CITY reached: %s" % [reached])
	print("CITY lost: %s" % [lost])
	check(lost.is_empty(), "every site's street, road exit and arrival is walkable from Xinyi South (%d reached) %s" % [reached.size(), lost])
