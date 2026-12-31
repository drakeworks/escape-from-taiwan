extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-232: the basin round the tower by itself under the city's light: BASIN_VIEWS "x,y,z,yaw,pitch;..." BASIN_HOUR; pictures /tmp/look/basin_N.jpg.
func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	root.add_child(light)
	var t := Time.get_ticks_msec()
	var b := BasinCity.new()
	root.add_child(b)
	print("BASIN built in %d ms" % (Time.get_ticks_msec() - t))
	if OS.get_environment("BASIN_CORE") != "0":
		var f := CityFabric.taipei([])
		root.add_child(f)
		f._make_far()
		f.set_process(false)
		var kit := MeshKit.new()
		T101Materials.apply(kit, ["asphalt"])
		kit.quad("asphalt", Vector3(-700, 0, -700), Vector3(700, 0, -700), Vector3(700, 0, 700), Vector3(-700, 0, 700), Vector3.UP)
		kit.build_into(root, "Core", false)
	light.call("set_time_of_day", float(OS.get_environment("BASIN_HOUR")) if OS.get_environment("BASIN_HOUR") != "" else 11.0)
	StreetKit.set_lit(clampf(float(light.get("night")) if light.get("night") != null else 0.0, 0.0, 1.0))
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 4000.0
	root.add_child(cam)
	cam.make_current()
	var n := 1
	for s in OS.get_environment("BASIN_VIEWS").split(";", false):
		var v := s.split_floats(",")
		cam.global_position = Vector3(v[0], v[1], v[2])
		cam.rotation = Vector3(deg_to_rad(v[4]), deg_to_rad(v[3]), 0)
		await frames(4)
		print("BASIN view %d: draws %d, primitives %d" % [n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/basin_%d.jpg" % n, 0.9)
		n += 1
	check(true, "looked")
