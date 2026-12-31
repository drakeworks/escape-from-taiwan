extends "res://tools/qa/test_case.gd"
## WP-198: what a new player gets on the very first launch, before any options file exists: every volume up, the look
## the right way up, edge smoothing that leaves the soft light in the picture; and the same after a restart. Files
## written half filled in by earlier versions are put right once.
const S := OptionsConstants.section_name

func _page() -> OptionsTabMenu:
	var o := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as OptionsTabMenu
	add_child(o)
	return o

func _bus(n: String) -> float:
	return db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(n)))

func run() -> void:
	var path := OptionsConstants.config_file_name
	var backup := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for b in ["SFX", "Music", "Voice", "Ambience"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), 0.0)
	var page := _page()
	await frames(3)
	var cfg := ConfigFile.new()
	check(cfg.load(path) == OK, "the first launch writes the options file")
	for k in [OptionsConstants.sfx_volume_key_name, OptionsConstants.music_volume_key_name, "voice_volume", "ambience_volume"]:
		check(is_equal_approx(float(cfg.get_value(S, k, -1.0)), 1.0), "%s is full (%s)" % [k, cfg.get_value(S, k, -1.0)])
	for b in ["SFX", "Music", "Voice", "Ambience"]:
		check(_bus(b) > 0.99, "the %s bus is heard" % b)
	check(cfg.get_value(S, OptionsConstants.invert_vertical_axis_key, true) == false, "the look is not saved upside down")
	check(cfg.get_value(S, OptionsConstants.vsync_key, false) == true, "v-sync is on")
	check(int(cfg.get_value(S, OptionsConstants.msaa_3d_key, -1)) == OptionsConstants.DEFAULT_AA_3D, "edge smoothing is on")
	page.queue_free()

	# The look: before any file is read, and in the game's own settings.
	var p := (load("res://game/player/eft_movement_settings.tres") as Resource)
	check(p.get("invert_y_axis") == false, "the player's settings: mouse down looks down")
	check(int(ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d")) != Viewport.MSAA_2X, "the project does not start with 2x MSAA (it takes the soft light away)")
	for i in 4:
		OptionsConstants.apply_aa_3d(get_viewport(), i)
		check(get_viewport().msaa_3d != Viewport.MSAA_2X, "smoothing choice %d is not 2x MSAA" % i)

	# A file from before, written half filled in.
	cfg = ConfigFile.new()
	for kv in [["sfx_volume", 0.7], ["music_volume", 1.0], ["voice_volume", 1.0], ["ambience_volume", 0.0], ["vsync", false], ["msaa_3d", 0], ["invert_vertical_axis", false], ["mouse_sensitivity", 0.4]]:
		cfg.set_value(S, kv[0], kv[1])
	cfg.save(path)
	page = _page()
	await frames(3)
	cfg = ConfigFile.new()
	cfg.load(path)
	check(is_equal_approx(float(cfg.get_value(S, "ambience_volume", 0.0)), 1.0) and _bus("Ambience") > 0.99, "an old file's silent ambience is put right")
	check(is_equal_approx(float(cfg.get_value(S, "sfx_volume", 0.0)), 0.7) and is_equal_approx(float(cfg.get_value(S, "mouse_sensitivity", 0.0)), 0.4), "what the player had set stays")
	# Once only: a player who then turns the ambience off keeps it off.
	page.extra_volume_sliders["Ambience"].hslider.value = 0.0
	await frames(2)
	page.queue_free()
	page = _page()
	await frames(3)
	cfg.load(path)
	check(float(cfg.get_value(S, "ambience_volume", 1.0)) == 0.0, "ambience turned off by the player stays off")
	page.queue_free()

	if backup != "":
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(backup)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for b in ["SFX", "Music", "Voice", "Ambience"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), 0.0)
	OptionsConstants.apply_aa_3d(get_viewport(), OptionsConstants.DEFAULT_AA_3D)
