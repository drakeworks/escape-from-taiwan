extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 400
## WP-207: the menus and the settings, used the way a player does. Found by reading the code against the scenes:
## - every control on the options page does what it says at once, is written without an "Apply", and is there after a restart
##   (the sound, music, scale, v-sync and smoothing controls were not connected to anything);
## - one writer does not undo another's choice (the page wrote back an old graphics quality);
## - the window is set once, not at every step of a volume slider; the interface cannot be made too small to read;
## - a save cut off in the middle leaves the one before it; a damaged slot says so;
## - a used slot can be started over; "Continue" goes on with the newest save, the autosave included, and saves go to its slot;
## - leaving with unsaved progress asks; Load and Save are off where they would do nothing.
const S := OptionsConstants.section_name
const PAGE := "res://framework/ui/menus/Scenes/OptionsTabMenu.tscn"

var cfg_path := OptionsConstants.config_file_name


func _cfg(k: String, d = null):
	var c := ConfigFile.new()
	c.load(cfg_path)
	return c.get_value(S, k, d)


func _bus(n: String) -> float:
	return db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(n)))


func _open() -> OptionsTabMenu:
	var o := (load(PAGE) as PackedScene).instantiate() as OptionsTabMenu
	add_child(o)
	return o


func run() -> void:
	var backup := FileAccess.get_file_as_string(cfg_path) if FileAccess.file_exists(cfg_path) else ""
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))
	await _options()
	await _files()
	await _menu()
	if backup != "":
		FileAccess.open(cfg_path, FileAccess.WRITE).store_string(backup)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))


func _options() -> void:
	var gq := get_node("/root/GraphicsQuality")
	var was : StringName = gq.level
	var page := _open()
	await frames(3)
	var root := get_tree().root
	var quiet := []
	page.sfx_volume_slider.hslider.value = 0.4
	if absf(_bus("SFX") - 0.4) > 0.01: quiet.append("SFX")
	page.music_volume_slider.hslider.value = 0.3
	if absf(_bus("Music") - 0.3) > 0.01: quiet.append("Music")
	for b in page.extra_volume_sliders:
		page.extra_volume_sliders[b].hslider.value = 0.6
		if absf(_bus(b) - 0.6) > 0.01: quiet.append(b)
	page.render_scale_slider.value = 0.75
	if absf(root.scaling_3d_scale - 0.75) > 0.01: quiet.append("render scale")
	page.gui_scale_slider.value = 1.2
	if absf(root.content_scale_factor - 1.2) > 0.01: quiet.append("UI scale")
	page.anti_aliasing_3d_option_button.selected = 2
	page.anti_aliasing_3d_option_button.item_selected.emit(2)
	if root.msaa_3d != Viewport.MSAA_4X: quiet.append("3D smoothing")
	page.anti_aliasing_2d_option_button.selected = 1
	page.anti_aliasing_2d_option_button.item_selected.emit(1)
	if root.msaa_2d != Viewport.MSAA_2X: quiet.append("2D smoothing")
	check(quiet.is_empty() and page.vsync_check_button.toggled.get_connections().size() > 0, "every control acts at once (silent: %s)" % [quiet])
	page.vsync_check_button.button_pressed = false
	page.invert_y_check_button.button_pressed = true
	page.mouse_sensitivity_slider.hslider.value = 0.55
	gq.set_level(&"high")   # another writer, while the page is open
	page.window_mode_option_button.selected = 2
	page.window_mode_option_button.item_selected.emit(2)
	check(!page.resolution_option_button.disabled, "a window's size can be chosen")
	page.window_mode_option_button.selected = 1
	page.window_mode_option_button.item_selected.emit(1)
	check(page.resolution_option_button.disabled, "full screen has no size to choose")
	await seconds(0.8)
	var kept := {OptionsConstants.sfx_volume_key_name: 0.4, OptionsConstants.music_volume_key_name: 0.3, "voice_volume": 0.6, OptionsConstants.render_scale_key: 0.75,
		OptionsConstants.gui_scale_key: 1.2, OptionsConstants.msaa_3d_key: 2, OptionsConstants.msaa_2d_key: 1, OptionsConstants.vsync_key: false,
		OptionsConstants.invert_vertical_axis_key: true, OptionsConstants.mouse_sensitivity_key: 0.55, OptionsConstants.windowmode_key_name: 1}
	var lost := []
	for k in kept:
		var v = _cfg(k)
		if v == null or absf(float(v) - float(kept[k])) > 0.001:
			lost.append("%s %s" % [k, v])
	check(lost.is_empty(), "all of it is written by itself (lost: %s)" % [lost])
	check(_cfg("graphics_quality") == "high", "the graphics quality chosen meanwhile stays (%s)" % _cfg("graphics_quality"))
	# Leaving the page right after a change loses nothing.
	page.sfx_volume_slider.hslider.value = 0.8
	page.free()
	check(absf(float(_cfg(OptionsConstants.sfx_volume_key_name, 0.0)) - 0.8) < 0.001, "a change just before the page closes is kept")
	# A restart: the loader and a new page show and apply what was kept.
	for b in ["SFX", "Music", "Voice"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), 0.0)
	root.scaling_3d_scale = 1.0
	root.content_scale_factor = 1.0
	get_node("/root/StartupLoader").load_settings() if has_node("/root/StartupLoader") else _loader()
	check(absf(_bus("SFX") - 0.8) < 0.01 and absf(_bus("Music") - 0.3) < 0.01 and absf(root.scaling_3d_scale - 0.75) < 0.01 and absf(root.content_scale_factor - 1.2) < 0.01,
		"the next start applies it (SFX %.2f, music %.2f, 3D %.2f, UI %.2f)" % [_bus("SFX"), _bus("Music"), root.scaling_3d_scale, root.content_scale_factor])
	page = _open()
	await frames(3)
	check(absf(page.gui_scale_slider.value - 1.2) < 0.001 and page.invert_y_check_button.button_pressed and page.render_scale_slider.value == 0.75, "the page shows it")
	check(page.gui_scale_slider.min_value >= 0.75, "the interface cannot be made too small to read")
	page.reset_page("Graphics")
	page.reset_page("Gameplay")
	await seconds(0.8)
	check(absf(root.content_scale_factor - 1.0) < 0.001 and int(_cfg(OptionsConstants.msaa_3d_key)) == OptionsConstants.DEFAULT_AA_3D and _cfg("graphics_quality") == "medium" and _cfg(OptionsConstants.invert_vertical_axis_key) == false
		and absf(float(_cfg(OptionsConstants.sfx_volume_key_name)) - 0.8) < 0.001, "a page's reset puts back that page only")
	page.free()
	gq.set_level(was, false)
	OptionsConstants.apply_aa_3d(root, OptionsConstants.DEFAULT_AA_3D)
	root.msaa_2d = Viewport.MSAA_DISABLED
	root.scaling_3d_scale = 1.0
	for b in ["SFX", "Music", "Voice", "Ambience"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), 0.0)
	# The window sizes offered.
	check(OptionsConstants.default_size_index(Vector2i(1440, 875)) == 0 and OptionsConstants.default_size_index(Vector2i(1920, 1040)) == 4 and OptionsConstants.default_size_index(Vector2i(2560, 1400)) == 5
		and !OptionsConstants.size_fits(7, Vector2i(2560, 1400)) and OptionsConstants.size_fits(5, Vector2i(2560, 1400)), "a window size that fits the screen comes first; one that does not fit is not offered")


