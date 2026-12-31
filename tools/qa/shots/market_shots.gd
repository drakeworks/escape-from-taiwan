extends Node
## WP-073: views of Linjiang night market: the gate arch from Keelung Road, the street and its stalls, an
## open pharmacy and mini-mart, the camp's barricade, the camp, the temple, the clinic, the lane and the
## car park; the camp at night with its lights on; stage 2: an ambush (the camera stands where it fires:
## the shutter goes up and the infected come out).
## godot --path . --resolution 1280x720 res://tools/qa/shots/market_shots.tscn -- <out_dir>

## [name, feet position, look-at point, hour of the day]
const VIEWS := [
	["gate", Vector3(-536.0, 0.15, -10.0), Vector3(-580.0, 3.5, -10.0), 11.0],
	["street_east", Vector3(-558.0, 0.15, -7.5), Vector3(-620.0, 2.5, -10.0), 11.0],
	["street_mid", Vector3(-598.0, 0.15, -12.8), Vector3(-650.0, 2.5, -9.0), 15.0],
	["stalls", Vector3(-619.0, 0.15, -6.8), Vector3(-628.0, 1.2, -10.0), 11.0],
	["pharmacy", Vector3(-639.0, 0.15, -15.0), Vector3(-639.0, 1.0, -24.0), 11.0],
	["mart", Vector3(-638.0, 0.15, -4.0), Vector3(-638.0, 1.0, 4.0), 11.0],
	["barricade", Vector3(-646.0, 0.15, -10.0), Vector3(-656.0, 1.5, -10.0), 11.0],
	["camp", Vector3(-659.0, 0.15, -9.0), Vector3(-690.0, 2.5, -10.0), 11.0],
	["temple", Vector3(-679.0, 0.15, -11.0), Vector3(-679.0, 3.0, -30.0), 11.0],
	["clinic", Vector3(-687.0, 0.15, -8.0), Vector3(-687.0, 0.8, 3.0), 11.0],
	["lane", Vector3(-613.0, 0.15, 46.0), Vector3(-613.0, 2.0, 0.0), 11.0],
	["lot", Vector3(-618.0, 0.15, 20.0), Vector3(-670.0, 1.0, 35.0), 11.0],
	["ambush_shop", Vector3(-622.0, 0.15, -8.0), Vector3(-628.5, 1.5, -18.0), 11.0],
	["camp_night", Vector3(-659.0, 0.15, -9.0), Vector3(-690.0, 2.5, -10.0), 21.5],
	["street_night", Vector3(-620.0, 0.15, -12.8), Vector3(-660.0, 2.0, -10.0), 21.5],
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
		get_viewport().get_texture().get_image().save_png(out.path_join("market_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
