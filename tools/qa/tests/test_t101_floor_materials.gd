extends "res://tools/qa/test_case.gd"
## WP-240: building a floor of Taipei 101 makes no standard material of its own. Godot 4.2 takes one that is thrown away out of its list of changed materials
## without the list's lock; on the thread that builds the floors this could hang the game (a lift ride that never ended). Every storey is built twice: what the
## second one shows must be what the first one showed.


func _materials(n: Node) -> Dictionary:
	var out := {}
	var add := func(m: Material, where: String) -> void:
		while m:
			if m is BaseMaterial3D:
				out[m.get_instance_id()] = [m, where]
			m = m.next_pass
	for g in n.find_children("*", "GeometryInstance3D", true, false):
		add.call((g as GeometryInstance3D).material_override, g.name)
		add.call((g as GeometryInstance3D).material_overlay, g.name)
		var mesh : Mesh = null
		if g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
			for i in (g as MeshInstance3D).get_surface_override_material_count():
				add.call((g as MeshInstance3D).get_surface_override_material(i), g.name)
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh:
			mesh = (g as MultiMeshInstance3D).multimesh.mesh
		elif g is CPUParticles3D:
			mesh = (g as CPUParticles3D).mesh
		if mesh:
			for i in mesh.get_surface_count():
				add.call(mesh.surface_get_material(i), g.name)
	return out


## The standard materials the model files [param files] bring, by weak references: [WeakRef, file].
func _brought(files: Array) -> Array:
	var out := []
	for f : String in files:
		var n := (load(f) as PackedScene).instantiate()
		for mi : MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				if mi.mesh.surface_get_material(i) is BaseMaterial3D:
					out.append([weakref(mi.mesh.surface_get_material(i)), f.get_file()])
		n.free()
	return out


func run() -> void:
	await open_scene("res://taipei101/scenes/taipei101.tscn")
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	await wait_until(func(): return !streamer.is_building(), 20.0)
	streamer.set_process(false)
	var keys := []
	for f in range(-1, T101Spec.SKYLINE_FLOOR + 1):
		if f != 0 and T101Spec.is_playable(f):
			keys.append("T:%d" % f)
	for f in [-1, 1, 2, 3, 4, 5]:
		keys.append("P:%d" % f)
	for f in range(T101Spec.LOWEST_FLOOR, -1):
		keys.append("K:%d" % f)
	var own := {}
	var seen := 0
	for k : String in keys:
		var build : Callable = streamer.builders[k.get_slice(":", 0)]
		var first : Node3D = build.call(int(k.get_slice(":", 1)))
		if first == null:
			continue
		var a := _materials(first)
		var second : Node3D = build.call(int(k.get_slice(":", 1)))
		var b := _materials(second)
		for id in b:
			if !a.has(id):
				var m : Material = b[id][0]
				own["%s/%s" % [b[id][1], m.resource_name if m.resource_name != "" else m.resource_path.get_file()]] = k
		seen += b.size()
		HeadlessMeshKeeper.free_offtree(first)
		HeadlessMeshKeeper.free_offtree(second)
		await frames(1)
	check(keys.size() > 20 and seen > 100, "%d floors built twice, %d materials looked at" % [keys.size(), seen])
	check(own.is_empty(), "no floor makes standard materials of its own %s" % [own])

	# A model file brings a material of its own, and the game puts another in its place: the first must live on (this is where the lift ride hung).
	var parts := []
	for f in DirAccess.get_files_at(StreetKit.DIR):
		var part := f.trim_suffix(".import").trim_suffix(".gltf")
		if f.contains(".gltf") and !StreetKit._meshes.has(part) and !parts.has(part) and parts.size() < 30:
			parts.append(part)
	var files := parts.map(func(n: String) -> String: return StreetKit.DIR + n + ".gltf")
	var held := files.map(func(n: String) -> Resource: return load(n))      # (in the cache: the kit gets these very ones)
	var brought := _brought(files)
	for n : String in parts:
		StreetKit.part_mesh(n)
	held.clear()
	await frames(2)
	var gone := brought.filter(func(b: Array) -> bool: return (b[0] as WeakRef).get_ref() == null).map(func(b: Array) -> String: return b[1])
	check(parts.size() >= 5 and brought.size() >= 5 and gone.is_empty(), "the %d materials that %d model files brought are kept when others take their place (thrown away: %s)" % [brought.size(), parts.size(), gone])
