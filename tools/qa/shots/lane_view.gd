extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## One district by itself under the city's light, for quick looks while building it (WP-208).
## LANE_SCRIPT (default the Anhe lanes), LANE_VIEWS "x,y,z,yaw[,pitch];...", LANE_HOUR, LANE_RAIN 0..1, LANE_LAMP (a torch's strength); pictures to /tmp/look/lane_N.jpg.
func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	root.add_child(light)
	var script := OS.get_environment("LANE_SCRIPT")
	var lane := (load(script if script != "" else "res://game/world/regions/taipei/anhe/anhe_lanes.gd") as GDScript).new() as Node3D
	var t := Time.get_ticks_msec()
	root.add_child(lane)
	print("built in %d ms" % (Time.get_ticks_msec() - t))
	if OS.get_environment("LANE_HOUR") != "":
		light.call("set_time_of_day", float(OS.get_environment("LANE_HOUR")))
		await seconds(1.0)
	if OS.get_environment("LANE_RAIN") != "":
		var wet := float(OS.get_environment("LANE_RAIN"))
		StreetKit.set_wet(wet)
		var a := T101Materials.get_material("asphalt") as StandardMaterial3D
		a.roughness = lerpf(a.roughness, 0.12, wet)
		a.albedo_color *= lerpf(1.0, 0.55, wet)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	var cam := Camera3D.new()
	if OS.get_environment("LANE_LAMP") != "":   # the player's torch, for dark places
		var torch := SpotLight3D.new()
		torch.light_energy = float(OS.get_environment("LANE_LAMP"))
		torch.spot_range = 45.0
		torch.spot_angle = 60.0
		torch.spot_attenuation = 0.6
		torch.spot_angle_attenuation = 0.4
		cam.add_child(torch)
	cam.fov = 68.0
	cam.far = 4000.0   # as the player's
	root.add_child(cam)
	cam.make_current()
	var n := 1
	for s in OS.get_environment("LANE_VIEWS").split(";", false):
		var v := s.split_floats(",")
		cam.global_position = Vector3(v[0], v[1], v[2])
		cam.rotation = Vector3(deg_to_rad(v[4] if v.size() > 4 else 0.0), deg_to_rad(v[3]), 0)
		if lane.has_method("settle"):
			lane.call("settle", cam.global_position)
		var t0 := Time.get_ticks_msec()
		await frames(5)
		print("view %d: %d ms a frame, draws %d, primitives %d" % [n, (Time.get_ticks_msec() - t0) / 5, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		get_viewport().get_texture().get_image().save_jpg("/tmp/look/lane_%d.jpg" % n, 0.9)
		n += 1
	print("draws %d, primitives %d, objects %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
	check(n > 1, "%d pictures" % (n - 1))
