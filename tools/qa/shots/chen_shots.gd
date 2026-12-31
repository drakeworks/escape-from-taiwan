extends Node
## WP-079 stage 3: Captain Chen and the Golden Harvest (D-137). Story mode, Act 2 over, by day: Chen at the
## bow with his toolbox; the plank up to the deck; the deck from the top of the plank; Chen close.
## godot --path . --resolution 1280x720 res://tools/qa/shots/chen_shots.tscn -- <out_dir>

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
	get_viewport().get_texture().get_image().save_png(out.path_join("chen_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	Act3Tamsui.auto_run = false
	StorySequence.fast = true
	var scene := (load("res://game/world/regions/tamsui/tamsui_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	scene.get_node(^"Lighting").call("set_time_of_day", 15.5)
	p = get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	cam = get_viewport().get_camera_3d()
	for hud in get_tree().root.find_children("Player_HUD", "", true, false):
		(hud as CanvasItem).visible = false
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	t.exit.set_physics_process(false)
	var mm := get_node("/root/MissionManager")
	for f in ["a1_done", "a2_done", "a3_chen_met"]:   # met: so the meeting does not start while shooting
		mm.set_flag(f, true)
	var d := get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	d.region = t
	d._place()
	var c := d.chen.global_position
	await _shot("bow", c + Vector3(7.0, 1.0, 6.0), c + Vector3(-1.0, 1.0, -1.0))
	await _shot("chen", c + Vector3(1.8, 0.6, 2.6), c + Vector3(0, 1.5, 0))
	await _shot("plank", t.plank_foot + Vector3(1.5, 1.0, 4.5), t.plank_top + Vector3(0, 1.0, 0))
	await _shot("deck", t.plank_top + Vector3(0, 0.6, -0.6), t.plank_top + Vector3(-8.0, 1.5, -2.6))
	get_tree().quit()
