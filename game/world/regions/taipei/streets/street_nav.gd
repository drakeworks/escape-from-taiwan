class_name StreetNav
extends Node3D
## WP-250: the walkable ground of Taipei's streets between its sites (Xinyi Road, Keelung Road, Shifu, Songzhi, Songshou and Songren Road, the tower's plaza).
## Until 0279 the sites were islands: nobody could be on the 460 and 570 m of street Act 2 sends Zhen over, and who chased them stopped at the site's edge.
## Made beforehand (tools/navmesh/bake_taipei_streets.gd) and shipped: the game only loads it. Its polygons are few and large, since the whole map is worked out
## anew each time a floor of Taipei 101 comes in (WP-240). It touches the sites' own ground nowhere, and no navigation links join them: Godot 4.2 searches every
## polygon of the map for each link at each of those changes (50 more of them: 65 ms), and a way asked for over all of it took up to 137 ms. Instead the places
## where the two meet are written down, and who wants to go from one to the other walks to such a place and straight over it (AIAgent.way_over).
## And only the squares of it near the player are on the map, whole polygons each, so that neighbours share their edges' corners and meet by themselves.

const FILE := "res://game/world/regions/taipei/streets/taipei_streets.res"
const CELL := 2.0             # the picture of where the streets' ground lies
const HALF := 700.0
const SQUARE := 96.0
const NEAR := 95.0            # m from the player to a square's edge: on the map (PopulationManager's infected live within 100 m)
const FAR := 125.0
const EVERY := 0.5

## Who is about on the streets, once Act 1 is over (until then the play area's walls stand: TaipeiStoryBoundary): [id, x and z, how many, variant].
## The budget is the region's as before: twelve at once, wherever he is.
const ZONES := [
	[&"st_xinyi_w1", Rect2(-500, 60, 88, 30), 2], [&"st_xinyi_w2", Rect2(-405, 60, 85, 30), 2], [&"st_xinyi_w3", Rect2(-312, 60, 85, 30), 2],
	[&"st_xinyi_plaza", Rect2(-20, 56, 80, 34), 2], [&"st_xinyi_e1", Rect2(98, 60, 85, 30), 2], [&"st_xinyi_e2", Rect2(190, 60, 85, 30), 2, "runner"],
	[&"st_xinyi_e3", Rect2(336, 60, 85, 30), 2],
	[&"st_keelung_s", Rect2(-537, 104, 34, 85), 2], [&"st_keelung_n1", Rect2(-537, -130, 34, 85), 2], [&"st_keelung_n2", Rect2(-537, -235, 34, 85), 2, "runner"],
	[&"st_keelung_n3", Rect2(-537, -340, 34, 85), 2], [&"st_keelung_n4", Rect2(-537, -445, 34, 85), 2], [&"st_keelung_n5", Rect2(-537, -550, 34, 85), 2],
	[&"st_shifu_s", Rect2(-217, 104, 24, 80), 2], [&"st_shifu_n", Rect2(-217, -100, 24, 85), 2],
	[&"st_songzhi_n", Rect2(68, -100, 24, 85), 2], [&"st_songzhi_s", Rect2(68, 104, 24, 80), 2],
	[&"st_songshou_w", Rect2(-170, -137, 85, 24), 2], [&"st_songshou_e", Rect2(-60, -137, 85, 24), 2],
	[&"st_songren", Rect2(303, -60, 24, 85), 2],
]

## The baking tool turns it off.
static var use := true

var seams := PackedVector3Array()          # street side, site side, ...
var seam_of := PackedInt32Array()          # whose: an index of sites
var seam_part := PackedInt32Array()        # a site's ground may lie in pieces: which one it leads to
var sites := PackedStringArray()
var _ground := PackedByteArray()
var _wide := 0
var zones : Array[InfectedSpawnZone] = []
var _squares := {}            # Vector2i -> its NavigationRegion3D
var _t := 0.0


static func place(region: Node3D) -> StreetNav:
	if !use or !ResourceLoader.exists(FILE):
		return null
	var s := StreetNav.new()
	s.name = "StreetNav"
	s._set_up(load(FILE))
	region.add_child(s)
	return s


