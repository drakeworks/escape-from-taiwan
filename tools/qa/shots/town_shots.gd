extends Node
## WP-080 stage 3: Keelung's hillside town (D-140). By day: the market's arch from the harbour road, the stalls
## and their lanterns, the arcade, an open shop, the lane west, Dianji Temple and its hall, the steps' lane, T1's
## lane, the stairs on T2, the lookout over the harbour, the Guanyin. At night: the market, the temple, the lookout.
## godot --path . --resolution 1280x720 res://tools/qa/shots/town_shots.tscn -- <out_dir>

var out := "/tmp/shots"
var cam : Camera3D
var p : Node3D


func _ready() -> void:
	_run.call_deferred()


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	p.global_position = at
	for i in 12:
		await get_tree().physics_frame
	cam.look_at(look, Vector3.UP)
	await get_tree().create_timer(0.6).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("town_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var scene := (load("res://game/world/regions/keelung/keelung_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var lighting := scene.get_node(^"Lighting")
	lighting.call("set_time_of_day", 14.0)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	k.exit.set_physics_process(false)
	await _shot("arch", Vector3(65.0, 1.0, -6.0), Vector3(65.0, 3.0, 30.0))
	await _shot("market", Vector3(59.0, 1.0, 18.0), Vector3(63.0, 2.4, 60.0))
	await _shot("lanterns", Vector3(60.0, 1.0, 36.0), Vector3(62.0, 2.2, 30.0))
	await _shot("arcade", Vector3(54.5, 1.0, 20.0), Vector3(54.5, 1.6, 70.0))
	await _shot("shop", Vector3(57.0, 1.0, 53.0), Vector3(46.0, 1.2, 53.0))
	await _shot("lane", Vector3(50.0, 1.0, 42.0), Vector3(-20.0, 1.5, 42.0))
	await _shot("temple", Vector3(65.0, 1.0, 84.0), Vector3(65.0, 5.0, 110.0))
	await _shot("hall", Vector3(65.0, 1.0, 109.0), Vector3(65.0, 2.2, 123.0))
	await _shot("steps", Vector3(36.0, 1.0, 96.0), Vector3(36.0, 4.0, 130.0))
	await _shot("t1", Vector3(30.0, 5.0, 132.0), Vector3(90.0, 5.0, 138.0))
	await _shot("t2_stairs", Vector3(49.0, 9.0, 148.0), Vector3(42.0, 10.5, 158.0))
	await _shot("lookout", Vector3(86.0, 13.0, 161.6), Vector3(20.0, 6.0, -120.0))
	await _shot("guanyin", Vector3(30.0, 1.0, -10.0), Vector3(160.0, 80.0, 60.0))
	lighting.call("set_time_of_day", 21.0)
	await get_tree().create_timer(1.0).timeout
	await _shot("night_market", Vector3(59.0, 1.0, 18.0), Vector3(63.0, 2.4, 60.0))
	await _shot("night_temple", Vector3(65.0, 1.0, 84.0), Vector3(65.0, 5.0, 110.0))
	await _shot("night_lookout", Vector3(86.0, 13.0, 161.6), Vector3(20.0, 6.0, -120.0))
	get_tree().quit()
