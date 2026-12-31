class_name StoreGoods
## What the convenience stores sell, as things on a shelf (WP-204; tools/assets/store/goods.py): 54 small models in one file, their wrappings on
## one sheet. A store's goods are joined into one mesh in full and one in few faces, so a stocked shop is two draw calls.

const DIR := "res://assets/store/"

static var _info := {}
static var _meshes := {}
static var _held := {}      # the same as HeldMesh: joined without reading them back from the graphics card
static var _mat : ShaderMaterial


static func info() -> Dictionary:
	if _info.is_empty():
		_info = JSON.parse_string(FileAccess.get_file_as_string(DIR + "goods.json"))
	return _info


## The goods of [param area] (snacks, household, fresh, drinks, magazines) a store of [param brand_id] ("7go", "famiway") keeps: its own and what both have.
static func of(area: String, brand_id: String) -> Array[String]:
	var own := "7" if brand_id.begins_with("7") else "f"
	var out : Array[String] = []
	for n : String in info():
		var e : Dictionary = info()[n]
		if e["area"] == area and (e["brand"] == "*" or e["brand"] == own):
			out.append(n)
	return out


static func mesh(id: String) -> Mesh:
	if _meshes.is_empty():
		var root := (load(DIR + "goods.gltf") as PackedScene).instantiate()
		for mi : MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			_meshes[String(mi.name)] = mi.mesh
		root.free()
	return _meshes[id]


static func held(id: String) -> HeldMesh:
	if !_held.has(id):
		var h := HeldMesh.new()
		h.arrays = mesh(id).surface_get_arrays(0)
		_held[id] = h
	return _held[id]


static func size(id: String) -> Vector3:
	return mesh(id).get_aabb().size


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(StreetKit.DIR + "part.gdshader")
		_mat.set_shader_parameter("labels", load(DIR + "goods.png"))
		_mat.set_shader_parameter("grime", load(StreetKit.DIR + "walls/grime.png"))
	return _mat


## [param list] ([id, Transform3D]) as one mesh instance, in full or, [param far], simply.
static func drawn(list: Array, far: bool, old := 0.1) -> MultiMeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for e : Array in list:
		st.append_from(held(String(e[0]) + ("_far" if far else "")), 0, e[1])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = st.commit()
	if mm.mesh.get_surface_count() > 0:
		mm.mesh.surface_set_material(0, material())
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_custom_data(0, Color(1.0, 1.0, 1.0, -old))
	var out := MultiMeshInstance3D.new()
	out.name = "GoodsSimple" if far else "Goods"
	out.multimesh = mm
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return out
