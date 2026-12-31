extends Node
## WP-082 stage 4b: the plane's needs (D-150). Story mode at Songshan, Act 3 over: Amy by the plane, her hint; the
## fuel farm's hand pump; the parts cage, shut and forced; the run-up's infected crossing the apron; repaired.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act4pl_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("act4pl_%s.png" % view))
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
	Damageable.god_mode = true
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_authority_done", "a3_fei_met", "a3_done", "a4_papers_done", "a4_freighter_done"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/songshan/songshan_region.tscn", 15.0)
	var d := get_tree().get_first_node_in_group(&"act4_songshan") as Act4Songshan
	while d.amy == null:
		await get_tree().process_frame
	var a := Act4Songshan.AMY_SPOT
	await _shot("amy", a + Vector3(-3.5, 1.0, -2.0), a + Vector3(0, 1.4, 0))
	await get_tree().create_timer(1.0).timeout
	await _shot("amy_hint", a + Vector3(-3.5, 1.0, -2.0), a + Vector3(0, 1.4, 0))
	var pu := Act4Songshan.PUMP
	d.fill_drum()
	await _shot("pump", pu + Vector3(-1.0, 0.8, -2.2), pu)
	var c := Act4Songshan.CAGE
	await _shot("cage", c + Vector3(4.0, 0.4, -3.0), c)
	StoryKit.give(get_tree(), &"crowbar", 1)
	d.open_cage()
	await _shot("cage_open", c + Vector3(4.0, 0.4, -3.0), c)
	d.repair()
	await get_tree().create_timer(4.0).timeout
	await _shot("runup", SongshanRegion.PLANE + Vector3(0.0, 0.8, -12.0), Vector3(115.0, 1.0, -50.0))
	for inf in d.runup:
		if is_instance_valid(inf) and !inf.is_dead:
			inf.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	while !mm.get_flag("a4_plane_repaired", false):
		await get_tree().process_frame
	await _shot("repaired", a + Vector3(-3.5, 1.0, -2.0), SongshanRegion.PLANE + Vector3(0, 1.4, 0))
	get_tree().quit()
