extends Node
## WP-138/140: views of the trimmed Taipei 101 (and, WP-140, of the mall, lobby and skybridge) (only the story storeys built): the 89F observatory looking up
## the damper well (90F is sealed), the 35F sky lobby and the 33F offices.
## godot --path . --resolution 1280x720 res://tools/qa/shots/t101_trim_shots.tscn -- <out_dir>

const VIEWS := [
	# WP-140 picture review: a mall shop (its shelving), the back corridor, the lobby, the skybridge.
	["p2_shop", 2, Vector3(-150.0, 0.0, -38.0), Vector3(-153.0, -0.4, -56.0)],
	["p2_corridor", 2, Vector3(-140.0, 0.0, -59.0), Vector3(-160.0, 0.0, -59.0)],
	["lobby_1f", 1, Vector3(20.0, 0.0, 20.0), Vector3(0.0, 0.5, 0.0)],
	["p2_skybridge", 2, Vector3(-160.0, 0.0, -20.0), Vector3(-200.0, 0.0, -20.0)],
	["89f_damper_well", 89, Vector3(11.0, 0.0, 11.0), Vector3(0.0, 9.0, 0.0)],
	["35f_sky_lobby", 35, Vector3(20.0, 0.0, 6.0), Vector3(12.0, 1.0, 0.0)],
	["33f_offices", 33, Vector3(24.0, 0.0, 8.0), Vector3(14.0, 0.5, -14.0)],
]


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	T101Spec.playable_only = true
	T101Walkers.enabled = false
	var scene := (load("res://taipei101/scenes/taipei101.tscn") as PackedScene).instantiate()
	add_child(scene)
	for i in 30:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	for v in VIEWS:
		var y := T101Spec.elevation(v[1]) + 1.7
		p.global_position = v[2] + Vector3(0, y - 0.8, 0)
		await get_tree().process_frame
		var t_end := Time.get_ticks_msec() + 30000
		while Time.get_ticks_msec() < t_end and (streamer.is_building() or !streamer._queue.is_empty()):
			await get_tree().process_frame
		cam.look_at(v[3] + Vector3(0, y, 0), Vector3.UP)
		for i in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("trim_%s.png" % v[0]))
		print("shot ", v[0], " loaded ", streamer.loaded.keys())
	get_tree().quit()
