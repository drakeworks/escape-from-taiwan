extends Node
## Screenshot driver (WP-029): status effect icons (bleeding, limp suppressed by painkillers).
## godot --path . res://tools/qa/shots/injury_shots.tscn -- <out_dir>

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
	p.global_position = Vector3(-40.5, 1.2, 140.0)
	p.rotation.y = 0.0
	var se := p.get_node("StatusEffects") as StatusEffects
	se.add(&"bleeding")
	se.add(&"limp")
	se.add(&"painkillers")
	se.tick(42.0)
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("injury_hud.png"))
	print("injury shots done")
	get_tree().quit()
