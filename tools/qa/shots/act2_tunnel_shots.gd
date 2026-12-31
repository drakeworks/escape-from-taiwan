extends Node
## WP-076 stage 1: through the tunnels: the flood gates shut and the winch, the gates up, the roof fall, the
## emergency door, the corridor, the escape stair (foot, half-way, top), exit 2 shut from the street, open
## from inside and from the street.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act2_tunnel_shots.tscn -- <out_dir>

## [name, feet position, look-at point, hour of the day]
const VIEWS := [
	["gate_shut", Vector3(-512.00, -12.80, 85.70), Vector3(-521.00, -11.00, 83.75), 11.0, false],
	["winch", Vector3(-514.50, -12.50, 85.30), Vector3(-517.00, -12.00, 86.80), 11.0, false],
	["exit_outside_shut", Vector3(-552.00, 0.15, 96.50), Vector3(-552.00, 1.60, 106.00), 11.0, false],
	["stair_top", Vector3(-550.80, 0.15, 112.00), Vector3(-552.00, 1.20, 104.00), 11.0, false],
	["gate_open", Vector3(-510.00, -12.80, 85.70), Vector3(-540.00, -11.00, 83.75), 11.0, true],
	["roof_fall", Vector3(-540.00, -12.80, 85.90), Vector3(-558.00, -11.50, 83.75), 11.0, true],
	["escape_door", Vector3(-548.00, -12.80, 84.50), Vector3(-552.00, -11.80, 88.50), 11.0, true],
	["corridor", Vector3(-552.00, -12.80, 88.50), Vector3(-552.00, -11.80, 104.00), 11.0, true],
	["stair_foot", Vector3(-552.00, -12.80, 105.00), Vector3(-553.20, -11.00, 113.00), 11.0, true],
	["stair_mid", Vector3(-550.80, -6.33, 107.30), Vector3(-553.20, -5.00, 113.00), 11.0, true],
	["exit_inside_open", Vector3(-552.00, 0.15, 108.00), Vector3(-552.00, 1.00, 98.00), 11.0, true],
	["exit_outside_open", Vector3(-548.00, 0.15, 99.00), Vector3(-552.50, 0.50, 109.00), 11.0, true],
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
	var st := scene.find_child("MrtStation", true, false) as MrtStation
	var anhe := scene.find_child("AnheLanes", true, false) as AnheLanes
	for v in VIEWS:
		if v[4] and st.gate_amount < 1.0:
			st.gate_amount = 1.0
			st._place_gates()
			anhe.exit_open = true
			anhe.exit_shutter.position.y = 2.7
		if lighting:
			lighting.call("set_time_of_day", v[3])
		p.global_position = v[1] + Vector3(0, 1.0, 0)
		await get_tree().process_frame
		cam.look_at(v[2], Vector3.UP)
		for i in 8:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("a2_tunnel_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
