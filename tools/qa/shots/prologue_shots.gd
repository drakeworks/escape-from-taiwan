extends Node
## WP-071: views of the FamiWay prologue: the shift from behind the counter, the shop front from the lane
## in the rain, and the shutter down from inside.
## godot --path . --resolution 1280x720 res://tools/qa/shots/prologue_shots.tscn -- <out_dir>


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	FamiWayPrologue.auto_run = false
	StorySequence.fast = true
	var pro := (load("res://game/story/prologue/famiway_prologue.tscn") as PackedScene).instantiate() as FamiWayPrologue
	add_child(pro)
	get_tree().current_scene = pro
	for i in 20:
		await get_tree().process_frame
	pro.start()
	var t_end := Time.get_ticks_msec() + 60000
	while pro.stage in ["", "shift"] and Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
	var p := StoryKit.player(get_tree())
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var counter := pro._counter_spot()
	await _shot(out, "prologue_counter", p, cam, counter + Vector3(0, 0, 0), pro.store.to_global(Vector3(0, 1.2, 1.5)))
	await _shot(out, "prologue_storefront", p, cam, Vector3(1.5, 0.1, 9.0), Vector3(0, 1.4, -2.0))
	await _shot(out, "prologue_window", p, cam, pro.store.to_global(Vector3(1.6, 0.1, -2.2)), Vector3(-2.0, 1.9, 14.0))
	await _shot(out, "prologue_lane", p, cam, Vector3(-12.0, 0.1, 9.0), Vector3(20.0, 3.4, 8.0))
	pro.shutter.close()
	for i in 10:
		await get_tree().process_frame
	await _shot(out, "prologue_shutter_down", p, cam, pro.store.to_global(Vector3(-1.0, 0.1, -3.0)), Vector3(0.5, 1.0, 0.2))
	get_tree().quit()


func _shot(out: String, n: String, p: Node3D, cam: Camera3D, at: Vector3, look: Vector3) -> void:
	p.global_position = at
	await get_tree().process_frame
	cam.look_at(look, Vector3.UP)
	for i in 6:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % n))
	if OS.get_environment("WHO") != "":
		for c in get_tree().current_scene.find_children("*", "AnimationPlayer", true, false):
			var o := c.owner if c.owner else c.get_parent()
			print("WHO ", c.get_path(), " ", (c.get_parent() as Node3D).global_position if c.get_parent() is Node3D else "", " plays ", c.current_animation, " ", c.is_playing(), " vis ", (c.get_parent() as Node3D).is_visible_in_tree() if c.get_parent() is Node3D else "")
	print("shot ", n)
