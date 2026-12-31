extends Node
## WP-082 stage 5a: the last night (D-152). Story mode at Tamsui, the boat chosen and ready: Penglai's strike
## at dusk (19:20, inside its hours) arriving (seen from Zhen), Commander Ko and his team, Ko's words close up, Ko down.
## godot --path . --resolution 1280x720 res://tools/qa/shots/lastnight_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("lastnight_%s.png" % view))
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


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	LastNight.auto = false
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_industrial_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done",
			"a3_chen_joined", "a3_route_boat", "a3_authority_done", "a3_fei_met", "a3_done", "a4_papers_done", "a4_freighter_done", "a4_plane_done", "a4_stay_done", "a4_way_out"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", 19.3)   # dusk, inside the night's hours: the pictures can see
	var routes := get_node(^"/root/Routes")
	var ln := get_node(^"/root/LastNight")
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	for k in 60:
		ln.check()
		if ln.state == "strike":
			break
		await get_tree().create_timer(0.5).timeout
	await get_tree().create_timer(2.5).timeout
	var ko : Node3D = ln.ko
	if ko == null:
		get_tree().quit()
		return
	await _shot("arriving", p.global_position + Vector3(0, 0.7, 0), ko.global_position + Vector3(0, 1.4, 0))
	await _shot("team", ko.global_position + Vector3(4.0, 2.5, 6.0), ko.global_position + Vector3(0, 1.0, 0))
	p.global_position = ko.global_position + Vector3(7.0, 0.5, 0.0)
	ln.check()
	await get_tree().create_timer(2.5).timeout
	await _shot("ko", ko.global_position + Vector3(4.0, 1.6, 1.5), ko.global_position + Vector3(0, 1.6, 0))
	ko.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	await get_tree().create_timer(2.0).timeout
	await _shot("ko_down", ko.global_position + Vector3(3.0, 2.0, 3.0), ko.global_position)
	LastNight.auto = true
	get_tree().quit()
