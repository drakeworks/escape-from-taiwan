@tool
extends EditorScenePostImport
## WP-222: the people's import script: the lighter versions in the model (Far1 to Far3, tools/assets/people/far.py) become levels of detail of the one mesh, Body: the engine then
## draws the one that fits how large somebody is on the screen, and nobody else needs to know. (Its own simplifier finds nothing to leave out in hair and among seams.)
const AT := [4.0, 9.0, 20.0]                  ## metres from which each is drawn, on a screen 1,920 wide at a field of view of 75 degrees
const PER_METRE := 2.7275 / 1920.0            ## (what the engine compares: a level's edge length over the distance times the camera's width, with one pixel)


func _post_import(scene: Node) -> Object:
	var near : MeshInstance3D = null
	var far : Array[MeshInstance3D] = []
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name).begins_with("Far"):
			far.append(mi)
		else:
			near = mi
	var swing : Dictionary = _extras().get("swing", {})
	if !swing.is_empty():
		for sk in scene.find_children("*", "Skeleton3D", true, false):
			sk.set_meta(&"swing", swing)          # (WP-235: what hangs, for BodySwing)
	if near == null or far.size() != AT.size():
		return scene
	far.sort_custom(func(a: Node, b: Node) -> bool: return String(a.name) < String(b.name))
	var lips := _lips()
	var mesh := ArrayMesh.new()
	mesh.resource_name = near.mesh.resource_name
	var face : ArrayMesh = null
	for i in near.mesh.get_surface_count():
		var all := near.mesh.surface_get_arrays(i)
		var lods := {}
		for k in far.size():
			var a := far[k].mesh.surface_get_arrays(i)
			var n := (all[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var idx := PackedInt32Array()
			for x in a[Mesh.ARRAY_INDEX] as PackedInt32Array:
				idx.append(x + n)
			for s in Mesh.ARRAY_INDEX:
				if all[s] != null:
					all[s].append_array(a[s])
			lods[AT[k] * PER_METRE] = idx
		var to := mesh
		var shapes := []
		var what := String(near.mesh.surface_get_material(i).resource_name)
		if !lips.is_empty() and (what == "Head" or (what == "Strands" and int(lips.beard) > 0)):          # (a beard goes with the chin)
			if face == null:
				face = _shaped("Face", lips.shapes)
			to = face
			shapes = _moved(all, lips)
		to.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, all, shapes, lods, (near.mesh as ArrayMesh).surface_get_format(i) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if shapes.is_empty() else 0)
		var at := to.get_surface_count() - 1
		to.surface_set_name(at, (near.mesh as ArrayMesh).surface_get_name(i))
		to.surface_set_material(at, near.mesh.surface_get_material(i))
	near.mesh = mesh
	if face:
		_beside(near, "Face", face, scene)
		_beside(near, "Teeth", _teeth(lips), scene).visible = false          # (LipSync shows them while somebody speaks)
	for mi in far:
		mi.get_parent().remove_child(mi)
		mi.free()
	return scene


#region WP-234: a mouth that can move (tools/assets/people/lips.py wrote what it does into the model's extras). The head becomes a mesh of its own, so that only it carries the shapes.
func _lips() -> Dictionary:
	return _extras().get("lips", {})


func _extras() -> Dictionary:
	var j = JSON.parse_string(FileAccess.get_file_as_string(get_source_file()))
	return (j as Dictionary).get("extras", {}) if j is Dictionary else {}


func _shaped(n: String, shapes: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	m.resource_name = n
	m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for s in shapes:
		m.add_blend_shape(StringName(s))
	return m


func _beside(near: MeshInstance3D, n: String, mesh: Mesh, scene: Node) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = mesh
	mi.transform = near.transform
	near.get_parent().add_child(mi)
	mi.owner = scene
	mi.skin = near.skin
	mi.skeleton = near.skeleton
	return mi


func _raw(s: String) -> PackedByteArray:
	return Marshalls.base64_to_raw(s)


func _key(v: Vector3) -> Vector3i:
	return Vector3i((v * 1e5).round())


## The surface's points and normals in every shape: the points are known by their place (a seam's points lie on each other and go together; the lighter levels use the same places).
func _moved(all: Array, lips: Dictionary) -> Array:
	var where := {}
	var at := _raw(lips.at).to_float32_array()
	var n := int(lips.points)
	for i in n:
		where[_key(Vector3(at[i * 3], at[i * 3 + 1], at[i * 3 + 2]))] = i
	var go := _raw(lips.go)
	var turn := _raw(lips.turn)
	var step := float(lips.step)
	var v : PackedVector3Array = all[Mesh.ARRAY_VERTEX]
	var nr : PackedVector3Array = all[Mesh.ARRAY_NORMAL]
	var out := []
	for s in (lips.shapes as Array).size():
		var v2 := v.duplicate()
		var n2 := nr.duplicate()
		for i in v.size():
			var k : int = where.get(_key(v[i]), -1)
			if k < 0:
				continue
			var o := (s * n + k) * 3
			v2[i] += Vector3(go.decode_s16(o * 2), go.decode_s16(o * 2 + 2), go.decode_s16(o * 2 + 4)) * step
			n2[i] = (n2[i] + Vector3(turn.decode_s8(o), turn.decode_s8(o + 1), turn.decode_s8(o + 2)) / 127.0).normalized()
		out.append(_only(v2, n2, all[Mesh.ARRAY_TANGENT]))
	return out


func _only(v: PackedVector3Array, n: PackedVector3Array, t) -> Array:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TANGENT] = t
	return a


func _teeth(lips: Dictionary) -> ArrayMesh:
	var d : Dictionary = lips.teeth
	var n := int(d.points)
	var at := _raw(d.at).to_float32_array()
	var nr := _raw(d.normal).to_float32_array()
	var col := _raw(d.color)
	var ix := _raw(d.index)
	var go := _raw(d.go)
	var step := float(lips.step)
	var v := PackedVector3Array()
	var m := PackedVector3Array()
	var tan := PackedFloat32Array()              # (Godot 4.2 wants them on both sides where there are normals)
	var c := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for i in n:
		v.append(Vector3(at[i * 3], at[i * 3 + 1], at[i * 3 + 2]))
		m.append(Vector3(nr[i * 3], nr[i * 3 + 1], nr[i * 3 + 2]))
		var side := m[i].cross(Vector3.UP if absf(m[i].y) < 0.9 else Vector3.RIGHT).normalized()
		tan.append_array([side.x, side.y, side.z, 1.0])
		c.append(Color8(col[i * 3], col[i * 3 + 1], col[i * 3 + 2]))
		bones.append_array([int(d.bone), 0, 0, 0])
		weights.append_array([1.0, 0.0, 0.0, 0.0])
	var idx := PackedInt32Array()
	for i in ix.size() / 6:                     # (glTF's triangles go round the other way)
		idx.append_array([ix.decode_u16(i * 6), ix.decode_u16(i * 6 + 4), ix.decode_u16(i * 6 + 2)])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = m
	a[Mesh.ARRAY_TANGENT] = tan
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_BONES] = bones
	a[Mesh.ARRAY_WEIGHTS] = weights
	a[Mesh.ARRAY_INDEX] = idx
	var shapes := []
	for s in (lips.shapes as Array).size():
		var v2 := v.duplicate()
		for i in n:
			var o := (s * n + i) * 6
			v2[i] += Vector3(go.decode_s16(o), go.decode_s16(o + 2), go.decode_s16(o + 4)) * step
		shapes.append(_only(v2, m, tan))
	var mesh := _shaped("Teeth", lips.shapes)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, shapes)
	var mat := StandardMaterial3D.new()
	mat.resource_name = "Teeth"
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.32
	mesh.surface_set_material(0, mat)
	return mesh
#endregion
