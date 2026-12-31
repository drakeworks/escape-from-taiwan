extends Node
## WP-100 (D-169): the main menu with Credits above Quit; the credits' top (the disclaimer, assets by group); further
## down (code and the licence texts).
## godot --path . --resolution 1280x720 res://tools/qa/shots/credits_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _grab(view: String) -> void:
	await get_tree().create_timer(0.6).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("credits_%s.png" % view))
	print("shot ", view)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var menu := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	for i in 10:
		await get_tree().process_frame
	var cb := menu.find_child("CreditsButton", true, false) as Button
	cb.grab_focus()
	await _grab("menu")
	var s : CreditsScreen = menu.open_credits()
	await get_tree().process_frame
	s.auto_scroll = false
	await _grab("top")
	s.text.get_v_scroll_bar().value = 700
	await _grab("code")
	s.text.get_v_scroll_bar().value = 1900
	await _grab("licences")
	get_tree().quit()
