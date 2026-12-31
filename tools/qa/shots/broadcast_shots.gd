extends Node
## WP-089 stage 3: the evidence to DJ Lulu (D-156). Story mode, Taipei, all four pieces held: the mission and Lulu at
## her desk from the door; at the desk, she takes them; then the endings' first page with her broadcast (staying,
## Penglai exposed).
## godot --path . --resolution 1280x720 res://tools/qa/shots/broadcast_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _grab(view: String) -> void:
	for i in 8:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("broadcast_%s.png" % view))
	print("shot ", view)


func _ready() -> void:
	EndFilm.enabled = false
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	LastNight.auto = false
	var mm := get_node(^"/root/MissionManager")
	for f in ["a1_done", "a2_done", "a2_studio_met", "a2_studio_done", "a2_lin_protect", "a1_hui_met", "a1_hui_home", "a2_jun_alive", "a1_kao", "a1_kao_pills_done",
			"a1_evidence_1", "a2_evidence_2", "a2_evidence_3", "a4_evidence_4"]:
		mm.set_flag(f, true)
	var scene := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(scene)
	get_tree().current_scene = scene
	for i in 40:
		await get_tree().process_frame
	var lighting := scene.get_node_or_null(^"Lighting")
	if lighting:
		lighting.call("set_time_of_day", 22.0)
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	p.set_physics_process(false)
	var cam := get_viewport().get_camera_3d()
	var d := scene.find_child("Act2Director", true, false) as Act2Director
	d._find_world()
	d._place_lulu()
	Broadcast.begin(get_tree())
	p.global_position = Vector3(-620.30, 10.30, 159.30)
	await get_tree().process_frame
	cam.look_at(d.lulu.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	await get_tree().create_timer(1.0).timeout
	await _grab("door")
	var at := d.lulu.global_position + Vector3(-1.6, 1.0, 0.0)
	p.global_position = at
	await get_tree().process_frame
	cam.look_at(d.lulu.global_position + Vector3(0, 1.3, 0), Vector3.UP)
	Broadcast.deliver(get_tree(), d.lulu)
	await get_tree().create_timer(1.0).timeout
	await _grab("delivered")
	var card := EndCard.show_for(get_tree(), &"stay")
	await get_tree().create_timer(3.0).timeout
	await _grab("ending")
	card.close()
	LastNight.auto = true
	get_tree().quit()
