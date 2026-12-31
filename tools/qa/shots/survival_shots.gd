extends Node
## Screenshot driver (WP-028): HUD bars for health, stamina, hunger and thirst with hunger low.
## godot --path . res://tools/qa/shots/survival_shots.tscn -- <out_dir>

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
	var needs := p.get_node("SurvivalNeeds") as SurvivalNeeds
	p.get_attribute("hunger").set_attribute(26, 100)
	p.get_attribute("thirst").set_attribute(58, 100)
	needs.advance(1.0, 0.0)   # crosses into "low": hint shown
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("survival_hud.png"))
	print("survival shots done")
	get_tree().quit()
