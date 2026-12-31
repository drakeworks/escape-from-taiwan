extends Node
## Pictures of the test menu (WP-233): on the title, and every page inside a region, with the pause menu's entry.
##   godot --path . --resolution 1920x1080 res://tools/qa/shots/test_menu_shots.tscn -- <out dir> [region scene]

func _snap(to: String) -> void:
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(to, 0.9)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	var out := a[0] if a.size() > 0 else "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(out)
	var title := (load("res://game/menus/eft_main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(title)
	for i in 30:
		await get_tree().process_frame
	await _snap(out.path_join("title.jpg"))
	var m := TestMenu.open(get_tree(), "story")
	for pg in ["story", "zhen", "report"]:
		m.show_page(pg)
		await _snap(out.path_join("title_%s.jpg" % pg))
	m.close()
	title.queue_free()
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	var path := a[1] if a.size() > 1 else "res://game/world/regions/tamsui/tamsui_region.tscn"
	RenderingServer.render_loop_enabled = false
	var region := (load(path) as PackedScene).instantiate()
	get_tree().root.add_child(region)
	get_tree().current_scene = region
	RegionManager._set_current(RegionManager.region_for_scene(path))
	for i in 60:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 12:
		await get_tree().process_frame
	m = TestMenu.open(get_tree(), "story")
	await _snap(out.path_join("in_first.jpg"))
	get_viewport().disable_3d = true          # (only the menu matters from here: much quicker without a graphics card)
	for pg : Array in TestMenu.PAGES:
		m.show_page(pg[0])
		await _snap(out.path_join("in_%s.jpg" % pg[0]))
		if m._scroll.get_v_scroll_bar().max_value > m._scroll.size.y + 4:
			m._scroll.scroll_vertical = 100000
			await _snap(out.path_join("in_%s_end.jpg" % pg[0]))
	m.close()
	var p := get_tree().get_first_node_in_group(&"Player")
	p.open_pause_menu()
	await _snap(out.path_join("pause.jpg"))
	print("test menu shots done")
	get_tree().quit()
