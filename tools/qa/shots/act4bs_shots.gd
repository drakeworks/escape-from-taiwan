extends Node
## WP-082 stage 3: the boat's and staying's needs (D-148). Story mode, Act 3 over: the spares crate in the Zhonghe
## depot's pump house, opened (the pump, the infected coming); Captain Chen with the pump at Tamsui; the Nangang
## lab: the server terminal, the generator, the bioreactor's panel without power (red) and restarted (green).
## godot --path . --resolution 1280x720 res://tools/qa/shots/act4bs_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var scene : Node


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	if p:
		p.set_physics_process(false)
		p.global_position = at
		for i in 12:
			await get_tree().physics_frame
		get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("act4bs_%s.png" % view))
	print("shot ", view)


func _region(path: String, hour: float) -> void:
	if scene:
		scene.queue_free()
		await get_tree().process_frame
	scene = (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 60:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	if env:
		env.set_time_of_day(hour)


func _flags(list: Array) -> void:
	var mm := get_node(^"/root/MissionManager")
	for f in list:
		mm.set_flag(f, true)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	_flags(["a1_done", "a2_done", "a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in",
		"a3_first_trade", "a3_trade_done", "a3_dusk", "a3_hives_lit", "a3_night_held", "a3_amy_met", "a3_fireworks_done", "a3_park_seen",
		"a3_truck_diesel", "a3_truck_parts", "a3_truck_battery", "a3_truck_ready", "a3_truck_started", "a3_industrial_done",
		"a3_chen_met", "a3_chen_diesel", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat", "a3_authority_done", "a3_fei_met",
		"a3_crew_done", "a3_ho_announce", "a3_fei_price", "a3_chen_pump", "a3_amy_runway", "a3_done",
		"a2_lab_done", "a2_lin_decided", "a2_lin_home", "a2_lin_protect", "a4_papers_done", "a4_freighter_done"])
	await _region("res://game/world/regions/new_taipei/new_taipei_landing.tscn", 15.0)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	while !is_instance_valid(d.spares):
		await get_tree().process_frame
	await get_tree().create_timer(1.5).timeout
	var crate := Act3Director.SPARES
	await _shot("crate", Vector3(-431.6, 0.9, -17.2), crate)
	d.open_spares()
	await _shot("opened", Vector3(-431.6, 0.9, -17.2), crate)
	await get_tree().create_timer(2.0).timeout
	await _shot("coming", Vector3(-431.0, 0.6, -14.5), Vector3(-450.0, 1.0, -12.5))
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", 15.0)
	var t := get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	while t.stage != "done":
		await get_tree().process_frame
	await get_tree().create_timer(1.5).timeout
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	var c := t.chen.global_position
	await _shot("chen", c + Vector3(2.2, 0.6, 1.8), c + Vector3(0, 1.4, 0))
	await get_tree().create_timer(1.0).timeout
	await _shot("chen_pump", c + Vector3(2.2, 0.6, 1.8), c + Vector3(0, 1.4, 0))
	await _region("res://game/world/regions/taipei/taipei_region.tscn", 15.0)
	var lab := get_tree().get_first_node_in_group(&"nangang_lab") as NangangLab
	await get_tree().create_timer(2.0).timeout
	var ter := NangangLab.TERMINAL
	await _shot("terminal", ter + Vector3(0.3, 0.6, 3.4), ter + Vector3(0, 1.1, 0))
	lab.copy_research()
	await _shot("copied", ter + Vector3(0.3, 0.6, 3.4), ter + Vector3(0, 1.1, 0))
	var pan := NangangLab.PANEL
	await _shot("panel_dark", pan + Vector3(2.8, 0.6, 0.6), pan + Vector3(0, 1.4, 0))
	var gen := NangangLab.GENERATOR
	await _shot("generator", gen + Vector3(-2.5, 0.6, 5.0), gen + Vector3(0, 0.9, 0))
	StoryKit.give(get_tree(), &"fuel_can", 1)
	lab.fuel_generator()
	lab._read_panel()
	await _shot("panel_running", pan + Vector3(2.8, 0.6, 0.6), pan + Vector3(0, 1.4, 0))
	get_tree().quit()