func _loader() -> void:
	var l : Node = (load("res://framework/ui/menus/Scripts/startup_loader.gd") as GDScript).new()
	add_child(l)
	l.free()


func _files() -> void:
	var a := CogitoPlayerState.new()
	a.player_state_slot_name = "qa_cut"
	a.player_state_savetime = 111
	var path := CogitoPlayerState.get_file_path("qa_cut")
	check(a.write_state("qa_cut") == OK and CogitoPlayerState.load_from_slot("qa_cut").player_state_savetime == 111, "a save is written and read")
	a.player_state_savetime = 222
	a.write_state("qa_cut")
	check(CogitoPlayerState.load_from_slot("qa_cut").player_state_savetime == 222, "and written again")
	var whole := FileAccess.get_file_as_bytes(path)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(whole.slice(0, whole.size() / 2))
	f.close()
	var st := CogitoPlayerState.load_from_slot("qa_cut")
	check(st != null and st.player_state_savetime == 111, "a file cut off in the middle: the save before it is used")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".old"))
	check(CogitoPlayerState.load_from_slot("qa_cut") == null and CogitoSceneManager.slot_exists("qa_cut"), "with nothing before it the slot counts as damaged, not as empty")
	check(!FileAccess.file_exists(SaveFiles.WRITING), "no half-written file is left lying")
	CogitoSceneManager.delete_save_slot("qa_cut")
	check(!CogitoSceneManager.slot_exists("qa_cut"), "deleting a slot takes all its files")


