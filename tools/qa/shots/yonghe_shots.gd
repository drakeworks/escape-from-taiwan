extends Node
## WP-077 stage 1: Yonghe town (D-129). From the foot of the bridge west, the crossroads, Zhulin Road and the
## paifang, the Temple Watch's barricade, the plaza and the temple, the hall inside, the stage, the market
## lane, a shop, Yonghe Road's west end, the parking lot, an overview from above, the plaza at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/yonghe_shots.tscn -- <out_dir> [view ...]

const VIEWS := [
	["arrival", 15.0, Vector3(30.0, 1.0, 0.0), Vector3(-60.0, 4.0, 0.0)],
	["crossroads", 15.0, Vector3(-118.0, 1.0, -5.0), Vector3(-200.0, 4.0, 4.0)],
	["zhulin_north", 15.0, Vector3(-150.0, 1.0, -4.0), Vector3(-156.0, 4.0, 50.0)],
	["paifang", 15.0, Vector3(-150.0, 1.0, 40.0), Vector3(-176.0, 4.0, 48.0)],
	["watch_gate", 15.0, Vector3(-172.0, 1.0, 50.5), Vector3(-187.0, 2.2, 47.5)],
	["plaza", 15.0, Vector3(-200.0, 1.0, 40.0), Vector3(-232.0, 5.0, 66.0)],
	["temple_front", 15.0, Vector3(-230.0, 1.0, 46.0), Vector3(-230.0, 6.0, 70.0)],
	["temple_side", 11.0, Vector3(-209.0, 1.0, 49.0), Vector3(-231.0, 6.5, 70.0)],
	["hall_inside", 15.0, Vector3(-230.0, 1.45, 70.4), Vector3(-230.0, 2.4, 82.0)],
	["stage", 15.0, Vector3(-226.0, 1.0, 58.0), Vector3(-226.0, 3.2, 32.0)],
	["market_lane", 15.0, Vector3(-259.0, 1.0, 29.0), Vector3(-258.5, 1.6, 12.0)],
	["pharmacy", 15.0, Vector3(-220.0, 1.0, 9.5), Vector3(-220.0, 1.2, 20.0)],
	["west_end", 15.0, Vector3(-245.0, 1.0, 3.0), Vector3(-296.0, 2.5, 0.0)],
	["parking", 15.0, Vector3(-200.0, 1.0, -50.0), Vector3(-262.0, 0.5, -62.0)],
	["overview", 15.0, Vector3(-140.0, 70.0, -50.0), Vector3(-225.0, 0.0, 30.0)],
	["plaza_night", 21.5, Vector3(-204.0, 1.0, 36.0), Vector3(-232.0, 4.0, 62.0)],
]


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var only := args.slice(1)
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/new_taipei/new_taipei_landing.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lighting := scene.get_node(^"Lighting")
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	landing.exit.set_physics_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	for v in VIEWS:
		if !only.is_empty() and !only.has(v[0]):
			continue
		lighting.call("set_time_of_day", v[1])
		p.global_position = v[2]
		for i in 20:
			await get_tree().physics_frame
		cam.look_at(v[3], Vector3.UP)
		await get_tree().create_timer(0.8).timeout
		for i in 4:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("yonghe_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
