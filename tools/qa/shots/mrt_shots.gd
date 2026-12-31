extends Node
## WP-072: views of Songshou MRT station: the entrance from the pavement, the stair down, the concourse,
## the platform with the stalled train; stage 2: the train's doors and inside, the cab, the staff door, a
## cross-passage, both tubes of the west tunnel, the maintenance room, the shaft, the work cart, the gate.
## godot --path . --resolution 1280x720 res://tools/qa/shots/mrt_shots.tscn -- <out_dir>

const VIEWS := [
	["entrance", Vector3(-181.0, 0.15, 112.0), Vector3(-185.0, 1.2, 100.0)],
	["stair_down", Vector3(-185.0, 0.15, 105.2), Vector3(-185.0, -4.0, 94.0)],
	["concourse", Vector3(-160.0, -5.0, 70.0), Vector3(-200.0, -3.6, 78.0)],
	["platform", Vector3(-135.0, -12.0, 73.0), Vector3(-200.0, -10.6, 77.0)],
	["tunnel_west", Vector3(-252.0, -13.1, 66.2), Vector3(-290.0, -11.5, 66.2)],
	["train_doors", Vector3(-215.0, -12.0, 76.5), Vector3(-212.0, -11.0, 82.1)],
	["train_inside", Vector3(-212.0, -12.0, 82.1), Vector3(-195.0, -11.2, 82.1)],
	["train_cab", Vector3(-234.0, -12.0, 82.1), Vector3(-238.0, -11.0, 82.1)],
	["staff_door", Vector3(-242.0, -12.0, 75.0), Vector3(-251.0, -11.0, 75.0)],
	["passage", Vector3(-256.7, -13.1, 73.0), Vector3(-256.7, -12.0, 66.0)],
	["tunnel_north", Vector3(-262.0, -12.8, 63.6), Vector3(-320.0, -11.6, 66.0)],
	["service_room", Vector3(-342.3, -13.1, 77.5), Vector3(-348.5, -12.4, 74.0)],
	["shaft", Vector3(-377.0, -13.1, 66.0), Vector3(-385.0, -9.0, 66.25)],
	["cart", Vector3(-440.0, -13.1, 65.0), Vector3(-452.0, -12.3, 67.5)],
	["gate", Vector3(-505.0, -12.8, 63.6), Vector3(-520.0, -11.0, 66.25)],
	["tunnel_south", Vector3(-400.0, -12.8, 86.4), Vector3(-460.0, -11.6, 84.0)],
]


func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var lighting := scene.get_node_or_null(^"Lighting")
	if lighting:
		lighting.call("set_time_of_day", 11.0)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	for v in VIEWS:
		p.global_position = v[1] + Vector3(0, 1.0, 0)
		await get_tree().process_frame
		cam.look_at(v[2], Vector3.UP)
		for i in 6:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("mrt_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
