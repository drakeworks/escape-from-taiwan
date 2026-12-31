extends Node
## WP-098 stage 1 (D-166): the Accessibility tab (with the deuteranopia palette's swatches), and in play the HUD
## bars under the normal, deuteranopia and tritanopia palettes, with a large subtitle line.
## godot --path . --resolution 1280x720 res://tools/qa/shots/accessibility_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _grab(view: String) -> void:
	await get_tree().create_timer(0.5).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("access_%s.png" % view))
	print("shot ", view)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var acc := get_node(^"/root/Accessibility")
	acc.path = "user://shot_accessibility.cfg"
	acc.reset()
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.09, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as TabContainer
	bg.add_child(menu)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.current_tab = menu.get_tab_count() - 1
	await get_tree().process_frame
	var panel := menu.find_child("AccessibilityPanel", true, false) as AccessibilityPanel
	panel.vision_opt.select(1)
	panel.vision_opt.item_selected.emit(1)
	await _grab("tab")
	bg.queue_free()
	await get_tree().process_frame
	# In play.
	var ph := Node.new()
	ph.name = "Placeholder"
	get_tree().root.add_child(ph)
	get_tree().current_scene = ph
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	for i in 2400:
		if get_tree().current_scene and get_tree().current_scene.name == "TaipeiRegion":
			break
		await get_tree().process_frame
	for i in 60:
		await get_tree().process_frame
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	acc.set_option("subtitle_size", 2)
	var sub := Subtitles.get_or_make(get_tree())
	await get_tree().process_frame
	for v in ["normal", "deuteranopia", "tritanopia"]:
		acc.set_option("vision", v)
		sub.show_line("Zhen", "Large subtitles: the %s palette on the bars." % v)
		await _grab("hud_" + v)
	acc.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(acc.path))
	acc.path = acc.PATH
	acc.load_file()
	get_tree().quit()
