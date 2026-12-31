extends Node
## WP-089 stage 2: the final choice (D-155). Story mode at Tamsui at dawn, the boat chosen and ready, Zhen with Ah-Hui,
## Uncle Kao, Maya and Dr. Lin: Leave at the Golden Harvest's post, "one place too few", the choice, then the ending
## with Dr. Lin's card (her offer accepted).
## godot --path . --resolution 1280x720 res://tools/qa/shots/final_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var scene : Node


func _ready() -> void:
	EndFilm.enabled = false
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
	get_viewport().get_texture().get_image().save_png(out.path_join("final_%s.png" % view))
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


func _grab(view: String) -> void:
	await get_tree().create_timer(0.5).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("final_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	LastNight.auto = false
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat", "a3_done", "a4_last_night_done",
			"a1_hui_met", "a1_hui_home", "a1_kao", "a1_kao_pills_done", "a2_maya_joined", "a2_lin_protect", "a2_jun_found", "a2_jun_alive"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", 5.2)
	var routes := get_node(^"/root/Routes")
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = t.departure.global_position + Vector3(2.5, 0.9, 2.0)
	get_viewport().get_camera_3d().look_at(t.departure.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	t.departure.use()
	while t.departure.box == null:
		await get_tree().process_frame
	await _grab("leave")
	t.departure.box.dialogue.choose(0)
	var fc : FinalChoice = null
	while fc == null or fc.box == null:
		fc = t.departure.get_node_or_null(^"FinalChoice") as FinalChoice
		await get_tree().process_frame
	await _grab("choice")
	var lin := 0
	for k in fc.options.size():
		if String(fc.options[k][2]).contains("Dr. Lin"):
			lin = k
	fc.box.dialogue.choose(lin)
	while EndCard.current == null:
		await get_tree().process_frame
	var card := EndCard.current
	await get_tree().create_timer(3.0).timeout
	await _grab("ending")
	for k in card.page_count() - 1:
		card.next_page()
		if card._heading.text == "Dr. Lin":
			await _grab("lin_card")
	card.close()
	LastNight.auto = true
	get_tree().quit()
