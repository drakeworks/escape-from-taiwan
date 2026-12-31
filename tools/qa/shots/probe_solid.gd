extends "res://tools/qa/test_case.gd"
## Scratch: what is solid near given points (PROBE="region;x,y,z;...").
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.saving_enabled = false
	var a := OS.get_environment("PROBE").split(";")
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(StringName(a[0]))
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 200.0)
	get_node("/root/MissionManager").set_flag("a1_done", true)   # Taipei open
	await seconds(3.0)
	if a[1].split_floats(",")[1] > 15.0:
		var pl := find_player()
		pl.set_physics_process(false)
		for i in 200:
			var v0 := a[1].split_floats(",")
			pl.global_position = Vector3(v0[0], v0[1], v0[2])
			await get_tree().physics_frame
	var sp := find_player().get_world_3d().direct_space_state
	for i in range(1, a.size()):
		var v := a[i].split_floats(",")
		var at := Vector3(v[0], v[1], v[2])
		print("PROBE at %s" % at)
		for dx in range(-3, 4):
			var row := []
			for dz in range(-3, 4):
				var q := PhysicsRayQueryParameters3D.create(at + Vector3(dx, 2.0, dz), at + Vector3(dx, -30, dz), 11)
				var h := sp.intersect_ray(q)
				row.append("%.2f" % h.position.y if !h.is_empty() else "NONE")
			print("PROBE   x%+d: %s" % [dx, " ".join(row)])
		for dir in [Vector3(0, 0, 40), Vector3(0, 0, -40), Vector3(40, 0, 0), Vector3(-40, 0, 0)]:   # along the ground
			var h2 := sp.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + dir, 1))
			print("PROBE   along %s: %s" % [dir, "clear" if h2.is_empty() else "%s %s" % [h2.position, h2.collider.get_path()]])
		var q2 := PhysicsShapeQueryParameters3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(5, 3, 5)
		q2.shape = b
		q2.transform.origin = at
		q2.collision_mask = 11
		var seen := {}
		for h in sp.intersect_shape(q2, 60):
			seen[h.collider] = true
		for c in seen:
			var bx := AABB()
			var first := true
			for s in (c as Node).find_children("*", "CollisionShape3D", true, false):
				if s.shape:
					var x : AABB = s.global_transform * s.shape.get_debug_mesh().get_aabb()
					if x.grow(0.1).intersects(AABB(at - Vector3(2.5, 1.5, 2.5), Vector3(5, 3, 5))):
						print("PROBE   %s [%s] %s" % [String(c.get_path()).right(90), s.shape.get_class(), x if x.size.x < 40 else x.size])
