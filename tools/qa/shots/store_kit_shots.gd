extends Node3D
## Screenshot driver (WP-033): renders the kit test store for both brands. Run with a renderer:
## godot --path . res://tools/qa/shots/store_kit_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var root := self
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.09, 0.11, 0.17)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.45, 0.5, 0.6)
	e.ambient_light_energy = 0.45
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	sun.light_energy = 0.25
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 40)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.25, 0.25, 0.26)
	pm.material = gm
	ground.mesh = pm
	ground.position.y = -0.02
	root.add_child(ground)
	var layout := load("res://game/world/stores/layouts/kit_test.tres") as StoreLayout
	var b7 := load("res://game/world/stores/brands/7go.tres") as StoreBrand
	var bf := load("res://game/world/stores/brands/famiway.tres") as StoreBrand
	var s7 := StoreBuilder.build(layout, b7)
	s7.position = Vector3(-7, 0, 0)
	root.add_child(s7)
	var sf := StoreBuilder.build(layout, bf)
	sf.position = Vector3(7, 0, 0)
	root.add_child(sf)
	print("draw calls 7GO ", s7.draw_call_estimate(), " FamiWay ", sf.draw_call_estimate(), " containers ", sf.containers().size(), " appliances ", sf.appliances().size())
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	var shots := [
		["store_kit_exteriors", Vector3(0, 3.2, 17.0), Vector3(-8, 0, 0), 60.0],
		["store_kit_famiway_front", Vector3(7, 1.7, 7.0), Vector3(-4, 0, 0), 65.0],
		["store_kit_7go_front", Vector3(-7, 1.7, 7.0), Vector3(-4, 0, 0), 65.0],
		["store_kit_famiway_inside", Vector3(9.4, 1.65, -0.8), Vector3(-12, 28, 0), 78.0],
		["store_kit_7go_inside", Vector3(-4.6, 1.65, -0.8), Vector3(-12, 28, 0), 78.0],
		["store_kit_famiway_overhead", Vector3(7, 3.15, -5.0), Vector3(-90, 0, 0), 110.0],
	]
	for s in shots:
		cam.position = s[1]
		cam.rotation_degrees = s[2]
		cam.fov = s[3]
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % s[0]))
	# Power off view.
	sf.set_power(false)
	cam.position = Vector3(9.4, 1.65, -0.8)
	cam.rotation_degrees = Vector3(-12, 28, 0)
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("store_kit_famiway_power_off.png"))
	get_tree().quit()
