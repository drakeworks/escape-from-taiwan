class_name T101FloorNav
extends NavigationRegion3D
## Navigation mesh of one streamed Taipei 101 floor (WP-048). Added under the floor's node once it is in
## the tree: parses the floor's static colliders (main thread), bakes on a worker thread, then assigns the
## mesh. The region goes with its floor when the floor unloads.
##
## WP-141: baked meshes ship with the game (CACHE_DIR, made by tools/navmesh/bake_t101_navmeshes.gd).
## In Godot 4.2 a bake held up the main thread for as long as it ran (up to 0.6 s per mall level, one
## after another as the mall pre-loaded from the street): with a cached mesh the floor is ready at once.

signal baked(nav: T101FloorNav)

const AGENT_RADIUS := 0.3
const AGENT_HEIGHT := 1.75   # whole 0.25 m cells (no precision warnings)
const AGENT_MAX_CLIMB := 0.25
const CELL := 0.25
## Must match the navigation map (project default 0.25 m); the mesh then sits up to 0.5 m above the slab.
const CELL_HEIGHT := 0.25

const CACHE_DIR := "res://taipei101/navmeshes/"

## Baked meshes by floor key, loaded by [method load_cache]; used when [member use_cache].
static var cache : Dictionary = {}
static var use_cache := true

var floor_number := 0
## Floor key ("P:2"); set by [method attach] when known (picks the cached mesh).
var key := ""
var from_cache := false
var is_baked := false
## Main-thread parse time and worker bake time (ms), for the streaming budget (D-076).
var parse_ms := 0.0
var bake_ms := 0.0
var _nm : NavigationMesh
var _t0 := 0


## Creates the region for [param floor_root] (level [param f]) baking the plan area [param area] (x, z),
## from just below the slab to below the ceiling. Default: 45 m around the tower axis.
static func attach(floor_root: Node3D, f: int, area := Rect2(-45.0, -45.0, 90.0, 90.0), floor_key := "") -> T101FloorNav:
	var nav := T101FloorNav.new()
	nav.name = "FloorNav"
	nav.floor_number = f
	nav.key = floor_key
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nm.agent_radius = AGENT_RADIUS
	nm.agent_height = AGENT_HEIGHT
	nm.agent_max_climb = AGENT_MAX_CLIMB
	nm.agent_max_slope = 40.0
	nm.cell_size = CELL
	nm.cell_height = CELL_HEIGHT
	# Watershed: the bake window is one storey. Layers took 26-57 s on large mall and parking levels (WP-125),
	# watershed 0.1 s.
	nm.sample_partition_type = NavigationMesh.SAMPLE_PARTITION_WATERSHED
	var y := T101Spec.elevation(f)
	nm.filter_baking_aabb = AABB(Vector3(area.position.x, y - 0.5, area.position.y), Vector3(area.size.x, 2.6, area.size.y))
	nav._nm = nm
	# WP-141: no edge connections. Godot 4.2 matches every free edge of the map against every other on each
	# change (n²): with the mall and parking levels loaded that took up to 0.7 s per floor added. Levels are
	# joined by navigation links (escalators, ramps) and shared edges still merge.
	nav.use_edge_connections = false
	if use_cache and cache.has(floor_key) and floor_root.is_inside_tree():
		_join_later(floor_root, nav)
	else:
		floor_root.add_child(nav)
	return nav


## WP-240: the floor itself takes one frame, its routes (the whole map is worked out anew) another one a moment later.
static func _join_later(floor_root: Node3D, nav: T101FloorNav) -> void:
	for i in 3:
		await floor_root.get_tree().physics_frame
		if !is_instance_valid(floor_root) or !floor_root.is_inside_tree():
			nav.free()
			return
	floor_root.add_child(nav)


static func cache_path(floor_key: String) -> String:
	return CACHE_DIR + floor_key.replace(":", "_").replace("-", "m") + ".res"


## Loads every shipped mesh (at region start, during loading).
static func load_cache() -> int:
	cache.clear()
	var dir := DirAccess.open(CACHE_DIR)
	if dir == null:
		return 0
	for f in dir.get_files():
		var file := f.trim_suffix(".remap")
		if !file.ends_with(".res"):
			continue
		var nm := load(CACHE_DIR + file) as NavigationMesh
		if nm:
			var k := file.trim_suffix(".res")
			cache[k.get_slice("_", 0) + ":" + k.get_slice("_", 1).replace("m", "-")] = nm
	return cache.size()


func _ready() -> void:
	if use_cache and cache.has(key):
		from_cache = true
		navigation_mesh = cache[key]
		_t0 = Time.get_ticks_usec()
		for i in 2:
			await get_tree().physics_frame
		if !is_inside_tree():
			return
		bake_ms = (Time.get_ticks_usec() - _t0) / 1000.0
		is_baked = true
		baked.emit(self)
		return
	var root := get_parent() as Node3D
	var source := NavigationMeshSourceGeometryData3D.new()
	var t := Time.get_ticks_usec()
	NavigationServer3D.parse_source_geometry_data(_nm, source, root)
	parse_ms = (Time.get_ticks_usec() - t) / 1000.0
	_t0 = Time.get_ticks_usec()
	NavigationServer3D.bake_from_source_geometry_data_async(_nm, source, _on_baked_thread)


func _on_baked_thread() -> void:
	_finish.call_deferred()


func _finish() -> void:
	if !is_inside_tree():
		return
	bake_ms = (Time.get_ticks_usec() - _t0) / 1000.0
	NavigationAutoBaker.tidy(_nm, global_transform, get_world_3d().navigation_map)
	navigation_mesh = _nm
	# The map takes the new mesh on its next synchronisation (a physics frame): queries before that miss it.
	for i in 2:
		await get_tree().physics_frame
	if !is_inside_tree():
		return
	is_baked = true
	baked.emit(self)
