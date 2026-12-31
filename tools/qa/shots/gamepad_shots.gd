extends Node
## WP-098 stage 3 (D-168; KI-027): the four glyph sheets as the game draws them; the Controls tab with Button
## prompts on PlayStation (the gamepad column named Cross, R2...); in Taipei with a pad: the bed's prompts with
## PlayStation and Xbox glyphs, the inventory focused on its first slot with the pad's hints, the workbench and the
## sleep menu with a focused button.
## godot --path . --resolution 1280x720 res://tools/qa/shots/gamepad_shots.tscn -- <out_dir>

var out := "/tmp/shots"


func _grab(view: String) -> void:
	await get_tree().create_timer(0.6).timeout
	for i in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("gamepad_%s.png" % view))
	print("shot ", view)


func _ready() -> void:
	_run.call_deferred()


func _family(fam: String) -> void:
	var ib := get_node(^"/root/InputBindings")
	ib.button_prompts = fam
	ib.options_changed.emit()
	InputHelper.device = fam if fam != "generic" else "generic"
	InputHelper.device_index = 0
	InputHelper.device_changed.emit(InputHelper.device, 0)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var ib := get_node(^"/root/InputBindings")
	ib.path = "user://shot_gamepad.cfg"
	ib.reset_all()

	# The glyph sheets, drawn by the engine: one row per family.
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.17, 0.19)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var col := VBoxContainer.new()
	col.position = Vector2(20, 20)
	col.add_theme_constant_override("separation", 18)
	bg.add_child(col)
	for fam in ["xbox", "playstation", "nintendo", "generic"]:
		var name_l := Label.new()
		name_l.text = "%s  (jump: %s, interact: %s, fire: %s, pause: %s)" % [fam.capitalize(), InputLabels.pad(&"jump", fam), InputLabels.pad(&"interact", fam), InputLabels.pad(&"action_primary", fam), InputLabels.pad(&"menu", fam)]
		col.add_child(name_l)
		var row := HBoxContainer.new()
		col.add_child(row)
		var sheet := load(InputLabels.GLYPH_SHEETS[fam]) as Texture2D
		for f in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 17, 18]:
			var at := AtlasTexture.new()
			at.atlas = sheet
			at.region = Rect2((f % 10) * 100, (f / 10) * 100, 100, 100)
			var tr := TextureRect.new()
			tr.texture = at
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.custom_minimum_size = Vector2(64, 64)
			row.add_child(tr)
	await _grab("glyphs")
	bg.queue_free()

	# The Controls tab with PlayStation prompts.
	_family("playstation")
	var bg2 := ColorRect.new()
	bg2.color = Color(0.08, 0.09, 0.1)
	bg2.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg2)
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as TabContainer
	bg2.add_child(menu)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	for i in menu.get_tab_count():
		if menu.get_tab_title(i) == "Bindings":
			menu.current_tab = i
	await get_tree().process_frame
	var opt := menu.find_child("ButtonPrompts", true, false) as OptionButton
	opt.select(2)
	opt.item_selected.emit(2)
	opt.grab_focus()
	var scroll := menu.get_node(^"Bindings/ScrollContainer") as ScrollContainer
	scroll.scroll_vertical = 120
	await _grab("controls_playstation")
	bg2.queue_free()
	await get_tree().process_frame

	# In Taipei with a pad.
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
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(14.0)
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var sh := xs.safehouse
	var p := get_tree().get_first_node_in_group("Player") as Node3D
	var pic = p.get("player_interaction_component")
	var bed := sh.bed as Node3D
	var room := sh.workbench as Node3D
	var away := (room.global_position - bed.global_position)
	away.y = 0
	away = away.normalized()
	p.set_physics_process(false)
	p.global_position = bed.global_position + away * 1.3 + Vector3(0, 0.95, 0)
	for i in 12:
		await get_tree().physics_frame
	for fam in ["playstation", "xbox"]:
		_family(fam)
		get_viewport().get_camera_3d().look_at(bed.global_position + Vector3(0, 0.3, 0), Vector3.UP)
		pic.interactive_object_exit()
		await _grab("prompt_" + fam)

	_family("playstation")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bandage", 3))
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 2))
	var hud = p.get_node(p.player_hud)
	hud.toggle_inventory_interface()
	for i in 4:
		await get_tree().process_frame
	await _grab("inventory_playstation")
	hud.toggle_inventory_interface()
	await get_tree().process_frame

	_family("nintendo")
	sh.workbench.interact(pic)
	await _grab("workbench_focus")
	sh.workbench.menu.close()
	bed.interact_alt(pic)
	await _grab("sleep_focus")
	ib.reset_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ib.path))
	ib.path = ib.PATH
	get_tree().quit()
