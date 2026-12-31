extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## Pictures of street and room parts as they were just built (no import needed): PARTS="name[:yaw[:#colour]],..." PARTS_DIR (a folder of
## .gltf files, assets/street when left out), PART_VIEW="yaw,pitch". Saves /tmp/look/part_N.jpg, one a part.
func _mesh(path: String) -> Mesh:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(path, st) != OK:
		return null
	var n := doc.generate_scene(st)
	for m in n.find_children("*", "", true, false) + [n]:
		if m is MeshInstance3D:
			return m.mesh
		if m is ImporterMeshInstance3D:
			return m.mesh.get_mesh()
	return null


func run() -> void:
	var dir := OS.get_environment("PARTS_DIR")
	if dir == "":
		dir = ProjectSettings.globalize_path("res://assets/street")
	var view := (OS.get_environment("PART_VIEW") if OS.get_environment("PART_VIEW") != "" else "28,-16").split_floats(",")
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.44, 0.46)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.80, 0.86, 0.95)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.environment.ssao_enabled = true
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 38, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	ground.mesh = PlaneMesh.new()
	(ground.mesh as PlaneMesh).size = Vector2(60, 60)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.35, 0.33)
	ground.material_override = gm
	root.add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 32.0
	root.add_child(cam)
	cam.make_current()
	if OS.get_environment("PARTS_DIR") != "":   # their own labels too
		var im := Image.load_from_file(dir + "/labels.png")
		im.generate_mipmaps()
		StreetKit.part_material().set_shader_parameter("labels", ImageTexture.create_from_image(im))
	var k := 0
	for spec in OS.get_environment("PARTS").split(","):
		var a := spec.split(":")
		var mesh := _mesh("%s/%s.gltf" % [dir, a[0]])
		if mesh == null:
			print("PART missing ", a[0])
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, deg_to_rad(float(a[1]) if a.size() > 1 else 0.0)), Vector3.ZERO))
		var c := (Color(a[2]) if a.size() > 2 else Color(0.55, 0.60, 0.52)).srgb_to_linear()
		mm.set_instance_custom_data(0, Color(c.r, c.g, c.b, -0.15))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = StreetKit.part_material()
		root.add_child(mi)
		var box := mi.get_aabb()
		ground.position.y = minf(box.position.y, 0.0) - 0.001
		var b := Basis.from_euler(Vector3(deg_to_rad(view[1]), deg_to_rad(view[0]), 0))
		cam.global_transform = Transform3D(b, box.get_center() + b.z * (box.size.length() * 0.5 / tan(deg_to_rad(16.0)) * 1.02))
		await frames(12)
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/part_%d.jpg" % (k + 1), 0.9)
		k += 1
		mi.queue_free()
		await frames(1)
	print("PARTS %d pictures" % k)