func _set_up(all: NavigationMesh) -> void:
	seams = all.get_meta(&"seams", PackedVector3Array())
	seam_of = all.get_meta(&"seam_of", PackedInt32Array())
	seam_part = all.get_meta(&"seam_part", PackedInt32Array())
	sites = all.get_meta(&"sites", PackedStringArray())
	_ground = all.get_meta(&"ground", PackedByteArray())
	_wide = int(HALF * 2.0 / CELL)
	var vs := all.get_vertices()
	var parts := {}                          # square -> [corners, polygons, a corner's number in all -> here]
	for i in all.get_polygon_count():
		var p := all.get_polygon(i)
		var k := Vector2i(floori(vs[p[0]].x / SQUARE), floori(vs[p[0]].z / SQUARE))
		if !parts.has(k):
			parts[k] = [PackedVector3Array(), [], {}]
		var ids := PackedInt32Array()
		for c in p:
			if !parts[k][2].has(c):
				parts[k][2][c] = parts[k][0].size()
				parts[k][0].append(vs[c])
			ids.append(parts[k][2][c])
		parts[k][1].append(ids)
	for k : Vector2i in parts:
		var nm := blank()
		nm.set_vertices(parts[k][0])
		for ids : PackedInt32Array in parts[k][1]:
			nm.add_polygon(ids)
		var r := NavigationRegion3D.new()
		r.name = "Street_%d_%d" % [k.x, k.y]
		r.use_edge_connections = false
		r.enabled = false
		r.navigation_mesh = nm
		add_child(r)
		_squares[k] = r


func _enter_tree() -> void:
	AIAgent.way_over = over


func _ready() -> void:
	tick()


func _process(delta: float) -> void:
	_t -= delta
	if _t <= 0.0:
		_t = EVERY
		tick()


func add_zones_to(pop: PopulationManager) -> void:
	for z in ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.position = Vector3(r.get_center().x, 1.5, r.get_center().y)
		zone.max_count = z[2]
		zone.respawn = InfectedSpawnZone.Respawn.AFTER_TIME
		zone.enabled = false
		if z.size() > 3:
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[3])
		pop.add_child(zone)
		zones.append(zone)
	_open_zones()


func _open_zones() -> void:
	var walls = get_parent().get("story_boundary") if get_parent() else null
	for z in zones:
		z.enabled = walls == null or walls.is_open


## Puts the squares round the player on the map and takes those far away off it.
func tick() -> void:
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	if p == null:
		return
	_open_zones()
	var at := Vector2(p.global_position.x, p.global_position.z)
	for k : Vector2i in _squares:
		var r := _squares[k] as NavigationRegion3D
		var d := (at - at.clamp(Vector2(k) * SQUARE, Vector2(k + Vector2i.ONE) * SQUARE)).length()
		if r.enabled and d > FAR:
			r.enabled = false
		elif !r.enabled and d < NEAR:
			r.enabled = true


## All of it (a test that asks for a way across the whole city).
func all_on() -> void:
	set_process(false)
	for k in _squares:
		_squares[k].enabled = true


func _exit_tree() -> void:
	AIAgent.way_over = Callable()


## What lies at [param at]: 1 the streets' ground, 0 not, 2 by a seam (only the navigation itself knows).
func _lies(at: Vector3) -> int:
	var x := floori((at.x + HALF) / CELL)
	var z := floori((at.z + HALF) / CELL)
	return _ground[z * _wide + x] if x >= 0 and z >= 0 and x < _wide and z < _wide and absf(at.y) < 2.5 else 0


## Whose ground is nearest to [param at]: a site's name, "" the streets', "?" nobody's.
func _whose(at: Vector3) -> String:
	var o := instance_from_id(NavigationServer3D.region_get_owner_id(NavigationServer3D.map_get_closest_point_owner(get_world_3d().navigation_map, at))) as Node
	return "" if o and o.get_parent() == self else String(get_parent().get_path_to(o)) if o and o.is_inside_tree() else "?"


