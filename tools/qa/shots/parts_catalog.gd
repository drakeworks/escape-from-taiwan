extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1800
## WP-224: every near model of assets/street (not its _far and _shade copies), each alone in one cell of a sheet, seen as one stands
## before it. CATALOG_OUT (folder), CATALOG_ONLY (names begin so, a,b,...), CATALOG_CELL (pixels, 300), CATALOG_COLS (6), CATALOG_ROWS (5).
func run() -> void:
	var out := OS.get_environment("CATALOG_OUT") if OS.get_environment("CATALOG_OUT") != "" else "/tmp/look/catalog"
	DirAccess.make_dir_recursive_absolute(out)
	var env_i := func(k: String, d: int) -> int: return int(OS.get_environment(k)) if OS.get_environment(k) != "" else d
	var cell : int = env_i.call("CATALOG_CELL", 300)
	var cols : int = env_i.call("CATALOG_COLS", 6)
	var rows : int = env_i.call("CATALOG_ROWS", 5)
	var names := []
	for f in DirAccess.get_files_at("res://assets/street"):
		var n := f.trim_suffix(".import")
		if n.ends_with(".gltf") and f.ends_with(".import") and !n.contains("_far") and !n.contains("_shade"):
			names.append(n.trim_suffix(".gltf"))
	names.sort()
	var only := OS.get_environment("CATALOG_ONLY")
	if only != "":
		var keep := only.split(",")
		names = names.filter(func(n): return Array(keep).any(func(k): return n.begins_with(k)))
	var vp := SubViewport.new()
	vp.size = Vector2i(cell, cell)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	get_tree().root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.44, 0.46)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.80, 0.86, 0.95)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 38, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.shadow_enabled = true
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 32.0
	vp.add_child(cam)
	cam.make_current()
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.position = Vector2(4, 1)
	vp.add_child(label)
	var sheet : Image = null
	var page := 0
	for i in names.size():
		var mi := StreetKit.single(names[i], Color(0.55, 0.60, 0.52), 0.15)
		vp.add_child(mi)
		var box := mi.get_aabb()
		label.text = "%s  %.2f" % [names[i], maxf(box.size.x, maxf(box.size.y, box.size.z))]
		var b := Basis.from_euler(Vector3(deg_to_rad(-16.0), deg_to_rad(28.0), 0))
		cam.global_transform = Transform3D(b, box.get_center() + b.z * (box.size.length() * 0.5 / tan(deg_to_rad(16.0)) * 1.0))
		cam.near = maxf(0.01, box.size.length() * 0.05)
		cam.far = box.size.length() * 12.0
		await frames(4)
		await RenderingServer.frame_post_draw
		var k : int = i % (cols * rows)
		if k == 0:
			sheet = Image.create(cols * cell, rows * cell, false, Image.FORMAT_RGB8)
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(im, Rect2i(0, 0, cell, cell), Vector2i((k % cols) * cell, (k / cols) * cell))
		if k == cols * rows - 1 or i == names.size() - 1:
			sheet.save_jpg("%s/parts_%02d.jpg" % [out, page], 0.9)
			page += 1
			print("CATALOG page ", page)
		mi.queue_free()
		await frames(1)
	print("CATALOG %d parts" % names.size())
