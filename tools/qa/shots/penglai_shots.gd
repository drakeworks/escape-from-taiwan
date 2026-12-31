extends Node
## WP-144: Penglai Security guards: close up at their post (day), from the player's side as one opens
## fire (a tracer, the flash), and at night.
## godot --path . --resolution 1280x720 res://tools/qa/shots/penglai_shots.tscn -- <out_dir>

const SPOT := Vector3(-40.5, 0.3, 128.0)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var lighting := scene.get_node_or_null(^"Lighting")
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var cam := get_viewport().get_camera_3d()
	var guards : Array[PenglaiGuard] = []
	for at in [SPOT, SPOT + Vector3(2.5, 0, 1.5)]:
		var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
		g.post_facing = Vector3(0, 0, -1)
		scene.add_child(g)
		g.global_position = at
		guards.append(g)
		g.perception.set_active(false)   # posed: they do not notice the camera yet
	if lighting:
		lighting.call("set_time_of_day", 11.0)
	p.set_physics_process(false)
	p.global_position = Vector3(-38.0, 1.3, 123.5)
	for i in 60:
		await get_tree().physics_frame
	for gd in guards:
		gd.perception.set_active(false)   # posed: they do not notice the camera
	cam.look_at(SPOT + Vector3(1.0, 1.2, 1.0), Vector3.UP)
	await _shot(out, "post")
	for gd in guards:
		gd.perception.set_active(true)
		gd.perception.light_override = 1.0
	p.global_position = SPOT + Vector3(-1.0, 1.0, -14.0)
	cam.look_at(SPOT + Vector3(0, 1.3, 0), Vector3.UP)
	var shots := [0]
	guards[0].shot_fired.connect(func(_h): shots[0] += 1)
	for i in 300:
		await get_tree().physics_frame
		if shots[0] > 0:
			break
	await _shot(out, "firing")
	if lighting:
		lighting.call("set_time_of_day", 21.5)
	for gd in guards:
		gd.perception.set_active(false)
	p.global_position = Vector3(-38.0, 1.3, 123.5)
	cam.look_at(SPOT + Vector3(1.0, 1.2, 1.0), Vector3.UP)
	await _shot(out, "night")
	get_tree().quit()


func _shot(out: String, n: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("penglai_%s.png" % n))
	print("shot ", n)
