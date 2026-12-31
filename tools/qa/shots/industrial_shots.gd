extends Node
## WP-077 stage 2: the Zhonghe industrial park (D-130). From Yonghe Road, the gate, the road west, warehouse A
## (front, inside, the forklift, the office), the garage, the depot (the bund, the pump house), the truck yard,
## the container and scrap yards, an overview, the road at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/industrial_shots.tscn -- <out_dir> [view ...]

const VIEWS := [
	["from_yonghe", 15.0, Vector3(-250.0, 1.0, 2.0), Vector3(-300.0, 5.0, 0.0)],
	["gate", 15.0, Vector3(-288.0, 1.0, -3.0), Vector3(-340.0, 4.0, 0.0)],
	["road_west", 15.0, Vector3(-320.0, 1.0, 3.0), Vector3(-470.0, 3.0, 0.0)],
	["warehouse_front", 15.0, Vector3(-368.0, 1.0, 2.0), Vector3(-376.0, 5.0, 20.0)],
	["warehouse_inside", 15.0, Vector3(-383.0, 1.0, 22.0), Vector3(-368.0, 3.0, 45.0)],
	["forklift", 15.0, Vector3(-377.0, 1.0, 36.0), Vector3(-369.0, 1.0, 40.0)],
	["office", 15.0, Vector3(-393.0, 1.0, 49.0), Vector3(-394.0, 1.0, 58.0)],
	["garage", 15.0, Vector3(-321.0, 1.0, 5.0), Vector3(-321.0, 2.0, 26.0)],
	["depot", 15.0, Vector3(-436.0, 1.0, -5.0), Vector3(-452.0, 4.0, -40.0)],
	["bund_inside", 15.0, Vector3(-440.0, 1.0, -30.0), Vector3(-452.0, 5.0, -46.0)],
	["pump_house", 15.0, Vector3(-432.3, 1.0, -12.0), Vector3(-432.0, 1.0, -22.0)],
	["truck_yard", 15.0, Vector3(-372.0, 1.0, -14.0), Vector3(-386.0, 2.0, -55.0)],
	["container_yard", 15.0, Vector3(-400.0, 1.0, 62.0), Vector3(-440.0, 2.0, 76.0)],
	["scrap_yard", 15.0, Vector3(-338.0, 1.0, 60.0), Vector3(-318.0, 1.0, 72.0)],
	["overview", 15.0, Vector3(-270.0, 75.0, -70.0), Vector3(-390.0, 0.0, 10.0)],
	["night", 21.5, Vector3(-330.0, 1.0, -3.0), Vector3(-400.0, 3.0, 0.0)],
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
		get_viewport().get_texture().get_image().save_png(out.path_join("industrial_%s.png" % v[0]))
		print("shot ", v[0])
	get_tree().quit()
