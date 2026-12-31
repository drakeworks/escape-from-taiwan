extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## Everything the stores sell on one table, as just built (no import needed): /tmp/look/goods_1.jpg (all), _2 to _4 (closer).
func run() -> void:
	var dir := ProjectSettings.globalize_path("res://assets/store/")
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(dir + "goods.gltf", st)
	var n := doc.generate_scene(st)
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.44, 0.46)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.86, 0.90, 0.95)
	env.environment.ambient_light_energy = 0.6
	env.environment.ssao_enabled = true
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	root.add_child(sun)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/street/part.gdshader")
	mat.set_shader_parameter("labels", ImageTexture.create_from_image(Image.load_from_file(dir + "goods.png")))
	mat.set_shader_parameter("grime", load("res://assets/street/walls/grime.png"))
	var k := 0
	for m in n.find_children("*", "", true, false):
		var mesh : Mesh = m.mesh.get_mesh() if m is ImporterMeshInstance3D else (m.mesh if m is MeshInstance3D else null)
		if mesh == null or String(m.name).ends_with("_far"):
			continue
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = MultiMesh.new()
		mi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		mi.multimesh.use_custom_data = true
		mi.multimesh.mesh = mesh
		mi.multimesh.instance_count = 1
		mi.multimesh.set_instance_custom_data(0, Color(1, 1, 1, -0.05))
		mi.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.UP, 0.25), Vector3((k % 11) * 0.24 - 1.2, (k / 11) * 0.26, -(k / 11) * 0.12)))
		mi.material_override = mat
		root.add_child(mi)
		k += 1
	for r in 5:
		var s := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(2.7, 0.01, 0.2)
		s.mesh = b
		s.position = Vector3(0, r * 0.26 - 0.006, -r * 0.12)
		root.add_child(s)
	var cam := Camera3D.new()
	cam.fov = 40.0
	root.add_child(cam)
	cam.make_current()
	var shot := 0
	for v : Array in [[Vector3(0, 0.75, 2.1), -5.0], [Vector3(-0.75, 0.45, 1.1), -8.0], [Vector3(0.7, 0.45, 1.1), -8.0], [Vector3(0, 1.0, 0.9), -8.0]]:
		cam.position = v[0]
		cam.rotation_degrees = Vector3(v[1], 0, 0)
		await frames(10)
		shot += 1
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/goods_%d.jpg" % shot, 0.92)
	print("GOODS %d" % k)
