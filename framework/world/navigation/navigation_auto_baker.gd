@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name NavigationAutoBaker
extends NavigationRegion3D
## NavigationRegion3D that bakes its navigation mesh at runtime when it enters the tree (optionally on
## a thread). Use one per world section or per procedurally built area; for static levels you can still
## bake in the editor and turn [member bake_on_ready] off.
##
## Parses static colliders by default, so it works headless and with HeightmapTerrain.

signal navigation_ready(region: NavigationAutoBaker)

@export var bake_on_ready : bool = true
@export var bake_on_thread : bool = true
## Agent settings applied to a navigation mesh created by this node (ignored if one is assigned).
@export var agent_radius : float = 0.4
@export var agent_height : float = 1.8
@export var agent_max_climb : float = 0.4
@export var agent_max_slope : float = 40.0
@export var cell_size : float = 0.25
## Recast region partitioning. Watershed (default) is best for open ground; Layers handles stacked,
## multi-storey interiors in large bakes (WP-034: watershed dropped narrow stair landings).
@export var partition_type : NavigationMesh.SamplePartitionType = NavigationMesh.SAMPLE_PARTITION_WATERSHED
## Limits baking to this box (local to the region). Zero size = bake everything under the region.
@export var bake_bounds : AABB

var is_baked : bool = false
var _fresh : NavigationMesh      # what is being baked


func _ready() -> void:
	if navigation_mesh == null:
		var nm := NavigationMesh.new()
		nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
		nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
		# Recast works in whole cells: it ceils the radius and height and floors the climb, and warns each bake.
		# Snapping here bakes the same mesh without the warnings (0.4 m radius -> 0.5, 1.8 m height -> 2.0,
		# 0.4 m climb -> 0.25 with 0.25 m cells).
		nm.agent_radius = ceilf(agent_radius / cell_size - 0.001) * cell_size
		nm.agent_height = ceilf(agent_height / cell_size - 0.001) * cell_size
		nm.agent_max_climb = maxf(floorf(agent_max_climb / cell_size + 0.001), 1.0) * cell_size
		nm.agent_max_slope = agent_max_slope
		nm.cell_size = cell_size
		nm.cell_height = cell_size
		nm.sample_partition_type = partition_type
		navigation_mesh = nm
	if bake_bounds.size != Vector3.ZERO:
		navigation_mesh.filter_baking_aabb = bake_bounds
	bake_finished.connect(_on_bake_finished)
	if bake_on_ready:
		# Wait a frame so sibling geometry (e.g. generated terrain) exists.
		bake.call_deferred()


func bake() -> void:
	is_baked = false
	# As bake_navigation_mesh() does it, but the mesh is tidied before the server sees it. Baked into a mesh of its own:
	# the region's one is read by the server whenever the map changes, on a busy machine also between the bake and the tidying (KI-101).
	_fresh = navigation_mesh.duplicate()
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(navigation_mesh, source, self)
	if bake_on_thread:
		NavigationServer3D.bake_from_source_geometry_data_async(_fresh, source, _on_baked.bind(_fresh))
	else:
		NavigationServer3D.bake_from_source_geometry_data(_fresh, source)
		_on_baked(_fresh)


func _on_baked(mesh: NavigationMesh) -> void:
	if !is_inside_tree() or mesh != _fresh:         # (baked again meanwhile: that one counts)
		return
	_fresh = null
	tidy(mesh, global_transform, get_world_3d().navigation_map)
	navigation_mesh = mesh   # hands the server the finished mesh
	bake_finished.emit()


func _on_bake_finished() -> void:
	is_baked = true
	navigation_ready.emit(self)


## Takes the slivers out of the baked mesh: polygons so thin that two or more of their corners fall into one cell of
## the navigation map. The map joins polygons by the cells of their corners, so a sliver puts a third edge where only
## two can meet ("edge with another already-merged edge", KI-055) and may stand between two neighbours that belong
## together. Without it they meet directly. [param at_] is where the mesh will stand. Returns how many were taken out.
static func tidy(mesh: NavigationMesh, at_: Transform3D, map: RID) -> int:
	var cell := NavigationServer3D.map_get_cell_size(map)
	var tall := NavigationServer3D.map_get_cell_height(map)
	var at : Array[Vector3i] = []
	for v in mesh.get_vertices():
		var g := at_ * v
		at.append(Vector3i(floori(g.x / cell), floori(g.y / tall), floori(g.z / cell)))
	var keep : Array[PackedInt32Array] = []
	var count := mesh.get_polygon_count()
	for i in count:
		var polygon := mesh.get_polygon(i)
		var cells := {}
		for corner in polygon:
			cells[at[corner]] = true
		if cells.size() >= 3:
			keep.append(polygon)
	if keep.size() == count:
		return 0
	mesh.clear_polygons()
	for polygon in keep:
		mesh.add_polygon(polygon)
	return count - keep.size()
