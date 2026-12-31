extends Node
## WP-149 (D-215): the main menu over its backdrop, at two moments of the searchlight's sweep.
## godot --path . --resolution 1280x720 res://tools/qa/shots/menu_backdrop_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _shot(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot " + name)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var menu := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	for i in 30:
		await get_tree().process_frame
	var bd := menu.find_child("MenuBackdrop", true, false) as MenuBackdrop
	await _shot("menu_backdrop_a")
	bd._step(MenuBackdrop.BEAM_PERIOD * 0.5)
	await _shot("menu_backdrop_b")
	get_tree().quit()
