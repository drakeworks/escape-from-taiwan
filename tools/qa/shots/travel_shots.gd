extends Node
## WP-063: Taipei's west road out and its sign, the travel prompt, the journey card; New Taipei's landing:
## the arrival at the foot of the Fuhe Bridge, Yonghe Road from the town towards the bridge, the bridge deck
## and its exit back, the landing at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/travel_shots.tscn -- <out_dir>


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := await _load("res://game/world/regions/taipei/taipei_region.tscn")
	var lighting := scene.get_node(^"Lighting")
	lighting.call("set_time_of_day", 16.0)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var west := scene.get_node(^"ExitWestXinyiRd") as TravelExit
	west.set_physics_process(false)
	await _view(p, cam, Vector3(-655.0, 1.0, 80.0), Vector3(-686.0, 5.0, 75.0), out, "taipei_exit")
	get_node(^"/root/MissionManager").set_flag("a2_done", true)
	p.global_position = Vector3(-675.0, 1.0, 75.0)
	Travel.offer(west)   # as if walked in
	await _shot(out, "prompt")
	if DialogueBox.current(get_tree()):
		DialogueBox.current(get_tree()).dialogue.end()
	var card := StoryKit.card(get_tree(), "To New Taipei", "Infected on the road. You get past them, not cleanly.")
	await _shot(out, "card")
	card.queue_free()
	scene.queue_free()
	await get_tree().process_frame
	scene = await _load("res://game/world/regions/new_taipei/new_taipei_landing.tscn")
	lighting = scene.get_node(^"Lighting")
	lighting.call("set_time_of_day", 15.0)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	landing.exit.set_physics_process(false)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.set_process(false)
	await _view(p, cam, Vector3(30.0, 1.0, 0.0), Vector3(-40.0, 4.0, 0.0), out, "arrival")
	await _view(p, cam, Vector3(-40.0, 1.0, 3.0), Vector3(40.0, 4.0, 0.0), out, "to_bridge")
	await _view(p, cam, Vector3(80.0, NewTaipeiLanding.DECK_Y + 1.0, -2.0), Vector3(105.0, NewTaipeiLanding.DECK_Y + 4.0, 0.0), out, "deck_exit")
	lighting.call("set_time_of_day", 21.5)
	await _view(p, cam, Vector3(20.0, 1.0, -4.0), Vector3(-60.0, 5.0, 0.0), out, "night")
	get_tree().quit()


func _load(path: String) -> Node:
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	return scene


func _view(p: Node3D, cam: Camera3D, at: Vector3, look: Vector3, out: String, n: String) -> void:
	p.global_position = at
	for i in 20:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	await _shot(out, n)


func _shot(out: String, n: String) -> void:
	await get_tree().create_timer(0.8).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("travel_%s.png" % n))
	print("shot ", n)
