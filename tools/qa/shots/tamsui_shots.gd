extends Node
## WP-079 stage 2: Tamsui (D-136). By day: the arrival down Zhongzheng Road, the old street and an open shop,
## the promenade, the ferry pier, the station, the lane up and Fort San Domingo, Fisherman's Wharf and Lover's
## Bridge, the beach and the Golden Harvest. With "nt" after the folder: New Taipei's gantry north to Tamsui.
## godot --path . --resolution 1280x720 res://tools/qa/shots/tamsui_shots.tscn -- <out_dir> [nt]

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
	get_viewport().get_texture().get_image().save_png(out.path_join("tamsui_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	var nt := args.size() > 1 and args[1] == "nt"
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var path := "res://game/world/regions/new_taipei/new_taipei_landing.tscn" if nt else "res://game/world/regions/tamsui/tamsui_region.tscn"
	var scene := (load(path) as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	scene.get_node(^"Lighting").call("set_time_of_day", 10.5)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	if nt:
		var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
		landing.exit.set_physics_process(false)
		landing.exit_tamsui.set_physics_process(false)
		await _shot("nt_gantry", Vector3(-150.0, 1.0, 36.0), Vector3(-152.0, 3.0, 64.0))
		get_tree().quit()
		return
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	t.exit.set_physics_process(false)
	await _shot("arrival", Vector3(172.0, 1.0, 2.0), Vector3(100.0, 2.0, 0.0))
	await _shot("old_street", Vector3(-4.0, 1.0, 3.5), Vector3(-40.0, 3.5, -4.0))
	var ag := t._lot_centre(-20.0, -1.0)
	await _shot("shop", Vector3(ag + 1.0, 1.0, -7.2), Vector3(ag - 1.0, 1.0, -19.0))
	await _shot("promenade", Vector3(70.0, 1.0, 54.0), Vector3(0.0, 2.0, 40.0))
	await _shot("pier", Vector3(40.0, 1.0, 52.0), Vector3(42.0, 1.0, 80.0))
	await _shot("station", Vector3(150.0, 1.0, -4.0), Vector3(155.0, 4.0, -30.0))
	await _shot("lane_up", Vector3(-40.0, 1.0, -14.0), Vector3(-40.0, 7.0, -70.0))
	await _shot("fort", Vector3(-30.0, TamsuiRegion.TERRACE_H + 1.0, -63.0), Vector3(-40.0, TamsuiRegion.TERRACE_H + 5.0, -86.0))
	await _shot("wharf", Vector3(-168.0, 1.0, 50.0), Vector3(-200.0, 4.0, TamsuiRegion.BRIDGE_Z))
	await _shot("bridge", Vector3(-188.0, 1.0, TamsuiRegion.BRIDGE_Z), Vector3(-212.0, 1.5, TamsuiRegion.BRIDGE_Z))
	await _shot("beach", Vector3(-240.0, 1.0, 20.0), TamsuiRegion.BOAT + Vector3(0, 1.0, 0))
	await _shot("boat", TamsuiRegion.BOAT + Vector3(10.0, 0.4, 9.0), TamsuiRegion.BOAT + Vector3(2.0, 1.5, 0))
	get_tree().quit()
