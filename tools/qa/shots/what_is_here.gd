extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## Scratch: names whatever is drawn within a small box: HERE="region;x,y,z,radius;..." (the city is built round each point first).
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	var a := OS.get_environment("HERE").split(";")
	await open_scene(a[0] if a[0].begins_with("res://") else get_node("/root/RegionManager").get_definition(StringName(a[0])).scene_path)
	await seconds(2.0)
	var p := find_player()
	p.set_physics_process(false)
	for i in range(1, a.size()):
		var v := a[i].split_floats(",")
		var c := Vector3(v[0], v[1], v[2])
		p.global_position = c
		await seconds(2.0)
		for f in get_tree().root.find_children("CityFabric", "", true, false):
			f.settle(c)
		await frames(5)
		var r : float = v[3]
		var box := AABB(c - Vector3.ONE * r, Vector3.ONE * r * 2.0)
		print("HERE ", a[i])
		for g : GeometryInstance3D in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
			if !g.is_visible_in_tree():
				continue
			var far := " range %.0f-%.0f" % [g.visibility_range_begin, g.visibility_range_end] if g.visibility_range_end > 0.0 or g.visibility_range_begin > 0.0 else ""
			if g is MultiMeshInstance3D and g.multimesh and g.multimesh.mesh:
				for k in g.multimesh.instance_count:
					var t : Transform3D = g.global_transform * g.multimesh.get_instance_transform(k)
					var w : AABB = t * g.multimesh.mesh.get_aabb()
					if w.intersects(box) and w.size.length() < 60.0:
						print("  MM ", g.get_path(), " #", k, " at ", t.origin.snapped(Vector3.ONE * 0.01), " size ", w.size.snapped(Vector3.ONE * 0.01), " ", g.multimesh.mesh.resource_path.get_file(), far)
			elif g is MeshInstance3D and g.mesh:
				var w : AABB = g.global_transform * g.mesh.get_aabb()
				if w.intersects(box) and w.size.length() < 60.0:
					print("  M  ", g.get_path(), " at ", g.global_position.snapped(Vector3.ONE * 0.01), " size ", w.size.snapped(Vector3.ONE * 0.01), " ", g.mesh.resource_path.get_file(), far)
	check(true, "done")
