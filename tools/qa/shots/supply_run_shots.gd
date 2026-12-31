extends Node
## Screenshot driver (WP-040): the Supply Run just started; the player on Lane A looking at the FamiWay marker.
## godot --path . res://tools/qa/shots/supply_run_shots.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	GameMode.set_mode(GameMode.Mode.STORY)
	var region := (load("res://game/world/regions/taipei/taipei_region.tscn") as PackedScene).instantiate()
	add_child(region)
	for i in 60:
		await get_tree().process_frame
	var p := get_tree().get_first_node_in_group("Player") as EFTPlayer
	p.global_position = Vector3(-40.0, 1.2, 140.0)
	p.rotation.y = 0.0
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("supply_run_start.png"))
	print("supply run shots done ", get_node("/root/MissionManager").is_active(&"supply_run"))
	get_tree().quit()
