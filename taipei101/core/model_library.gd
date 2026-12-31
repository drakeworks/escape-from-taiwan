class_name ModelLibrary
## Imported models as merged meshes (WP-135, D-097): every MeshInstance3D of a model scene (glTF/GLB) or
## an OBJ mesh, flattened into one ArrayMesh with one surface per material, ready for MultiMesh and
## static props. Parts can be dropped by name, and the body can be scaled non-uniformly while wheels
## ("wheel" in the part name) keep round. Cached per argument set.
## (The vehicles are VehicleModels', WP-202.)

static var _cache := {}


## A merged mesh of [param path]. [param size]: if not zero, the result is scaled to fit it (x width,
## y height, z length; a 0 component takes the factor of z, or of y when z is 0 too: uniform). [param skip]:
## part names containing any of these are left out. [param material]: overrides every surface's material;
## [param remap]: surface name -> material, for the surfaces it names; or, with the key "by_colour", a
## Callable(albedo: Color) -> Material that picks one from the source material's colour (Godot's OBJ
## importer does not keep the .mtl names on the surfaces).
static func merged(path: String, size := Vector3.ZERO, skip: Array = [], material: Material = null, remap: Dictionary = {}) -> ArrayMesh:
	var rk := []
	for k in remap:
		rk.append("%s=%s" % [k, (remap[k] as Material).get_instance_id() if remap[k] is Material else str(remap[k])])
	var key := "%s|%s|%s|%s|%s" % [path, size, skip, material.get_instance_id() if material else 0, rk]
	if _cache.has(key):
		return _cache[key]
	var parts := _parts(path, skip)
	var aabb := AABB()
	var first := true
	for p in parts:
		var b : AABB = p[1] * (p[0] as Mesh).get_aabb()
		aabb = b if first else aabb.merge(b)
		first = false
	var scale := Vector3.ONE
	if size != Vector3.ZERO and aabb.size.y > 0.0 and aabb.size.z > 0.0:
		var base := size.z / aabb.size.z if size.z > 0.0 else size.y / aabb.size.y
		scale = Vector3(size.x / aabb.size.x if size.x > 0.0 else base, size.y / aabb.size.y if size.y > 0.0 else base,
			size.z / aabb.size.z if size.z > 0.0 else base)
	var by_mat := {}
	for p in parts:
		var mesh := p[0] as Mesh
		var xf : Transform3D = p[1]
		var wheel := String(p[2]).to_lower().contains("wheel")
		var t := Transform3D(Basis.from_scale(scale), Vector3.ZERO) * xf
		if wheel:   # round wheels: uniform scale about the wheel's own centre
			var ws := (scale.y + scale.z) * 0.5
			t = Transform3D(xf.basis.scaled(Vector3.ONE * ws), xf.origin * scale)
		for s in mesh.get_surface_count():
			var sname := (mesh as ArrayMesh).surface_get_name(s) if mesh is ArrayMesh else ""
			var m : Material = material if material else (remap[sname] if remap.has(sname) else mesh.surface_get_material(s))
			if !material and remap.has("by_colour") and mesh.surface_get_material(s) is BaseMaterial3D:
				m = (remap["by_colour"] as Callable).call((mesh.surface_get_material(s) as BaseMaterial3D).albedo_color)
			var mk := m.get_instance_id() if m else 0
			if !by_mat.has(mk):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				by_mat[mk] = [st, m]
			(by_mat[mk][0] as SurfaceTool).append_from(mesh, s, t)
	var out := ArrayMesh.new()
	for mk in by_mat:
		var st := by_mat[mk][0] as SurfaceTool
		st.set_material(by_mat[mk][1])
		st.commit(out)
	# Ground at y 0, centred on x / z.
	var oa := out.get_aabb()
	var shift := Vector3(-(oa.position.x + oa.size.x * 0.5), -oa.position.y, -(oa.position.z + oa.size.z * 0.5))
	if shift.length() > 0.001:
		out = _shifted(out, shift)
	_cache[key] = out
	return out


## Mesh parts of a scene or a single mesh: [mesh, transform relative to the root, name].
static func _parts(path: String, skip: Array) -> Array:
	var res := load(path)
	if res is Mesh:
		return [[res, Transform3D.IDENTITY, path.get_file()]]
	var out := []
	if !(res is PackedScene):
		push_warning("ModelLibrary: cannot load %s" % path)
		return out
	var root := (res as PackedScene).instantiate()
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		if skip.any(func(n): return String(mi.name).to_lower().contains(String(n).to_lower())):
			continue
		var t := Transform3D.IDENTITY
		var n : Node = mi
		while n != root and n is Node3D:
			t = (n as Node3D).transform * t
			n = n.get_parent()
		out.append([(mi as MeshInstance3D).mesh, t, mi.name])
	root.free()
	return out


static func _shifted(mesh: ArrayMesh, shift: Vector3) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var st := SurfaceTool.new()
		st.append_from(mesh, s, Transform3D(Basis.IDENTITY, shift))
		st.set_material(mesh.surface_get_material(s))
		st.commit(out)
	return out


static func clear_cache() -> void:
	_cache.clear()
