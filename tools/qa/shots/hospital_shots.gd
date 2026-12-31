extends Node
## WP-074: views of Xinyi General Hospital: outside (from Shifu Road), the entrance,
## the ER bay; 1F (lobby, ER, corridor, radiology, the pharmacy door); the stairs and a jammed fire door;
## 8F, the trial ward (corridor, a patient room, the nurses' station, the trial lab, the records room);
## stage 2: the treatment room's ambush door (from just outside its trigger), the ward dark and flickering.
## godot --path . --resolution 1280x720 res://tools/qa/shots/hospital_shots.tscn -- <out_dir>

## [name, feet position, look-at point, hour of the day]
const VIEWS := [
	["exterior", Vector3(-188.00, 0.15, 188.00), Vector3(-150.00, 14.00, 228.00), 11.0],
	["entrance", Vector3(-157.00, 0.15, 199.00), Vector3(-157.00, 3.00, 214.00), 11.0],
	["er_bay", Vector3(-126.00, 0.15, 195.00), Vector3(-140.00, 2.00, 210.00), 15.0],
	["lobby", Vector3(-149.00, 0.25, 218.00), Vector3(-166.00, 1.50, 223.00), 11.0],
	["er", Vector3(-134.00, 0.25, 223.00), Vector3(-144.00, 1.00, 216.00), 11.0],
	["corridor_1f", Vector3(-121.50, 0.25, 229.00), Vector3(-165.00, 1.50, 229.00), 11.0],
	["radiology", Vector3(-158.50, 0.25, 231.60), Vector3(-163.90, 1.20, 234.00), 11.0],
	["pharmacy", Vector3(-148.00, 0.25, 231.60), Vector3(-146.00, 1.20, 241.00), 11.0],
	["stair_up", Vector3(-121.00, 0.25, 231.60), Vector3(-123.20, 3.25, 239.00), 11.0],
	["jammed_2f", Vector3(-122.00, 3.85, 232.60), Vector3(-122.00, 5.05, 230.00), 11.0],
	["ward", Vector3(-125.00, 25.45, 229.00), Vector3(-165.00, 26.95, 229.00), 11.0],
	["patient_room", Vector3(-152.00, 25.45, 226.00), Vector3(-152.00, 26.25, 216.00), 11.0],
	["station", Vector3(-140.00, 25.45, 228.60), Vector3(-127.00, 26.45, 221.00), 11.0],
	["trial_lab", Vector3(-161.90, 25.45, 232.00), Vector3(-166.00, 26.65, 240.00), 11.0],
	["ambush_door_8f", Vector3(-139.50, 25.45, 228.80), Vector3(-149.00, 26.65, 230.60), 11.0],
	["records", Vector3(-132.20, 25.45, 232.00), Vector3(-128.00, 26.25, 241.40), 11.0],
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
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	for v in VIEWS:
		if lighting:
			lighting.call("set_time_of_day", v[3])
		p.global_position = v[1] + Vector3(0, 1.0, 0)
		await get_tree().process_frame
		cam.look_at(v[2], Vector3.UP)
		for i in 8:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("hospital_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
