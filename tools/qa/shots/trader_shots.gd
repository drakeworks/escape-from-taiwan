extends Node
## WP-078 stage 2: the trading outpost (D-133). With Zhen inside the walls, shoots Sister Hsu's stall from the
## plaza and close up, then the trade menu open with a trade set up (refused, then balanced).
## godot --path . --resolution 1280x720 res://tools/qa/shots/trader_shots.tscn -- <out_dir>

const FLAGS := ["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in"]


func _ready() -> void:
	_run.call_deferred()


func _shot(cam: Camera3D, p: Node3D, out: String, view: String, at: Vector3, look: Vector3) -> void:
	if p:
		p.global_position = at
	for i in 20:
		await get_tree().physics_frame
	if p:
		cam.look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("trader_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Act3Director.auto_run = false
	StorySequence.fast = true
	var scene := (load("res://game/world/regions/new_taipei/new_taipei_landing.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	scene.get_node(^"Lighting").call("set_time_of_day", 16.0)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	landing.exit.set_physics_process(false)
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var mm := get_node("/root/MissionManager")
	for f in FLAGS:
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	p.global_position = Vector3(-250.0, 1.0, 40.0)
	d.evaluate()
	while d.trade_prop == null:
		await get_tree().process_frame
	await _shot(cam, p, out, "stall_plaza", Vector3(-249.0, 1.0, 41.0), Vector3(-261.0, 1.3, 36.0))
	await _shot(cam, p, out, "stall_close", Vector3(-257.6, 1.0, 37.6), Vector3(-261.0, 1.2, 36.0))
	for it in [[&"bandage", 2], [&"batteries", 1], [&"chef_cleaver", 1], [&"metal_pipe", 1], [&"canned_food", 1]]:
		StoryKit.give(get_tree(), it[0], it[1])
	d.open_trade(null)
	var m := d.trade_menu
	m.set_take(&"bottled_water", 2)
	m.set_take(&"incense_sticks", 2)
	m.set_give(&"chef_cleaver", 1)
	await _shot(cam, null, out, "menu_short", Vector3.ZERO, Vector3.ZERO)
	m.set_give(&"bandage", 2)
	m.set_give(&"batteries", 1)
	await _shot(cam, null, out, "menu_balanced", Vector3.ZERO, Vector3.ZERO)
	m.confirm()
	await _shot(cam, null, out, "menu_done", Vector3.ZERO, Vector3.ZERO)
	get_tree().quit()