## Whether [param at] is on the streets' ground (and not on a site's).
func is_street(at: Vector3) -> bool:
	var l := _lies(at)
	return l == 1 or (l == 2 and _whose(at) == "")


## The way over for somebody at [param from] who wants to [param to]: [where it begins, where it ends], or nothing if both are on the same ground.
func over(from: Vector3, to: Vector3) -> PackedVector3Array:
	var a := _lies(from)
	var b := _lies(to)
	if a == b and a != 2:      # by far the most: nothing is looked up
		return PackedVector3Array()
	var one := "" if a == 1 else _whose(from)
	var two := "" if b == 1 else _whose(to)
	if (one == "") == (two == ""):
		return PackedVector3Array()
	var here := 0 if one == "" else 1       # which end of a seam is on his side
	var site := sites.find(two if one == "" else one)
	var best := {}                          # a piece of the site's ground -> [how far that way, the seam]
	for i in seam_of.size():
		if seam_of[i] == site:
			var d := seams[i * 2 + here].distance_to(from) + seams[i * 2 + 1 - here].distance_to(to)
			if !best.has(seam_part[i]) or d < best[seam_part[i]][0]:
				best[seam_part[i]] = [d, i]
	var ways := best.values()
	if ways.is_empty():
		return PackedVector3Array()
	ways.sort_custom(func(x, y): return x[0] < y[0])
	var take : int = ways[0][1]
	if ways.size() > 1:                     # the nearest that leads on to who is on the site's side
		var end := to if here == 0 else from
		for w in ways.slice(0, 4):
			var way := NavigationServer3D.map_get_path(get_world_3d().navigation_map, seams[w[1] * 2 + 1], end, true)
			if !way.is_empty() and Vector2(way[-1].x - end.x, way[-1].z - end.z).length() < 2.0 and absf(way[-1].y - end.y) < 2.5:
				take = w[1]
				break
	return PackedVector3Array([seams[take * 2 + here], seams[take * 2 + 1 - here]])


## For the tool: writes down in [param nm] where its ground lies, one byte for each 2 m square (after its seams).
static func remember(nm: NavigationMesh) -> void:
	var wide := int(HALF * 2.0 / CELL)
	var out := PackedByteArray()
	out.resize(wide * wide)
	var vs := nm.get_vertices()
	for i in nm.get_polygon_count():
		var p := PackedVector2Array()
		var box := Rect2(vs[nm.get_polygon(i)[0]].x, vs[nm.get_polygon(i)[0]].z, 0, 0)
		for k in nm.get_polygon(i):
			p.append(Vector2(vs[k].x, vs[k].z))
			box = box.expand(p[-1])
		for x in range(maxi(floori((box.position.x + HALF) / CELL), 0), mini(floori((box.end.x + HALF) / CELL), wide - 1) + 1):
			for z in range(maxi(floori((box.position.y + HALF) / CELL), 0), mini(floori((box.end.y + HALF) / CELL), wide - 1) + 1):
				if Geometry2D.is_point_in_polygon(Vector2((x + 0.5) * CELL - HALF, (z + 0.5) * CELL - HALF), p):
					out[z * wide + x] = 1
	for at : Vector3 in nm.get_meta(&"seams", PackedVector3Array()):
		for dx in [-3.0, -1.0, 1.0, 3.0]:
			for dz in [-3.0, -1.0, 1.0, 3.0]:
				var x := floori((at.x + dx + HALF) / CELL)
				var z := floori((at.z + dz + HALF) / CELL)
				if x >= 0 and z >= 0 and x < wide and z < wide:
					out[z * wide + x] = 2
	nm.set_meta(&"ground", out)


## The settings the ground is baked with.
static func blank() -> NavigationMesh:
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	nm.agent_radius = 0.5
	nm.agent_height = 2.0
	nm.agent_max_climb = 0.25
	nm.agent_max_slope = 40.0
	nm.edge_max_length = 0.0
	nm.edge_max_error = 2.5
	nm.region_min_size = 16.0
	nm.region_merge_size = 100.0
	nm.detail_sample_max_error = 20.0       # (no extra corners for the height of a kerb)
	nm.sample_partition_type = NavigationMesh.SAMPLE_PARTITION_WATERSHED
	return nm


