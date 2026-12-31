extends Node
## WP-082 stage 2: the Keelung routes' needs (D-147). Story mode at Keelung, Act 3 over: Colonel Ho's papers asked
## for and given; Boss Fei's price; the fort's searchlight at night, its switch, and the light out.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act4kl_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("act4kl_%s.png" % view))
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
	StorySequence.fast = true
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached", "a3_ho_met", "a3_ho_pass", "a3_berth_seen",
			"a3_authority_done", "a3_fei_met", "a3_victor_met", "a3_victor_escaped", "a3_crew_done", "a3_ho_announce", "a3_fei_price",
			"a3_chen_pump", "a3_amy_runway", "a3_done"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/keelung/keelung_region.tscn", 15.0)
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d.evaluate()
	await get_tree().create_timer(1.5).timeout
	d.check()
	await _shot("papers_asked", Act3Keelung.DESK + Vector3(0.3, 0.6, 2.6), Act3Keelung.HO_SPOT + Vector3(0, 1.3, 0))
	StoryKit.give(get_tree(), &"first_aid_kit", 2)
	StoryKit.give(get_tree(), &"fuel_can", 1)
	d.check()
	await _shot("papers_given", Act3Keelung.DESK + Vector3(0.3, 0.6, 2.6), Act3Keelung.HO_SPOT + Vector3(0, 1.3, 0))
	StoryKit.give(get_tree(), &"suppressant", 2)
	var at := Act3Keelung.FEI_TABLE + Vector3(-2.4, 0.6, 0.8)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	p.global_position = at
	d.pay_fei()
	await _shot("fei_price", at, Act3Keelung.FEI_TABLE + Vector3(0.5, 0.6, 0))
	var b := DialogueBox.current(get_tree())
	if b:
		b.dialogue.choose(2)
	await get_tree().create_timer(0.5).timeout
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(23.0)
	await _shot("light_on", Vector3(-112.0, KeelungRegion.FORT_H + 1.6, -400.0), Vector3(-126.0, KeelungRegion.FORT_H + 4.0, -413.5))
	await _shot("light_on_pool", Vector3(-126.0, KeelungRegion.FORT_H + 2.0, -418.0), Vector3(-170.0, 0.0, -330.0))
	await _shot("switch", Act3Keelung.SWITCH + Vector3(2.0, 0.6, 1.4), Act3Keelung.SWITCH)
	d.switch_off()
	for c in p.find_children("*", "", true, false):   # as after a real press: the prompt read again
		if c.has_method("interactive_object_exit"):
			c.interactive_object_exit()
	await _shot("switched", Act3Keelung.SWITCH + Vector3(2.0, 0.6, 1.4), Act3Keelung.SWITCH)
	await _shot("light_off", Vector3(-112.0, KeelungRegion.FORT_H + 1.6, -400.0), Vector3(-126.0, KeelungRegion.FORT_H + 4.0, -413.5))
	await _shot("light_off_pool", Vector3(-126.0, KeelungRegion.FORT_H + 2.0, -418.0), Vector3(-170.0, 0.0, -330.0))
	get_tree().quit()
