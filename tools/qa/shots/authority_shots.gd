extends Node
## WP-081 stage 1: the Port Authority (D-142). Story mode, the road done: Colonel Ho at his desk by the gate,
## the gate's guards through it, the yard's patrol, the terminal's and the berth's guards, the fort's; at night,
## Ho's desk under the floodlights.
## godot --path . --resolution 1280x720 res://tools/qa/shots/authority_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("authority_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached", "a3_ho_met"]:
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
	mm.set_flag("a3_ho_pass", true)   # the guards let the camera be
	await _shot("ho", Vector3(-93.0, 1.0, -9.0), Vector3(-94.0, 1.5, -14.4))
	await _shot("desk", Vector3(-97.5, 1.0, -10.5), Vector3(-93.5, 0.9, -13.5))
	await _shot("gate_guards", Vector3(-104.0, 1.0, -10.0), Vector3(-104.0, 1.4, -24.0))
	await _shot("yard", Vector3(-92.0, 1.0, -24.0), Vector3(-86.0, 1.2, -60.0))
	await _shot("terminal_guard", Vector3(-65.0, 1.0, -144.0), Vector3(-66.0, 1.3, -157.0))
	await _shot("berth_guard", Vector3(-74.0, 1.0, -218.0), Vector3(-80.0, 1.4, -228.0))
	await _shot("fort_guard", Vector3(-146.0, KeelungRegion.FORT_H + 1.0, -366.0), Vector3(-140.0, KeelungRegion.FORT_H + 1.3, -376.0))
	lighting.call("set_time_of_day", 21.0)
	await get_tree().create_timer(1.0).timeout
	await _shot("night_gate", Vector3(-92.0, 1.0, -4.0), Vector3(-100.0, 2.0, -18.0))
	get_tree().quit()
