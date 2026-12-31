extends Node
## WP-080 stage 1: Keelung, the road and the harbour head (D-138). By day: the freeway's jam, the tunnel's west
## mouth and inside, out of the east mouth, the harbour from the plaza, the Port Authority's wall, the station,
## the KEELUNG sign, Rensan Road's barricade. At night: out of the tunnel (lit like a fortress), the wall's
## floodlights.
## godot --path . --resolution 1280x720 res://tools/qa/shots/keelung_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("keelung_%s.png" % view))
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
	lighting.call("set_time_of_day", 15.0)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	k.exit.set_physics_process(false)
	await _shot("freeway", KeelungRegion.ARRIVAL + Vector3(2.0, 0.0, -3.0), Vector3(-400.0, 3.0, 0.0))
	await _shot("jam", Vector3(-450.0, 1.0, 5.0), Vector3(-395.0, 1.5, -2.0))
	await _shot("tunnel_west", Vector3(-370.0, 1.0, 2.0), Vector3(-330.0, 5.0, 0.0))
	await _shot("tunnel_inside", Vector3(-310.0, 1.0, 3.0), Vector3(-220.0, 2.0, 0.0))
	await _shot("tunnel_east", Vector3(-205.0, 1.0, 2.0), Vector3(-60.0, 4.0, -40.0))
	await _shot("harbour", Vector3(0.0, 1.0, -26.0), Vector3(0.0, 4.0, -250.0))
	await _shot("authority", Vector3(-100.0, 1.0, 6.0), Vector3(-110.0, 6.0, -30.0))
	await _shot("station", Vector3(-60.0, 1.0, -6.0), Vector3(-64.0, 7.0, 30.0))
	await _shot("sign", Vector3(-20.0, 1.0, -20.0), Vector3(150.0, 38.0, 0.0))
	await _shot("rensan", Vector3(62.0, 1.0, 2.0), Vector3(65.0, 1.5, 16.0))
	lighting.call("set_time_of_day", 20.5)
	await get_tree().create_timer(1.0).timeout
	await _shot("night_tunnel_east", Vector3(-205.0, 1.0, 2.0), Vector3(-60.0, 4.0, -40.0))
	await _shot("night_wall", Vector3(-140.0, 1.0, 8.0), Vector3(-110.0, 5.0, -20.0))
	get_tree().quit()