## Only the ground that hangs together with [param seed_at] and lies below [param top]; neighbours joined to larger convex polygons.
static func tidy_up(nm: NavigationMesh, top: float, seed_at: Vector3) -> NavigationMesh:
	var vs := nm.get_vertices()
	# One number for each place (seen from above: it is all one level, and the bake gives one corner a height for each polygon): neighbours meet by their corners' numbers.
	var number := {}
	var at := PackedVector3Array()
	var of := PackedInt32Array()
	for v in vs:
		var k := Vector2i(roundi(v.x * 20.0), roundi(v.z * 20.0))
		if !number.has(k):
			number[k] = at.size()
			at.append(v)
		of.append(number[k])
	var polys := []
	for i in nm.get_polygon_count():
		var p := []
		var low := true
		for k in nm.get_polygon(i):
			if p.is_empty() or p[-1] != of[k]: p.append(of[k])
			low = low and vs[k].y < top
		if p.size() > 2 and low: polys.append(p)
	var alive := PackedByteArray(); alive.resize(polys.size()); alive.fill(1)
	var merged := true
	while merged:
		merged = false
		var edge := {}
		for i in polys.size():
			if !alive[i]: continue
			for k in polys[i].size():
				edge[Vector2i(polys[i][k], polys[i][(k + 1) % polys[i].size()])] = i
		var touched := {}
		for e : Vector2i in edge:
			var i : int = edge[e]
			var j : int = edge.get(Vector2i(e.y, e.x), -1)
			if j < 0 or i == j or touched.has(i) or touched.has(j): continue
			var m := _joined(polys[i], polys[j], e)
			if m.is_empty() or !_convex(m, at): continue
			polys[i] = m
			alive[j] = 0
			touched[i] = true; touched[j] = true
			merged = true
	# What hangs together.
	var edge2 := {}
	var start := -1
	var best := INF
	for i in polys.size():
		if !alive[i]: continue
		var mid := Vector3.ZERO
		for k in polys[i]:
			mid += at[k] / polys[i].size()
		for k in polys[i].size():
			edge2[Vector2i(polys[i][k], polys[i][(k + 1) % polys[i].size()])] = i
		if mid.distance_to(seed_at) < best:
			best = mid.distance_to(seed_at); start = i
	var inside := {start: true}
	var todo := [start]
	while !todo.is_empty():
		var i : int = todo.pop_back()
		for k in polys[i].size():
			var j : int = edge2.get(Vector2i(polys[i][(k + 1) % polys[i].size()], polys[i][k]), -1)
			if j >= 0 and !inside.has(j):
				inside[j] = true; todo.append(j)
	var out := blank()
	var used := {}
	var ov := PackedVector3Array()
	for i : int in inside:
		var ids := PackedInt32Array()
		for k in polys[i]:
			if !used.has(k):
				used[k] = ov.size(); ov.append(at[k])
			ids.append(used[k])
		out.add_polygon(ids)
	out.set_vertices(ov)
	return out


static func _joined(a: Array, b: Array, e: Vector2i) -> Array:
	var i := a.find(e.y)         # a from e.y round to e.x, then b from e.x round to e.y without its ends
	var j := b.find(e.x)
	var m := []
	for k in a.size(): m.append(a[(i + k) % a.size()])
	for k in range(1, b.size() - 1): m.append(b[(j + k) % b.size()])
	var once := {}
	for k in m: once[k] = true
	return m if once.size() == m.size() else []


static func _convex(p: Array, at: PackedVector3Array) -> bool:
	var sign := 0
	for k in p.size():
		var a := at[p[k]]
		var b := at[p[(k + 1) % p.size()]]
		var c := at[p[(k + 2) % p.size()]]
		var x := (b.x - a.x) * (c.z - b.z) - (b.z - a.z) * (c.x - b.x)
		if absf(x) < 0.0001: continue
		if sign != 0 and signi(int(signf(x))) != sign: return false
		sign = int(signf(x))
	return sign != 0
