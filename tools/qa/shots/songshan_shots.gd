extends Node
## WP-082 stage 4a: Songshan Airport (D-149), free roam at 15:00 and at night: the arrival on Dunhua North Road, the
## terminal's front, its hall, the apron with the airliners, the hangar and the plane, the fuel farm, runway 10
## from its end, the tower; story mode: the plane's post.
## godot --path . --resolution 1280x720 res://tools/qa/shots/songshan_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("songshan_%s.png" % view))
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
	await _region("res://game/world/regions/songshan/songshan_region.tscn", 15.0)
	await get_tree().create_timer(2.0).timeout
	await _shot("arrival", SongshanRegion.ARRIVAL + Vector3(0, 0.7, 0), Vector3(-40.0, 4.0, 20.0))
	await _shot("front", Vector3(-30.0, 1.7, 52.0), Vector3(-75.0, 5.0, 28.0))
	await _shot("hall", Vector3(-125.0, 1.7, 22.0), Vector3(-40.0, 2.0, 10.0))
	await _shot("store", Vector3(-15.0, 1.7, 14.0), Vector3(-3.0, 1.0, 24.0))
	await _shot("apron", Vector3(-130.0, 1.7, -4.0), Vector3(-60.0, 3.0, -30.0))
	await _shot("hangar", Vector3(124.0, 1.7, -52.0), SongshanRegion.PLANE + Vector3(0, 1.5, 0))
	await _shot("plane", SongshanRegion.PLANE + Vector3(-6.0, 0.8, -6.0), SongshanRegion.PLANE + Vector3(0, 1.4, 0))
	await _shot("plane_side", SongshanRegion.PLANE + Vector3(8.0, 0.8, 4.0), SongshanRegion.PLANE + Vector3(0, 1.4, 1.0))
	await _shot("fuel_farm", Vector3(176.0, 1.7, -50.0), Vector3(192.0, 2.0, -22.0))
	await _shot("runway", Vector3(-262.0, 1.7, -100.0), Vector3(0.0, 0.0, -100.0))
	await _shot("overview", Vector3(-200.0, 30.0, 80.0), Vector3(0.0, 0.0, -50.0))
	await _shot("tower", Vector3(10.0, 1.7, -10.0), SongshanRegion.TOWER + Vector3(0, 20.0, 0))
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(22.0)
	await _shot("night_apron", Vector3(-130.0, 1.7, -4.0), Vector3(-60.0, 3.0, -30.0))
	await _shot("night_hall", Vector3(-125.0, 1.7, 22.0), Vector3(-40.0, 2.0, 10.0))
	get_tree().quit()
