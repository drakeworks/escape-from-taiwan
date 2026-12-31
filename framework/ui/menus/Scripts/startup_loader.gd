extends Node
#Loads options like volume and graphic options on game startup

var config = ConfigFile.new()

# Loads settings from config file. Loads with standard values if settings not 
# existing
func load_settings():
	var err = config.load(OptionsConstants.config_file_name)
	
	if err != OK:
		OptionsConstants.apply_aa_3d(get_viewport(), OptionsConstants.DEFAULT_AA_3D)
		get_viewport().scaling_3d_scale = OptionsConstants.default_render_scale()
		OptionsConstants.apply_window(OptionsConstants.DEFAULT_WINDOW_MODE, OptionsConstants.default_size_index())
		return
	OptionsConstants.repair(config)   # (the options page saves it)
	
	var sfx_bus_index = AudioServer.get_bus_index(OptionsConstants.sfx_bus_name)
	var music_bus_index = AudioServer.get_bus_index(OptionsConstants.music_bus_name)
	var sfx_volume = linear_to_db(config.get_value(OptionsConstants.section_name, OptionsConstants.sfx_volume_key_name, 1))
	var music_volume = linear_to_db(config.get_value(OptionsConstants.section_name, OptionsConstants.music_volume_key_name, 1))
	var window_mode = config.get_value(OptionsConstants.section_name, OptionsConstants.windowmode_key_name, OptionsConstants.DEFAULT_WINDOW_MODE)
	var render_scale = config.get_value(OptionsConstants.section_name, OptionsConstants.render_scale_key, OptionsConstants.default_render_scale())
	var vsync = config.get_value(OptionsConstants.section_name, OptionsConstants.vsync_key, true)
	var msaa_2d = config.get_value(OptionsConstants.section_name, OptionsConstants.msaa_2d_key, 0)
	var msaa_3d = config.get_value(OptionsConstants.section_name, OptionsConstants.msaa_3d_key, OptionsConstants.DEFAULT_AA_3D)
	
	AudioServer.set_bus_volume_db(sfx_bus_index, sfx_volume)
	AudioServer.set_bus_volume_db(music_bus_index, music_volume)
	for bus in OptionsConstants.EXTRA_VOLUMES:   # WP-092: Voice, Ambience
		var i := AudioServer.get_bus_index(bus)
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(config.get_value(OptionsConstants.section_name, OptionsConstants.EXTRA_VOLUMES[bus], 1)))
	
	OptionsConstants.apply_window(window_mode, config.get_value(OptionsConstants.section_name, OptionsConstants.resolution_index_key_name, OptionsConstants.default_size_index()))
	get_tree().root.content_scale_factor = clampf(config.get_value(OptionsConstants.section_name, OptionsConstants.gui_scale_key, 1.0), OptionsConstants.GUI_SCALE_MIN, 1.5)
	get_viewport().scaling_3d_scale = render_scale
	
	if vsync:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		
	set_msaa("msaa_2d", msaa_2d)
	set_msaa("msaa_3d", msaa_3d)
	
func _ready():
	load_settings()

func set_msaa(mode, index):
	if mode == "msaa_3d":
		OptionsConstants.apply_aa_3d(get_viewport(), index)
		return
	match index:
		0:
			get_viewport().set(mode, Viewport.MSAA_DISABLED)
		1:
			get_viewport().set(mode, Viewport.MSAA_2X)
		2:
			get_viewport().set(mode, Viewport.MSAA_4X)
		3:
			get_viewport().set(mode, Viewport.MSAA_8X)
