extends Node
## Screenshot driver (WP-039): mission tracker with a two-step mission and the marker on the target area.
## godot --path . res://tools/qa/shots/mission_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 30:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	p.global_position = Vector3(-40.5, 1.2, 150.0)
	p.rotation.y = 0.0
	var mm := get_node("/root/MissionManager")
	mm._scan("res://tools/qa/fixtures/missions")
	var a := ObjectiveArea.new()
	a.area_id = &"qa_kill_area"
	a.size = Vector3(12, 4, 12)
	region.add_child(a)
	a.global_position = Vector3(-40.0, 1.0, 112.0)
	mm.start(&"qa_obj_kill")
	mm.update_objective(&"qa_obj_kill", &"kill", 1)
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("mission_tracker.png"))
	print("mission shots done")
	get_tree().quit()
