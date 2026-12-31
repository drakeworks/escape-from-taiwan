extends Node
## WP-096 stage 1 (D-165): Taipei's car fields and trees in cells. Long views where near cars are full models
## and far ones the tinted boxes (their colours kept), and the trees full near and simple far.
## godot --path . --resolution 1280x720 res://tools/qa/shots/cells_shots.tscn -- <out_dir>

const VIEWS := [
	["xinyi_rd_west", Vector3(-150.0, 1.6, 96.0), Vector3(-600.0, 1.0, 96.0)],
	["songshou_rd", Vector3(60.0, 1.6, -80.0), Vector3(500.0, 1.0, -80.0)],
	["high_over_xinyi", Vector3(-60.0, 40.0, 160.0), Vector3(-260.0, 0.0, -40.0)],
]

var out := "/tmp/shots"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 60:
		await get_tree().process_frame
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(11.0)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	for v in VIEWS:
		p.global_position = v[1]
		for i in 6:
			await get_tree().physics_frame
		cam.look_at(v[2], Vector3.UP)
		await get_tree().create_timer(1.5).timeout
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("cells_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
