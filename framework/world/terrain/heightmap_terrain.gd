@tool
@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name HeightmapTerrain
extends StaticBody3D
## Terrain foundation: builds a grid mesh and a matching HeightMapShape3D collider from a heightmap
## image or a noise source. One node = one chunk; place several (e.g. one per [WorldSection]) for large
## worlds. Collision is a static body on layer 1, so navigation meshes bake from it.
##
## Regenerates in the editor when properties change (it is a @tool script) and at runtime on ready.

@export var size : Vector2 = Vector2(64, 64):
	set(v): size = v; _queue_rebuild()
## Vertices per side minus one (grid cells per side).
@export_range(2, 256) var resolution : int = 64:
	set(v): resolution = v; _queue_rebuild()
@export var height_scale : float = 4.0:
	set(v): height_scale = v; _queue_rebuild()
## Greyscale heightmap (red channel). Takes priority over [member noise].
@export var heightmap : Texture2D:
	set(v): heightmap = v; _queue_rebuild()
@export var noise : FastNoiseLite:
	set(v): noise = v; _queue_rebuild()
## Flattens a circle around the centre (useful for spawn areas). 0 = off.
@export var flatten_center_radius : float = 0.0:
	set(v): flatten_center_radius = v; _queue_rebuild()
@export var material : Material:
	set(v): material = v; _queue_rebuild()

var _mesh_instance : MeshInstance3D
var _collision : CollisionShape3D
var _heights : PackedFloat32Array
var _image : Image
var _rebuild_queued := false


func _ready() -> void:
	rebuild()


func _queue_rebuild() -> void:
	if !is_inside_tree() or _rebuild_queued:
		return
	_rebuild_queued = true
	rebuild.call_deferred()


## Height (local y) at local x/z, bilinear.
func get_height_local(x: float, z: float) -> float:
	if _heights.is_empty():
		return 0.0
	var n := resolution + 1
	var fx := clampf((x / size.x + 0.5) * resolution, 0.0, resolution)
	var fz := clampf((z / size.y + 0.5) * resolution, 0.0, resolution)
	var ix := mini(int(fx), resolution - 1)
	var iz := mini(int(fz), resolution - 1)
	var tx := fx - ix
	var tz := fz - iz
	var h00 := _heights[iz * n + ix]
	var h10 := _heights[iz * n + ix + 1]
	var h01 := _heights[(iz + 1) * n + ix]
	var h11 := _heights[(iz + 1) * n + ix + 1]
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)


func _sample(u: float, v: float) -> float:
	var h := 0.0
	if _image:
		h = _image.get_pixel(int(u * (_image.get_width() - 1)), int(v * (_image.get_height() - 1))).r
	elif noise:
		h = noise.get_noise_2d(u * size.x, v * size.y) * 0.5 + 0.5
	if flatten_center_radius > 0.0:
		var d := Vector2((u - 0.5) * size.x, (v - 0.5) * size.y).length()
		var t := clampf((d - flatten_center_radius) / maxf(flatten_center_radius, 0.001), 0.0, 1.0)
		h *= t * t
	return h * height_scale


func rebuild() -> void:
	_rebuild_queued = false
	var n := resolution + 1
	_heights = PackedFloat32Array()
	_heights.resize(n * n)
	_image = heightmap.get_image() if heightmap else null
	if _image and _image.is_compressed():
		_image.decompress()
	for z in n:
		for x in n:
			_heights[z * n + x] = _sample(float(x) / resolution, float(z) / resolution)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in resolution:
		for x in resolution:
			var p00 := _vertex(x, z)
			var p10 := _vertex(x + 1, z)
			var p01 := _vertex(x, z + 1)
			var p11 := _vertex(x + 1, z + 1)
			for p in [p00, p10, p11, p00, p11, p01]:
				st.set_uv(Vector2(p.x / size.x + 0.5, p.z / size.y + 0.5) * 8.0)
				st.add_vertex(p)
	st.generate_normals()
	var mesh := st.commit()

	if _mesh_instance == null:
		_mesh_instance = MeshInstance3D.new()
		_mesh_instance.name = "TerrainMesh"
		add_child(_mesh_instance, false, Node.INTERNAL_MODE_FRONT)
	_mesh_instance.mesh = mesh
	_mesh_instance.material_override = material

	if _collision == null:
		_collision = CollisionShape3D.new()
		_collision.name = "TerrainCollision"
		add_child(_collision, false, Node.INTERNAL_MODE_FRONT)
	# Collision uses a 1 m grid so the shape never needs non-uniform scaling (unsupported by physics).
	var cw := maxi(int(round(size.x)), 1) + 1
	var cd := maxi(int(round(size.y)), 1) + 1
	var data := PackedFloat32Array()
	data.resize(cw * cd)
	for z in cd:
		for x in cw:
			data[z * cw + x] = get_height_local((float(x) / (cw - 1) - 0.5) * size.x, (float(z) / (cd - 1) - 0.5) * size.y)
	var shape := HeightMapShape3D.new()
	shape.map_width = cw
	shape.map_depth = cd
	shape.map_data = data
	_collision.shape = shape
	_collision.scale = Vector3.ONE
	_image = null


func _vertex(x: int, z: int) -> Vector3:
	var n := resolution + 1
	return Vector3((float(x) / resolution - 0.5) * size.x, _heights[z * n + x], (float(z) / resolution - 0.5) * size.y)
