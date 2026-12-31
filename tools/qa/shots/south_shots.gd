extends Node
## WP-077 stage 3: Zhonghe's south (D-131). An overview, Zhulin Road south, the school (gate, field, corridor,
## a classroom, the shelter), the hospital (outside, the emergency hall), Nanshan Road, the stairs, a terrace,
## the Earth God, the view from the lookout, the tunnel, the settlement at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/south_shots.tscn -- <out_dir> [view ...]

const VIEWS := [
	["overview", 15.0, Vector3(-40.0, 70.0, -40.0), Vector3(-200.0, 0.0, -150.0)],
	["zhulin_south", 15.0, Vector3(-147.0, 1.0, -58.0), Vector3(-152.0, 3.0, -150.0)],
	["school_gate", 15.0, Vector3(-150.0, 1.0, -100.0), Vector3(-200.0, 3.0, -100.0)],
	["school_field", 15.0, Vector3(-210.0, 1.0, -88.0), Vector3(-280.0, 5.0, -130.0)],
	["corridor", 15.0, Vector3(-283.0, 1.0, -88.0), Vector3(-283.0, 2.0, -130.0)],
	["classroom", 15.0, Vector3(-267.0, 1.0, -134.6), Vector3(-268.0, 1.2, -145.0)],
	["shelter", 15.0, Vector3(-194.5, 1.0, -115.0), Vector3(-188.0, 1.0, -136.0)],
	["hospital", 15.0, Vector3(-132.0, 1.0, -86.0), Vector3(-106.0, 5.0, -118.0)],
	["er_hall", 15.0, Vector3(-122.5, 1.0, -119.0), Vector3(-100.0, 1.0, -129.0)],
	["nanshan_rd", 15.0, Vector3(-165.0, 1.0, -151.0), Vector3(-260.0, 4.0, -156.0)],
	["stairs", 15.0, Vector3(-230.0, 1.0, -145.0), Vector3(-230.0, 6.0, -165.0)],
	["terrace_1", 15.0, Vector3(-292.0, 5.0, -160.0), Vector3(-200.0, 6.0, -166.0)],
	["earth_god", 15.0, Vector3(-236.0, 13.0, -193.5), Vector3(-236.0, 19.0, -206.0)],
	["lookout", 15.0, Vector3(-188.0, 13.0, -194.0), Vector3(-200.0, 4.0, -110.0)],
	["tunnel", 15.0, Vector3(-152.0, 1.0, -158.0), Vector3(-152.0, 2.0, -196.0)],
	["settlement_night", 21.5, Vector3(-252.0, 5.0, -158.0), Vector3(-200.0, 6.0, -166.0)],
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
		get_viewport().get_texture().get_image().save_png(out.path_join("south_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
