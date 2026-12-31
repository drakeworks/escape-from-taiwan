extends Node
## WP-093 stage 4 (D-182): the weather outside Taipei. Keelung's harbour road and Tamsui's old street, clear at noon,
## in the rain at noon and in the rain at 21:30 (the Weather that RegionWeather adds in story mode, added here by
## hand: the region loads in free roam, without the story).
## godot --path . --resolution 1280x720 res://tools/qa/shots/region_weather_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var cam : Camera3D
var p : Node3D


func _ready() -> void:
	_run.call_deferred()


func _shot(name: String, at: Vector3, look: Vector3) -> void:
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	await get_tree().create_timer(1.2).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("shot ", name)


func _region(path: String, puddles: Array, views: Array) -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lighting := scene.get_node(^"Lighting")
	var w := Weather.new()
	w.name = "Weather"
	w.opening = false
	scene.add_child(w)
	w.add_puddles(puddles, RegionWeather.PUDDLE_DY)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	for v in views:
		for look in [["clear_noon", Weather.State.CLEAR, 0.0, 12.0], ["rain_noon", Weather.State.RAIN, 1.0, 12.0], ["rain_night", Weather.State.RAIN, 1.0, 21.5]]:
			w.set_state(look[1], true, look[2])
			lighting.call("set_time_of_day", look[3])
			await _shot("%s_%s" % [v[0], look[0]], v[1], v[2])
	scene.queue_free()
	for i in 5:
		await get_tree().process_frame


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	await _region("res://game/world/regions/keelung/keelung_region.tscn", [KeelungRegion.ROAD, KeelungRegion.FREEWAY],
		[["keelung_road", Vector3(-150.0, 1.0, -6.0), Vector3(-40.0, 2.0, -2.0)]])
	await _region("res://game/world/regions/tamsui/tamsui_region.tscn", [TamsuiRegion.ROAD],
		[["tamsui_street", Vector3(-40.0, 1.0, 0.0), Vector3(-120.0, 2.0, 0.0)]])
	get_tree().quit()
