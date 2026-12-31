extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1500
## Scratch: pictures from given eye points (LOOK="region;x,y,z,yaw[,pitch[,hour]];..."), LOOK_OUT: the folder (else /tmp/look).
## On a Mac: through tools/qa/visual/quietly.sh.
func run() -> void:
	var out := OS.get_environment("LOOK_OUT") if OS.get_environment("LOOK_OUT") != "" else "/tmp/look"
	DirAccess.make_dir_recursive_absolute(out)
	var hands := preload("res://tools/qa/visual/hands_off.gd").new()
	hands.size = Vector2i(1280, 720)
	get_tree().root.add_child.call_deferred(hands)
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.switch_active_slot_to("qa_look")
	CogitoSceneManager.saving_enabled = false
	var a := OS.get_environment("LOOK").split(";")
	var scene_path : String = a[0] if a[0].begins_with("res://") else get_node("/root/RegionManager").get_definition(StringName(a[0])).scene_path
	CogitoSceneManager.start_new_game(scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == scene_path, 200.0)
	await seconds(3.0)
	var p := find_player()
	p.set_physics_process(false)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 4000.0
	get_tree().current_scene.add_child(cam)
	cam.make_current()
	await seconds(0.5)
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false) + get_tree().root.find_children("Player_HUD", "", true, false):
		c.visible = false
	var hour := OS.get_environment("LOOK_HOUR")
	if hour != "":
		for l in get_tree().get_nodes_in_group(&"t101_lighting") + get_tree().root.find_children("*", "T101Lighting", true, false):
			l.set_time_of_day(float(hour))
	var sky := OS.get_environment("LOOK_WEATHER")   # 0 clear, 1 overcast, 2 rain, 3 fog, 4 storm
	if sky != "" and Weather.find(get_tree()):
		Weather.find(get_tree()).set_state(int(sky), true, 1.0 if int(sky) == 2 else -1.0, 9999.0)
	if OS.get_environment("LOOK_POWER") != "" and T101Access.find(get_tree()):
		T101Access.find(get_tree()).set_power(true)
	await seconds(1.0)
	for i in range(1, a.size()):
		var v := a[i].split_floats(",")
		p.global_position = Vector3(v[0], v[1] - 0.8, v[2])
		var tower := get_tree().get_first_node_in_group(&"t101_streamer")
		if tower and absf(v[0]) < 40.0 and absf(v[2]) < 40.0:     # inside the tower: its floor is built first
			var fl := 102 if v[1] > T101Spec.SKYLINE_460_DECK else T101Spec.floor_at_height(v[1])
			tower.load_now(["T:%d" % fl] if fl < 88 or fl > 91 else ["T:88", "T:89", "T:91"])
		if v.size() > 5:             # (a sixth number: at that hour)
			for l in get_tree().root.find_children("*", "T101Lighting", true, false):
				l.set_time_of_day(v[5])
		await seconds(1.0)
		for f in get_tree().root.find_children("CityFabric", "", true, false):
			f.settle(Vector3(v[0], v[1], v[2]))
		cam.make_current()
		cam.global_position = Vector3(v[0], v[1], v[2])
		cam.rotation = Vector3(deg_to_rad(v[4] if v.size() > 4 else -4.0), deg_to_rad(v[3]), 0)
		await seconds(0.35)       # (RoomSet looks for the camera five times a second)
		for k in 4:
			await frames(1)
			RenderingServer.force_draw(false, 1.0 / 60.0)
		print("LOOK %d: draws %d, primitives %d" % [i, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		get_viewport().get_texture().get_image().save_jpg("%s/%s_%d.jpg" % [out, a[0].get_file().get_basename(), i], 0.85)
	print("LOOK done")
