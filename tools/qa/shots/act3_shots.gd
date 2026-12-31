extends Node
## WP-078 stage 1: the Temple Watch (D-132). Drives Act3Director through its beats in fast mode and shoots:
## Master Wang behind the shut gate, the incense in Fu-long Incense, the incense burning on the altar, the gate
## open onto the plaza, Wang by the censer, the guards from inside, the cot kept for Zhen in the camp.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act3_shots.tscn -- <out_dir>

const ACT2 := ["a1_done", "a2_daan_done", "a2_studio_done", "a2_market_done", "a2_hospital_done", "a2_lab_done", "a2_done"]


func _ready() -> void:
	_run.call_deferred()


func _shot(cam: Camera3D, p: Node3D, out: String, view: String, at: Vector3, look: Vector3) -> void:
	p.global_position = at
	for i in 20:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("act3_%s.png" % view))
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
	for f in ACT2:
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	p.global_position = Vector3(-170.0, 1.0, 40.0)
	d.evaluate()
	while d.stage != "arrival":
		await get_tree().process_frame
	await _shot(cam, p, out, "gate_shut", Vector3(-180.5, 1.0, 47.0), Vector3(-187.5, 1.5, 48.2))
	mm.set_flag("a3_wang_met", true)   # the lines are the test's: here, straight to the incense
	while d.incense_pickup == null:
		await get_tree().create_timer(0.3).timeout
	await _shot(cam, p, out, "incense_shop", Vector3(-164.5, 1.0, 55.5), Vector3(-167.2, 0.3, 57.0))
	StoryKit.give(get_tree(), Act3Director.INCENSE, 3)
	await get_tree().create_timer(1.0).timeout
	d.altar.interact(null)
	while !mm.get_flag("a3_gate_open", false):
		await get_tree().process_frame
	await _shot(cam, p, out, "altar_lit", Vector3(-181.0, 1.0, 49.6), Vector3(-182.7, 1.1, 51.4))
	await _shot(cam, p, out, "gate_open", Vector3(-176.0, 1.0, 48.0), Vector3(-205.0, 2.0, 48.5))
	var t := 0.0
	while d.wang.global_position.distance_to(Act3Director.WANG_PLAZA) > 2.0 and t < 60.0:
		await get_tree().create_timer(0.5).timeout
		t += 0.5
	await _shot(cam, p, out, "wang_censer", Vector3(-222.0, 1.0, 45.0), Vector3(-229.5, 1.4, 53.0))
	await _shot(cam, p, out, "guards_inside", Vector3(-196.0, 1.0, 49.0), Vector3(-187.0, 1.3, 48.0))
	await _shot(cam, p, out, "camp_cot", Vector3(-243.0, 1.0, 35.5), Vector3(-247.0, 0.4, 39.4))
	get_tree().quit()
