extends Node
## Screenshot driver (WP-003): the F3 debug overlay and the F1 developer console after a few commands.
## godot --path . res://tools/qa/shots/debug_shots.tscn -- <out_dir>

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
	var dt := get_node("/root/DevTools")
	dt.run("tp -40.5 1.2 140")
	dt.show_overlay(true)
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("debug_overlay.png"))
	dt.show_console(true)
	for c in ["help", "give bandage 2", "spawn infected 1", "time 18", "tp list"]:
		dt.run(c)
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("dev_console.png"))
	print("debug shots done")
	get_tree().quit()