func _menu() -> void:
	var mine := {}
	for s : String in ["A", "B", "C", "autosave"]:   # the developer's own saves step aside
		for e : String in ["", ".old"]:
			var p := CogitoPlayerState.get_file_path(s) + e
			if FileAccess.file_exists(p):
				mine[p] = FileAccess.get_file_as_bytes(p)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	var auto_was := EFTSave.autosave_slot
	EFTSave.autosave_slot = "autosave"
	var menu := await _main_menu()
	check(menu.find_child("ContinueButton", true, false) == null, "no saves: nothing to continue")
	var slot_a := menu.find_child("SaveSlot_A", true, false) as CogitoSaveSlotButton
	check(slot_a.holds == "" and slot_a.get_node_or_null(^"StartOver") == null, "an empty slot offers a new game only")
	_save("A", 1000, "A")
	_save("B", 2000, "B")
	_save("autosave", 3000, "B")
	menu = await _main_menu()
	var go := EFTSave.newest()
	var cont := menu.find_child("ContinueButton", true, false) as Button
	check(cont != null and go.slot == "autosave" and go.active == "B", "Continue goes on with the newest save, the autosave, and saves to the slot it came from (%s)" % [[go.get("slot"), go.get("active")]])
	check(cont != null and cont.text.contains("Day 3"), "it says where that is: %s" % (cont.text if cont else ""))
	slot_a = menu.find_child("SaveSlot_A", true, false) as CogitoSaveSlotButton
	var again := slot_a.get_node_or_null(^"StartOver") as Button
	check(slot_a.holds == "save" and again != null, "a used slot can be started over")
	var vis := again.get_viewport().get_visible_rect() if again else Rect2()
	check(again != null and vis.encloses(again.get_global_rect()), "its button is on the screen")
	again.pressed.emit()
	await frames(2)
	var ask := AskPanel.current(get_tree())
	check(ask != null, "it asks first")
	press("ui_cancel")
	await frames(2)
	release("ui_cancel")
	await frames(2)
	check(AskPanel.current(get_tree()) == null and CogitoSceneManager.slot_exists("A"), "Escape keeps the save")
	again.pressed.emit()
	await frames(2)
	ask = AskPanel.current(get_tree())
	(ask.find_child("Answer1", true, false) as Button).pressed.emit()
	await frames(3)
	check(!CogitoSceneManager.slot_exists("A") and slot_a.holds == "" and CogitoSceneManager.slot_exists("B"), "'Delete it' empties that slot and no other")
	# A damaged slot.
	var f := FileAccess.open(CogitoPlayerState.get_file_path("C"), FileAccess.WRITE)
	f.store_string("not a save")
	f.close()
	menu = await _main_menu()
	var slot_c := menu.find_child("SaveSlot_C", true, false) as CogitoSaveSlotButton
	check(slot_c.holds == "damaged", "a damaged save is shown as one, not as a new game")
	for s in ["A", "B", "C", "autosave"]:
		CogitoSceneManager.delete_save_slot(s)
	for p in mine:
		FileAccess.open(p, FileAccess.WRITE).store_buffer(mine[p])
	EFTSave.autosave_slot = auto_was
	# The pause menu.
	await _pause()


func _main_menu() -> Node:
	get_tree().change_scene_to_file("res://game/menus/eft_main_menu.tscn")
	await frames(8)
	return get_tree().current_scene


func _save(slot: String, at: int, active: String) -> void:
	var s := CogitoPlayerState.new()
	s.player_state_slot_name = slot
	s.player_state_savetime = at
	s.extension_data["eft_save"] = {"version": EFTSave.VERSION, "slot": active, "line": "Day 3, Taipei"}
	s.write_state(slot)


func _pause() -> void:
	CogitoSceneManager.switch_active_slot_to("qa_pause")
	CogitoSceneManager.delete_save_slot("qa_pause")
	var world := await open_scene("res://demo/demo_world.tscn")
	await frames(5)
	var pm := world.get_node("PauseMenu")
	tap("menu")
	await frames(3)
	check(pm.load_button.disabled and !pm.save_button.disabled, "no save yet: Load is off, Save is on")
	CogitoSceneManager._safe_at = Time.get_ticks_msec() - 5 * 60000
	var gone := [0]
	pm._ask_then("Quit", func(): gone[0] += 1)
	await frames(2)
	var ask := AskPanel.current(get_tree())
	check(ask != null and gone[0] == 0, "five minutes since the last save: quitting asks")
	(ask.find_child("Answer2", true, false) as Button).pressed.emit()
	await frames(2)
	check(gone[0] == 0 and pm.visible, "'Keep playing' stays")
	pm._ask_then("Quit", func(): gone[0] += 1)
	await frames(2)
	(AskPanel.current(get_tree()).find_child("Answer0", true, false) as Button).pressed.emit()
	await frames(3)
	check(gone[0] == 1 and CogitoSceneManager.slot_exists("qa_pause"), "'Save, then quit' saves and goes")
	pm._ask_then("Quit", func(): gone[0] += 1)
	await frames(2)
	check(gone[0] == 2 and AskPanel.current(get_tree()) == null, "just saved: it goes without asking")
	pm.close_pause_menu()
	CogitoSceneManager.delete_save_slot("qa_pause")
	CogitoSceneManager.switch_active_slot_to("A")
