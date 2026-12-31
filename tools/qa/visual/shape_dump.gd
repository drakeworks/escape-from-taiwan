extends "res://tools/qa/visual/scene_audit.gd"
## WP-224: writes every mesh a region shows to disk, for shape_report.py to measure: which round things are drawn
## with too few sides, which things are bare boxes, which have one flat colour and no picture.
##   VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 320x240x24" \
##     godot --path . --resolution 320x240 res://tools/qa/visual/shape_dump.tscn -- <out_dir> --only <region>
## Writes <out_dir>/<region>.json (one record per mesh and per place it is shown) and <region>.bin (the points,
## normals and indices of each surface). The region is loaded and settled as scene_audit.gd does it.

const MAX_PLACES := 12

var bin : FileAccess
var meshes := {}      # mesh rid id -> index
var records : Array = []


func _audit(scene: Node, region: String) -> Dictionary:
	_scene = scene
	meshes.clear()
	records.clear()
	dump(scene, region)
	return {"region": region, "scene": scene.scene_file_path, "renderer": DisplayServer.get_name(), "multimesh_readable": mm_readable,
		"counts": {}, "per_category": {}, "timings_ms": {}, "findings": [], "allowed": [], "notes": []}


## The materials a surface can have: the instance's override, the surface's, the mesh's.
static func material_of(node: Node, mesh: Mesh, s: int) -> Material:
	if node is GeometryInstance3D and node.material_override:
		return node.material_override
	if node is MeshInstance3D and node.get_surface_override_material(s):
		return node.get_surface_override_material(s)
	return mesh.surface_get_material(s)


static func describe(m: Material) -> Dictionary:
	if m == null:
		return {"kind": "none"}
	if m is BaseMaterial3D:
		return {"kind": "std", "name": m.resource_name if m.resource_name != "" else m.resource_path.get_file(),
			"tex": m.albedo_texture.resource_path if m.albedo_texture else "", "normal": m.normal_enabled,
			"color": m.albedo_color.to_html(), "vc": m.vertex_color_use_as_albedo, "unshaded": m.shading_mode == 0,
			"alpha": m.transparency}
	if m is ShaderMaterial:
		var tex := ""
		for p in m.shader.get_shader_uniform_list() if m.shader else []:
			var v = m.get_shader_parameter(p.name)
			if v is Texture2D or v is Texture2DArray:
				tex += String(p.name) + " "
		return {"kind": "shader", "name": m.shader.resource_path.get_file() if m.shader else "?", "tex": tex}
	return {"kind": m.get_class()}


func dump(root: Node, region: String) -> void:
	bin = FileAccess.open("%s/%s.bin" % [out_dir, region], FileAccess.WRITE)
	_go(root)
	bin.close()
	var f := FileAccess.open("%s/%s.json" % [out_dir, region], FileAccess.WRITE)
	f.store_string(JSON.stringify(records))
	f.close()
	print("SHAPES %s: %d meshes" % [region, records.size()])


func _go(n: Node) -> void:
	if n is Node3D and !n.visible:
		return
	if n is MeshInstance3D and n.mesh and !(n.get_parent() is Skeleton3D):
		_put(n, n.mesh, [n.global_transform])
	elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
		var mm : MultiMesh = n.multimesh
		var c := mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
		var list := []
		for i in c:
			list.append(n.global_transform * mm.get_instance_transform(i))
		if c > 0:
			_put(n, mm.mesh, list)
	for c in n.get_children():
		_go(c)


func _put(n: GeometryInstance3D, mesh: Mesh, at: Array) -> void:
	var id := mesh.get_rid().get_id()
	var k : int = meshes.get(id, -1)
	if k < 0:
		k = records.size()
		meshes[id] = k
		var rec := {"mesh": mesh.resource_path, "class": mesh.get_class(), "name": mesh.resource_name, "surfaces": [], "nodes": [], "count": 0}
		for s in mesh.get_surface_count():
			if mesh is ArrayMesh and mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var a := mesh.surface_get_arrays(s)
			if a.is_empty() or a[0] == null or a[0].is_empty():
				continue
			var v : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var nn : PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var ix : PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var sr := {"off": bin.get_position(), "v": v.size(), "n": nn.size(), "i": ix.size(), "mat": describe(material_of(n, mesh, s)), "uv": a[Mesh.ARRAY_TEX_UV] != null}
			bin.store_buffer(v.to_byte_array())
			if nn.size():
				bin.store_buffer(nn.to_byte_array())
			if ix.size():
				bin.store_buffer(ix.to_byte_array())
			rec.surfaces.append(sr)
		records.append(rec)
	var r : Dictionary = records[k]
	r.count += at.size()
	var step := maxi(1, at.size() / MAX_PLACES)
	for i in range(0, at.size(), step):
		if r.nodes.size() >= 40:
			break
		var t : Transform3D = at[i]
		r.nodes.append([String(_scene.get_path_to(n)), [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z,
			t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z], n.visibility_range_end])
