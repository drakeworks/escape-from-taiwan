extends Node
## WP-082 stage 4c: the runway (D-151). Story mode at Songshan, the plane repaired: the wrecks down runway 10/28, one
## close up, pushed onto the grass; the hold: the plane taxiing out with the first wave coming, on the taxiway; the
## plane at runway 10's threshold with Amy and the post, and at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/act4rw_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("act4rw_%s.png" % view))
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
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_authority_done", "a3_fei_met", "a3_done", "a4_papers_done", "a4_freighter_done",
			"a4_pump_done", "a4_stay_done", "a4_amy_hangar", "a4_avgas", "a4_cage_open", "a4_plane_repaired", "a4_plane_done"]:
		mm.set_flag(f, true)
	await _region("res://game/world/regions/songshan/songshan_region.tscn", 15.0)
	var d := get_tree().get_first_node_in_group(&"act4_songshan") as Act4Songshan
	while d.wrecks.is_empty():
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	await _shot("wrecks", Vector3(-250.0, 3.0, -100.0), Vector3(0.0, 0.0, -100.0))
	var w0 : Vector3 = (Act4Songshan.WRECKS[0] as Array)[1]
	await _shot("wreck", w0 + Vector3(5.0, 1.6, 4.0), w0 + Vector3(0, 0.8, 0))
	StorySequence.fast = true
	for i in 4:
		d.push_wreck(null, i)
	StorySequence.fast = false
	await _shot("pushed", w0 + Vector3(8.0, 1.6, -10.0), w0 + Vector3(0, 0.5, -30.0))
	await _shot("clear", Vector3(-250.0, 3.0, -100.0), Vector3(0.0, 0.0, -100.0))
	d.hold()
	await get_tree().create_timer(5.0).timeout
	await _shot("taxi", Vector3(115.0, 1.7, -62.0), d.region.plane.global_position + Vector3(0, 1.2, 0))
	await get_tree().create_timer(10.0).timeout
	await _shot("taxi_wave", d.region.plane.global_position + Vector3(-14.0, 1.7, -10.0), d.region.plane.global_position + Vector3(0, 1.2, 0))
	d.raid.fast = true
	while !mm.get_flag("a4_runway_cleared", false):
		for inf in d.raid.alive:
			if is_instance_valid(inf) and !inf.is_dead:
				inf.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(1.0).timeout
	var t := RunwayRaid.THRESHOLD
	await _shot("threshold", t + Vector3(-10.0, 1.7, 9.0), t + Vector3(0, 1.2, 0))
	await _shot("down_runway", t + Vector3(-8.0, 2.2, 0.0), Vector3(200.0, 0.5, -100.0))
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(21.5)
	await _shot("threshold_night", t + Vector3(-10.0, 1.7, 9.0), t + Vector3(0, 1.2, 0))
	get_tree().quit()
