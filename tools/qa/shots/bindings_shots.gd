extends Node
## WP-121: the Bindings tab (D-157): the top (the options, Movement), waiting for a key, a refusal, further down.
## godot --path . --resolution 1280x720 res://tools/qa/shots/bindings_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _grab(view: String) -> void:
	await get_tree().create_timer(0.4).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("bindings_%s.png" % view))
	print("shot ", view)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var ib := get_node(^"/root/InputBindings")
	ib.path = "user://shot_input_bindings.cfg"
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.09, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as TabContainer
	bg.add_child(menu)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in menu.get_tab_count():
		if menu.get_tab_title(i) == "Controls":
			menu.current_tab = i
	await get_tree().process_frame
	var panel := menu.find_child("BindingsPanel", true, false) as BindingsPanel
	await _grab("top")
	panel.begin(&"jump", "kbm")
	await _grab("waiting")
	var w : InputEvent = ib.binding(&"forward", "kbm")
	panel.capture(w)
	await _grab("refused")
	var scroll := menu.get_node(^"Bindings/ScrollContainer") as ScrollContainer
	scroll.scroll_vertical = 700
	await _grab("lower")
	ib.reset_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ib.path))
	ib.path = ib.PATH
	get_tree().quit()
