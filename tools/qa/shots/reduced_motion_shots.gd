extends Node
## WP-150 (D-216): reduced motion. The Accessibility tab with the switch on (the shake switch greyed); the main
## menu with reduced motion, taken twice 2 s apart (the two must match), and without it for comparison.
## godot --path . --resolution 1280x720 res://tools/qa/shots/reduced_motion_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _shot(name: String) -> Image:
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	print("shot " + name)
	return img


## The mean absolute difference of two pictures, 0-255.
func _diff(a: Image, b: Image) -> float:
	var da := a.get_data()
	var db := b.get_data()
	var s := 0
	var n := 0
	for i in range(0, mini(da.size(), db.size()), 97):
		s += absi(int(da[i]) - int(db[i]))
		n += 1
	return float(s) / maxf(1.0, n)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var acc := get_node(^"/root/Accessibility")
	acc.path = "user://shot_reduced_motion.cfg"
	acc.reset()
	# The tab.
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.09, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var opts := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as TabContainer
	bg.add_child(opts)
	opts.set_anchors_preset(Control.PRESET_FULL_RECT)
	opts.current_tab = opts.get_tab_count() - 1
	await get_tree().process_frame
	var panel := opts.find_child("AccessibilityPanel", true, false) as AccessibilityPanel
	panel.motion.button_pressed = true
	await get_tree().process_frame
	var scroll := panel.get_parent()
	while scroll and !(scroll is ScrollContainer):
		scroll = scroll.get_parent()
	if scroll:
		(scroll as ScrollContainer).ensure_control_visible(panel.motion)
	await _shot("reduced_motion_tab")
	bg.queue_free()
	# The menu, still, then moving.
	var menu := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	for i in 30:
		await get_tree().process_frame
	var a := await _shot("reduced_motion_menu_a")
	await get_tree().create_timer(2.0).timeout
	var b := await _shot("reduced_motion_menu_b")
	acc.set_option("reduced_motion", false)
	await get_tree().create_timer(2.0).timeout
	var c := await _shot("reduced_motion_menu_off_c")
	await get_tree().create_timer(2.0).timeout
	var d := await _shot("reduced_motion_menu_off_d")
	print("DIFF still %.3f moving %.3f" % [_diff(a, b), _diff(c, d)])
	acc.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(acc.path))
	get_tree().quit()
