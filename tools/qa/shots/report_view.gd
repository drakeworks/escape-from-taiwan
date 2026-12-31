extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 880
## WP-233: a report's view again (tools/qa/open_report.sh): its save is loaded and the picture taken from the same spot, at the same hour. <out>/here.jpg beside <out>/picture.jpg.
func run() -> void:
	var out := OS.get_cmdline_user_args()[1]
	var d : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("report.json")))
	GameMode.set_mode(GameMode.Mode.STORY)
	var from := out.path_join("save")
	if DirAccess.dir_exists_absolute(from):
		for f in DirAccess.get_files_at(from):
			var to := CogitoPlayerState.get_file_path("report") if f == "player.res" else CogitoSceneState.get_file_path("report", f.trim_suffix(".res"))
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(to.get_base_dir()))
			DirAccess.copy_absolute(from.path_join(f), ProjectSettings.globalize_path(to))
		CogitoSceneManager.load_game("report")
	else:
		CogitoSceneManager.start_new_game(String(d.scene))
	await wait_until(func(): return !CogitoSceneManager.is_loading and find_player() != null and get_tree().current_scene.scene_file_path == String(d.scene), 400.0)
	CogitoSceneManager.saving_enabled = false
	await seconds(3.0)
	if !d.has("camera"):
		check(false, "the report has no spot")
		return
	var at := Vector3(d.camera[0], d.camera[1], d.camera[2])
	var p := find_player()
	p.set_physics_process(false)
	for st in get_tree().get_nodes_in_group(&"t101_streamer"):
		if at.y > 30.0 and absf(at.x) < 40.0 and absf(at.z) < 40.0:
			st.load_now(["T:%d" % T101Spec.floor_at_height(at.y)])
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env and d.has("hour"):
		env.call("set_time_of_day", float(d.hour))
	var cam := Camera3D.new()
	cam.fov = get_viewport().get_camera_3d().fov
	cam.far = get_viewport().get_camera_3d().far
	get_tree().current_scene.add_child(cam)
	cam.make_current()
	cam.global_position = at
	cam.rotation = Vector3(deg_to_rad(float(d.looks[1])), deg_to_rad(float(d.looks[0])), 0)
	await seconds(1.0)
	await frames(6)
	get_viewport().get_texture().get_image().save_jpg(out.path_join("here.jpg"), 0.9)
	check(true, "drawn from %s" % at)
