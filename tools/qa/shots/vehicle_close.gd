extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1200
## WP-228: vehicles seen from near under an open sky, one picture a view. SHOW="type,colour(hex),yaw,height,distance[,aim height[,aim z]];..." -> /tmp/look/car_N.jpg (or CAR_OUT).
func run() -> void:
	var vp := get_viewport()
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	env.environment.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.33, 0.48, 0.70)
	sky.sky_horizon_color = Color(0.72, 0.76, 0.80)
	sky.ground_bottom_color = Color(0.17, 0.16, 0.15)
	sky.ground_horizon_color = Color(0.46, 0.45, 0.43)
	env.environment.sky.sky_material = sky
	env.environment.ambient_light_energy = 0.8
	env.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, 32, 0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	add_child(sun)
	var g := MeshInstance3D.new()
	g.mesh = PlaneMesh.new()
	(g.mesh as PlaneMesh).size = Vector2(80, 80)
	g.material_override = StreetKit.ground_material("sand", 0.8)
	add_child(g)
	var cam := Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	cam.make_current()
	for l in get_tree().root.find_children("*", "CanvasLayer", true, false):
		l.visible = false
	var out := OS.get_environment("CAR_OUT") if OS.get_environment("CAR_OUT") != "" else "/tmp/look/car"
	var i := 0
	for s in OS.get_environment("SHOW").split(";"):
		var v := s.split(",")
		var mi := MeshInstance3D.new()
		mi.mesh = VehicleModels.mesh(v[0], Color(v[1]))
		add_child(mi)
		var yaw := deg_to_rad(float(v[2]))
		var aim := Vector3(0, float(v[5]) if v.size() > 5 else 0.75, float(v[6]) if v.size() > 6 else 0.0)
		cam.global_position = Vector3(sin(yaw) * float(v[4]), float(v[3]), cos(yaw) * float(v[4])) + Vector3(0, 0, aim.z)
		cam.look_at(aim)
		await frames(8)
		await RenderingServer.frame_post_draw
		i += 1
		vp.get_texture().get_image().save_jpg("%s_%d.jpg" % [out, i], 0.92)
		mi.queue_free()
		await frames(2)
	print("CARS ", i)
