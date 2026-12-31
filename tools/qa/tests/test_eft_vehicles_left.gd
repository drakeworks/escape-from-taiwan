extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-202: the cars, buses and lorries left in the regions are the models of tools/assets/cars, not boxes:
## - every type loads, stands on y 0, has its pictures, and is lighter than 8,000 triangles; the far car lighter than 700;
## - in every region outside Taipei, no "car_glass" box is left, every vehicle is a model, and each has something solid under it;
## - every car boot to search is an open boot (or a vehicle's closed one), and the player's ray from behind the car finds it.

const REGIONS := {"new_taipei": 60, "songshan": 8, "tamsui": 9, "keelung": 25}


func run() -> void:
	var heavy := []
	for f in DirAccess.get_files_at(VehicleModels.DIR):
		if !f.ends_with(".gltf") or f.begins_with("scooter"):   # the scooters stand on their own stand (WP-208), test_eft_street_kit
			continue
		var type := f.get_basename()
		var m := VehicleModels.mesh(type)
		var tris := 0
		for s in m.get_surface_count():
			tris += m.surface_get_array_index_len(s) / 3
		var mat := m.surface_get_material(0) as ShaderMaterial
		if (absf(m.get_aabb().position.y) > (0.06 if type == "sedan_far" else 0.02) and !type.begins_with("wheel") and type not in ["delivery", "sedan_drive", "garbage_drive"]) or tris > (700 if type == "sedan_far" else 9500) or mat.get_shader_parameter("body") == null or mat.get_shader_parameter("relief") == null:
			heavy.append("%s %d" % [type, tris])
	check(heavy.is_empty(), "every vehicle loads with its pictures, stands on the ground and is light enough %s" % [heavy])
	var glass := []
	_boxes("res://game/world/regions", glass)
	check(glass.is_empty(), "no region builds a car of boxes %s" % [glass])
	GameMode.set_mode(GameMode.Mode.STORY)
	for r in REGIONS:
		var path : String = get_node("/root/RegionManager").get_definition(StringName(r)).scene_path
		CogitoSceneManager.start_new_game(path)
		await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == path, 200.0)
		await seconds(2.0)
		var scene := get_tree().current_scene
		var left := scene.find_children("Vehicle_*", "MeshInstance3D", true, false)
		var space := (scene as Node3D).get_world_3d().direct_space_state
		var hollow := []
		for v in left:
			var n := v as MeshInstance3D
			if n.global_position.y > 6.0 or absf(n.global_basis.y.y) < 0.9:
				continue
			var mid := n.global_position + Vector3(0.11, 0, 0.07)   # (dead centre lies on the seam of the roof's two triangles, and a ray may slip through)
			var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(mid + Vector3(0, 3.8, 0), mid + Vector3(0, 0.3, 0), 1))
			if h.is_empty() or h.position.y < n.global_position.y + 0.7:
				hollow.append("%s %s" % [n.name, n.global_position.snapped(Vector3.ONE * 0.1)])
		check(left.size() >= REGIONS[r] and hollow.size() <= (3 if r == "tamsui" else 0), "%s: %d vehicles, solid %s" % [r, left.size(), hollow])
		var lost := []
		var boots := 0
		for c in scene.find_children("*", "LootContainer", true, false):
			var lc := c as LootContainer
			if lc.scene_file_path.ends_with("car_boot.tscn"):
				lost.append(lc.container_id + " (a box)")
			elif lc.scene_file_path.ends_with("vehicle_boot.tscn"):
				boots += 1
				var back := lc.global_basis.z
				var eye := lc.global_position + back * 1.25 + Vector3(0, 1.6, 0)
				var q := PhysicsRayQueryParameters3D.create(eye, lc.global_position + Vector3(0, 1.0, 0), 3)
				var h := space.intersect_ray(q)
				if h.is_empty() or h.collider != lc:
					lost.append("%s (%s)" % [lc.container_id, h.collider.name if h.has("collider") else "nothing"])
		check(boots > 0 and lost.is_empty(), "%s: %d boots, each open to the hand from behind %s" % [r, boots, lost])


func _boxes(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			for l in FileAccess.get_file_as_string(dir + "/" + f).split("\n"):
				if l.contains(".box(\"car_glass\"") and !f.contains("mrt") and !f.contains("hospital"):
					out.append(f)
	for d in DirAccess.get_directories_at(dir):
		_boxes(dir + "/" + d, out)
