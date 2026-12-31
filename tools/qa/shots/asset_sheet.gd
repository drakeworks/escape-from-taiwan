extends "res://tools/qa/test_case.gd"
## WP-179: contact sheets of the taken-in models (SHEET=props,guns,...; into SHEET_OUT): each scaled to one cell, its name
## and its size in the pack's own metres under it.
const COLS := 9

func run() -> void:
	var out := OS.get_environment("SHEET_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_COLOR
	we.environment.background_color = Color(0.62, 0.66, 0.7)
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.8, 0.85, 0.95)
	we.environment.ambient_light_energy = 0.6
	we.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.7, 0)
	sun.light_energy = 1.4
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(cam)
	cam.make_current()
	for dir in OS.get_environment("SHEET").split(","):
		var files := Array(DirAccess.get_files_at("res://assets/open/" + dir)).filter(func(f): return f.ends_with(".glb.import") or f.ends_with(".gltf.import")).map(func(f): return f.trim_suffix(".import"))
		var rows := 5
		for page in range(ceili(files.size() / float(COLS * rows))):
			var holder := Node3D.new()
			root.add_child(holder)
			for i in COLS * rows:
				var k := page * COLS * rows + i
				if k >= files.size():
					break
				var at := Vector3((i % COLS) * 1.3, -(i / COLS) * 1.45, 0)
				var ps := load("res://assets/open/%s/%s" % [dir, files[k]]) as PackedScene
				var note := "?"
				if ps:
					var n := ps.instantiate() as Node3D
					holder.add_child(n)
					var ab := AABB()
					var first := true
					for m in n.find_children("*", "MeshInstance3D", true, false):
						var b : AABB = m.global_transform * m.get_aabb()
						ab = b if first else ab.merge(b)
						first = false
					var s := 1.0 / maxf(0.001, maxf(ab.size.x, maxf(ab.size.y, ab.size.z)))
					n.rotation.y = 0.6
					n.scale = Vector3.ONE * s
					n.position = at - Basis(Vector3.UP, 0.6) * (ab.get_center() * s)
					note = "%.2f x %.2f x %.2f" % [ab.size.x, ab.size.y, ab.size.z]
				var l := Label3D.new()
				l.text = "%s\n%s" % [files[k].get_basename(), note]
				l.pixel_size = 0.0035
				l.font_size = 22
				l.outline_size = 6
				l.position = at + Vector3(0, -0.62, 1.0)
				holder.add_child(l)
			cam.size = 1.45 * rows
			cam.position = Vector3((COLS - 1) * 0.65, -1.45 * (rows - 1) * 0.5 - 0.05, 6.0)
			for i in 6:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/sheet_%s_%d.jpg" % [out, dir, page + 1], 0.88)
			holder.queue_free()
			await get_tree().process_frame
	check(true, "sheets drawn")
