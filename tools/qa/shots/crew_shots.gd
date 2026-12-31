extends Node
## WP-081 stage 2: the Harbour Crew and Victor (D-143). Story mode, the road done, Boss Fei met: Fei by the
## Crew's office, the office guard, the aisle's patrol, the cranes' and quay's guards; Victor and his three men by
## the Orient Star; at night, Fei's office and Victor at the quay.
## godot --path . --resolution 1280x720 res://tools/qa/shots/crew_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("crew_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached", "a3_ho_met", "a3_ho_pass", "a3_fei_met"]:
		mm.set_flag(f, true)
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
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	while d.guards.is_empty():
		await get_tree().process_frame
	for i in 60:
		await get_tree().process_frame
	await _shot("fei", Vector3(118.0, 1.0, -48.0), Vector3(123.5, 1.5, -50.0))
	await _shot("office", Vector3(104.0, 1.0, -24.0), Vector3(128.0, 2.0, -56.0))
	await _shot("office_guard", Vector3(115.0, 1.0, -58.0), Vector3(121.0, 1.4, -66.0))
	await _shot("aisle", Vector3(104.0, 1.0, -62.0), Vector3(104.0, 1.4, -90.0))
	await _shot("crane_guard", Vector3(72.0, 1.0, -140.0), Vector3(70.0, 1.4, -150.0))
	await _shot("victor", Vector3(77.0, 1.0, -236.0), Vector3(61.6, 1.4, -236.0))   # 15 m: outside VICTOR_RANGE, the scene not begun
	await _shot("victor_wide", Vector3(84.0, 1.0, -218.0), Vector3(58.0, 4.0, -240.0))
	lighting.call("set_time_of_day", 21.0)
	await get_tree().create_timer(1.0).timeout
	await _shot("night_fei", Vector3(116.0, 1.0, -46.0), Vector3(123.5, 1.5, -50.0))
	await _shot("night_victor", Vector3(77.0, 1.0, -233.0), Vector3(61.6, 1.4, -236.0))
	get_tree().quit()
