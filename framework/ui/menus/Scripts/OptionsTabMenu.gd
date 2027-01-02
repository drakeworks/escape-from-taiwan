extends TabContainer
class_name OptionsTabMenu
signal options_updated
## "Back" under the page (WP-254): the menu it belongs to closes it, as Escape does.
signal back

const HSliderWLabel = preload("res://framework/ui/menus/Scripts/slider_w_labels.gd")

@export var nodes_to_focus: Array[Control]

@onready var sfx_volume_slider : HSliderWLabel = $%SFXVolumeSlider
@onready var music_volume_slider: HSliderWLabel = $%MusicVolumeSlider
@onready var render_scale_current_value_label: Label = %RenderScaleCurrentValueLabel
@onready var render_scale_slider: HSlider = %RenderScaleSlider
@onready var gui_scale_current_value_label: Label = %GUIScaleCurrentValueLabel
@onready var gui_scale_slider: HSlider = %GUIScaleSlider
@onready var vsync_check_button: CheckButton = %VSyncCheckButton
@onready var invert_y_check_button: CheckButton = %InvertYAxisCheckButton
@onready var mouse_sensitivity_slider: HSliderWLabel = get_node_or_null("%MouseSensitivitySlider")
@onready var anti_aliasing_2d_option_button: OptionButton = $%AntiAliasing2DOptionButton
@onready var anti_aliasing_3d_option_button: OptionButton = $%AntiAliasing3DOptionButton
@onready var window_mode_option_button: OptionButton = %WindowModeOptionButton
@onready var resolution_option_button: OptionButton = %ResolutionOptionButton
@onready var graphics_quality_option_button: OptionButton = %GraphicsQualityOptionButton   # EFT, WP-130

var sfx_bus_index
var music_bus_index
## WP-092 (D-178): sliders for buses beyond SFX and Music, bus name -> slider (built in code after Music).
var extra_volume_sliders := {}
## WP-254 (D-321): the field of view, built in code after the mouse's sensitivity; what the chosen setting does, at the right; the line under the page.
var fov_slider : HSliderWLabel
var help : OptionHelp
var foot : HBoxContainer
var config = ConfigFile.new()
var render_scale_val : float
## The game keeps every change as it is made (WP-207): there is no "Apply" to forget. A page's button puts back what a new
## player has.
func _ready() -> void:
	_add_bindings()   # WP-121
	_add_accessibility()   # WP-098
	_add_volume_sliders()   # WP-092: Voice and Ambience
	_add_fov()   # WP-254
	add_window_mode_items()
	add_resolution_items()
	window_mode_option_button.item_selected.connect(func(_i: int): _on_window_changed())
	resolution_option_button.item_selected.connect(func(_i: int): _on_window_changed())
	# The scene came without these connections (WP-207): the sound, music, scale, v-sync and smoothing controls did nothing.
	sfx_volume_slider.value_changed.connect(_on_sfx_volume_slider_value_changed)
	music_volume_slider.value_changed.connect(_on_music_volume_slider_value_changed)
	render_scale_slider.value_changed.connect(_on_render_scale_slider_value_changed)
	gui_scale_slider.value_changed.connect(_on_gui_scale_slider_value_changed)
	gui_scale_slider.drag_ended.connect(_on_gui_scale_slider_drag_ended)
	vsync_check_button.toggled.connect(_on_v_sync_check_button_toggled)
	anti_aliasing_2d_option_button.item_selected.connect(_on_anti_aliasing_2d_option_button_item_selected)
	anti_aliasing_3d_option_button.item_selected.connect(_on_anti_aliasing_3d_option_button_item_selected)
	invert_y_check_button.toggled.connect(func(_v: bool): _changed())
	if mouse_sensitivity_slider:
		mouse_sensitivity_slider.value_changed.connect(func(_v: float): _changed())
	gui_scale_slider.min_value = OptionsConstants.GUI_SCALE_MIN
	gui_scale_slider.drag_started.connect(func(): _dragging_scale = true)
	for page in ["Gameplay", "Graphics"]:
		var b := get_node_or_null(NodePath(page + "/ScrollContainer/VBoxContainer/ApplyChanges")) as Button
		if b:
			b.text = "Reset this page"
			b.pressed.connect(reset_page.bind(page))
	for named : Array in [[resolution_option_button, "Window size"], [window_mode_option_button, "Window mode"], [anti_aliasing_2d_option_button, "Edge smoothing, interface"], [anti_aliasing_3d_option_button, "Edge smoothing, world"],
			[graphics_quality_option_button, "Graphics quality"], [render_scale_slider, "Render scale"], [gui_scale_slider, "Interface size"]]:
		((named[0] as Control).get_parent().get_child(0) as Label).text = named[1]
	vsync_check_button.text = "V-sync"
	invert_y_check_button.text = "Invert up and down when looking"
	if mouse_sensitivity_slider:
		mouse_sensitivity_slider.title = "Mouse sensitivity"
	sfx_volume_slider.title = "Effects"
	music_volume_slider.title = "Music"
	var gq := get_node_or_null(^"/root/GraphicsQuality")
	if gq:   # EFT graphics quality (WP-130): applies and saves at once, like the audio sliders
		graphics_quality_option_button.selected = gq.index()
		graphics_quality_option_button.item_selected.connect(func(i: int): gq.set_level(gq.LEVELS[i]))
	
	sfx_bus_index = AudioServer.get_bus_index(OptionsConstants.sfx_bus_name)
	music_bus_index = AudioServer.get_bus_index(OptionsConstants.music_bus_name)
	
	load_options()
	_even_pages()
	_add_help()
	_add_foot.call_deferred()
	var keys := get_node_or_null(^"Bindings")
	if keys:
		set_tab_title(get_tab_idx_from_control(keys), "Controls")
	get_viewport().size_changed.connect(_fit)
	visibility_changed.connect(_fit)
	_fit()


## The page takes the whole window (WP-254; it was 720 wide, the left half): as far from its edges as the menus stand, under their heading, the settings at the left
## and what the one he is on does at the right. With a large interface there is room for the settings alone.
const ASIDE := 76.0
const ABOVE_AND_BELOW := 186.0
const WIDEST := 1500.0
const LIST := 0.60
const BOTH_FROM := 900.0

## Every page the same width, its rows across all of it (KI-071: the panel changed its place and size from tab to tab).
func _even_pages() -> void:
	for page in get_children():
		if !(page is MarginContainer):
			continue
		for side in ["left", "right"]:
			(page as MarginContainer).add_theme_constant_override("margin_" + side, 18)
		for sc in page.get_children():
			if sc is ScrollContainer:
				(sc as ScrollContainer).custom_minimum_size.x = 0.0
				(sc as ScrollContainer).size_flags_horizontal = Control.SIZE_EXPAND_FILL
				(sc as ScrollContainer).horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				for v in sc.get_children():
					if v is Control:
						(v as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# WP-230: every setting is a row, its name at the left and its control at the right.
	for path : String in ["Gameplay/ScrollContainer/VBoxContainer", "Graphics/ScrollContainer/VBoxContainer", "Audio/ScrollContainer/VBoxContainer/MarginContainer/VBoxContainer"]:
		var box := get_node_or_null(path) as VBoxContainer
		if box:
			UILook.settings(box)
			var m := box.get_parent() as MarginContainer
			if m:
				for side in ["left", "right"]:
					m.add_theme_constant_override("margin_" + side, 0)


func _fit() -> void:
	if !is_inside_tree():
		return
	var vis := get_viewport().get_visible_rect().size
	var wide := clampf(vis.x - ASIDE * 2.0, 640.0, WIDEST)
	custom_minimum_size = Vector2(wide, clampf(vis.y - ABOVE_AND_BELOW, 280.0, 1000.0))
	var both := wide >= BOTH_FROM and help != null
	for page in get_children():
		var sc := page.get_node_or_null(^"ScrollContainer") as ScrollContainer
		if sc == null:
			for c in page.get_children():
				sc = c as ScrollContainer if c is ScrollContainer else sc
		if sc:
			sc.custom_minimum_size.x = (wide - 36.0) * LIST if both else 0.0
			sc.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if both else Control.SIZE_EXPAND_FILL
	if help:
		help.visible = both
		help.under_the_mouse(!both, get_children())
		help.custom_minimum_size.x = (wide - 36.0) * (1.0 - LIST) - 28.0


func _add_help() -> void:
	help = OptionHelp.new()
	help.size_flags_horizontal = Control.SIZE_SHRINK_END
	help.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var page := get_current_tab_control()
	if page == null:
		return
	page.add_child(help)
	tab_changed.connect(_on_page)
	visibility_changed.connect(func() -> void: if is_visible_in_tree(): _on_page(current_tab))
	for p in get_children():
		help.listen(p)
	help.set_fov(fov_slider.hslider.value if fov_slider else OptionsConstants.FOV_DEFAULT)
	_on_page(current_tab)


func _on_page(i: int) -> void:
	var page := get_tab_control(i)
	if page and help.get_parent() != page:
		help.reparent(page, false)
	if page:
		help.page_opened(page.name, get_tab_title(i))


## Under the page, where a menu's column holds it: the way back, for whoever has only the mouse.
func _add_foot() -> void:
	var column := get_parent() as VBoxContainer
	if column == null or foot:
		return
	foot = HBoxContainer.new()
	foot.name = "OptionsFoot"
	foot.add_theme_constant_override(&"separation", 18)
	var b := Button.new()
	b.name = "OptionsBack"
	b.text = "Back"
	b.custom_minimum_size = Vector2(170, 40)
	b.pressed.connect(func() -> void: back.emit())
	foot.add_child(b)
	var l := UILook.muted("Every change is kept at once.")
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_FILL
	foot.add_child(l)
	column.add_child(foot)
	column.move_child(foot, get_index() + 1)
	foot.visible = visible
	visibility_changed.connect(func() -> void: foot.visible = visible)

# Called from outside initializes the options menu
func on_open():
	pass

func _input(event):
	if !is_visible_in_tree():
		return
	
	#Tab navigation
	if (event.is_action_pressed("ui_next_tab")):
		if current_tab + 1 == get_tab_count():
			current_tab = 0
		else:
			current_tab += 1
			
		if nodes_to_focus[current_tab]:
			#print("Grabbing focus of : ", tab_container.current_tab, " - ", nodes_to_focus[tab_container.current_tab])
			nodes_to_focus[current_tab].grab_focus.call_deferred()
		
	if (event.is_action_pressed("ui_prev_tab")):
		if current_tab  == 0:
			current_tab = get_tab_count()-1
		else:
			current_tab -= 1
			
		if nodes_to_focus[current_tab]:
			#print("Grabbing focus of : ", tab_container.current_tab, " - ", nodes_to_focus[tab_container.current_tab])
			nodes_to_focus[current_tab].grab_focus.call_deferred()


# Adding window modes to the window mode button.
func add_window_mode_items() -> void:
	for mode in OptionsConstants.WINDOW_MODES:
		window_mode_option_button.add_item(mode)


# Adding window sizes; those larger than the screen cannot be chosen.
func add_resolution_items() -> void:
	for i in OptionsConstants.WINDOW_SIZES.size():
		var v := OptionsConstants.WINDOW_SIZES[i]
		resolution_option_button.add_item("%d x %d" % [v.x, v.y])
		resolution_option_button.set_item_disabled(i, !OptionsConstants.size_fits(i))


## The window's mode or size chosen: put in place, kept. Full screen has no size of its own to choose.
func _on_window_changed() -> void:
	resolution_option_button.disabled = window_mode_option_button.selected < 2
	resolution_option_button.tooltip_text = "Full screen uses the screen's own size. Render Scale makes the 3D picture lighter or sharper." if resolution_option_button.disabled else ""
	if _loading:
		return
	OptionsConstants.apply_window(window_mode_option_button.selected, resolution_option_button.selected)
	_changed()


func refresh_render():
	get_window().scaling_3d_scale = render_scale_val


func _on_sfx_volume_slider_value_changed(value):
	set_volume(sfx_bus_index, value)
	_changed()


func _on_music_volume_slider_value_changed(value):
	set_volume(music_bus_index, value)
	_changed()


# Sets the volume for the given audio bus
func set_volume(bus_index, value):
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))


## True while load_options() fills in the controls: they report every change, and saving from the first of them wrote the
## others' empty values (WP-198: a new player's Ambience volume was 0 for good).
var _loading := false


const SAVE_AFTER := 0.4   # s without a further change before the file is written (a slider is dragged through many values)
var _save_in := -1.0


## Something was changed by the player: written shortly, and at once when the page goes away.
func _changed() -> void:
	if _loading:
		return
	_save_in = SAVE_AFTER
	set_process(true)


func _process(_delta: float) -> void:
	if _save_in < 0.0:
		return
	_save_in = maxf(_save_in - get_process_delta_time(), 0.0)
	if _save_in == 0.0:
		_flush()


func _flush() -> void:
	if _save_in >= 0.0:
		_save_in = -1.0
		save_options()
		options_updated.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_WM_CLOSE_REQUEST or (what == NOTIFICATION_VISIBILITY_CHANGED and is_inside_tree() and !is_visible_in_tree()):
		if is_node_ready():
			_flush()


# Saves the options
func save_options():
	if _loading:
		return
	var v := {
		OptionsConstants.version_key: OptionsConstants.VERSION,
		OptionsConstants.sfx_volume_key_name: sfx_volume_slider.hslider.value,
		OptionsConstants.music_volume_key_name: music_volume_slider.hslider.value,
		OptionsConstants.windowmode_key_name: window_mode_option_button.selected,
		OptionsConstants.resolution_index_key_name: resolution_option_button.selected,
		OptionsConstants.render_scale_key: render_scale_slider.value,
		OptionsConstants.gui_scale_key: gui_scale_slider.value,
		OptionsConstants.vsync_key: vsync_check_button.button_pressed,
		OptionsConstants.invert_vertical_axis_key: invert_y_check_button.button_pressed,
		OptionsConstants.msaa_2d_key: anti_aliasing_2d_option_button.get_selected_id(),
		OptionsConstants.msaa_3d_key: anti_aliasing_3d_option_button.get_selected_id(),
	}
	for bus in extra_volume_sliders:
		v[OptionsConstants.EXTRA_VOLUMES[bus]] = extra_volume_sliders[bus].hslider.value
	if mouse_sensitivity_slider:
		v[OptionsConstants.mouse_sensitivity_key] = mouse_sensitivity_slider.hslider.value
	if fov_slider:
		v[OptionsConstants.fov_key] = fov_slider.hslider.value
	OptionsConstants.store(v)


## Puts a page's options back to what a new player has.
func reset_page(page: String) -> void:
	match page:
		"Gameplay":
			invert_y_check_button.button_pressed = false
			if mouse_sensitivity_slider:
				mouse_sensitivity_slider.hslider.value = 0.25
			if fov_slider:
				fov_slider.hslider.value = OptionsConstants.FOV_DEFAULT
		"Graphics":
			window_mode_option_button.selected = OptionsConstants.DEFAULT_WINDOW_MODE
			resolution_option_button.selected = OptionsConstants.default_size_index()
			_on_window_changed()
			for pair in [[anti_aliasing_2d_option_button, 0], [anti_aliasing_3d_option_button, OptionsConstants.DEFAULT_AA_3D], [graphics_quality_option_button, 1]]:
				(pair[0] as OptionButton).selected = pair[1]
				(pair[0] as OptionButton).item_selected.emit(pair[1])
			render_scale_slider.value = OptionsConstants.default_render_scale()
			gui_scale_slider.value = 1.0
			vsync_check_button.button_pressed = true
	_changed()


# Loads options and sets the controls values to loaded values. Uses default values if config file does not exist
func load_options():
	_loading = true
	var err = config.load(OptionsConstants.config_file_name)
	var repaired : bool = err == OK and OptionsConstants.repair(config)
	if err != 0:
		print("Loading options config failed. Assuming and saving defaults.")
	
	var sfx_volume = config.get_value(OptionsConstants.section_name, OptionsConstants.sfx_volume_key_name, 1)
	var music_volume = config.get_value(OptionsConstants.section_name, OptionsConstants.music_volume_key_name, 1)
	var window_mode = config.get_value(OptionsConstants.section_name, OptionsConstants.windowmode_key_name, OptionsConstants.DEFAULT_WINDOW_MODE)
	var resolution_index = config.get_value(OptionsConstants.section_name, OptionsConstants.resolution_index_key_name, OptionsConstants.default_size_index())
	var render_scale = config.get_value(OptionsConstants.section_name, OptionsConstants.render_scale_key, OptionsConstants.default_render_scale())
	var gui_scale = config.get_value(OptionsConstants.section_name, OptionsConstants.gui_scale_key, 1)
	var vsync = config.get_value(OptionsConstants.section_name, OptionsConstants.vsync_key, true)
	var invert_y = config.get_value(OptionsConstants.section_name, OptionsConstants.invert_vertical_axis_key, false)
	if mouse_sensitivity_slider:
		mouse_sensitivity_slider.hslider.value = config.get_value(OptionsConstants.section_name, OptionsConstants.mouse_sensitivity_key, 0.25)
	if fov_slider:
		fov_slider.hslider.value = config.get_value(OptionsConstants.section_name, OptionsConstants.fov_key, OptionsConstants.FOV_DEFAULT)
	var msaa_2d = config.get_value(OptionsConstants.section_name, OptionsConstants.msaa_2d_key, 0)
	var msaa_3d = config.get_value(OptionsConstants.section_name, OptionsConstants.msaa_3d_key, OptionsConstants.DEFAULT_AA_3D)

	sfx_volume_slider.hslider.value = sfx_volume
	music_volume_slider.hslider.value = music_volume
	set_volume(sfx_bus_index, sfx_volume_slider.hslider.value)
	set_volume(music_bus_index, music_volume_slider.hslider.value)
	for bus in extra_volume_sliders:
		extra_volume_sliders[bus].hslider.value = config.get_value(OptionsConstants.section_name, OptionsConstants.EXTRA_VOLUMES[bus], 1)
	render_scale_slider.value = render_scale
	_on_render_scale_slider_value_changed(render_scale_slider.value)
	
	gui_scale_slider.value = maxf(gui_scale, OptionsConstants.GUI_SCALE_MIN)
	apply_gui_scale_value()
	
	# Need to set it like that to guarantee signal to be triggered
	vsync_check_button.set_pressed_no_signal(vsync)
	vsync_check_button.emit_signal("toggled", vsync)
	
	invert_y_check_button.set_pressed_no_signal(invert_y)
	invert_y_check_button.emit_signal("toggled", invert_y)
	
	anti_aliasing_2d_option_button.selected = msaa_2d
	anti_aliasing_2d_option_button.emit_signal("item_selected", msaa_2d)
	anti_aliasing_3d_option_button.selected = msaa_3d
	anti_aliasing_3d_option_button.emit_signal("item_selected", msaa_3d)
	
	window_mode_option_button.selected = clampi(window_mode, 0, OptionsConstants.WINDOW_MODES.size() - 1)
	resolution_option_button.selected = clampi(resolution_index, 0, OptionsConstants.WINDOW_SIZES.size() - 1)
	_on_window_changed()
	OptionsConstants.apply_window(window_mode_option_button.selected, resolution_option_button.selected)
	
	refresh_render()
	_loading = false
	if err != 0 or repaired:
		save_options()


func _on_render_scale_slider_value_changed(value):
	render_scale_val = value
	render_scale_current_value_label.text = "%d %%" % roundi(value * 100.0)
	refresh_render()
	_changed()


var _dragging_scale := false   # the interface keeps its size under the mouse until the slider is let go


func _on_gui_scale_slider_value_changed(value):
	gui_scale_current_value_label.text = "%d %%" % roundi(value * 100.0)
	if !_dragging_scale and !_loading:   # a key, a pad or a click on the bar: at once
		apply_gui_scale_value()
	_changed()


func _on_gui_scale_slider_drag_ended(_value_changed):
	_dragging_scale = false
	apply_gui_scale_value()


func apply_gui_scale_value():
	get_tree().root.content_scale_factor = gui_scale_slider.value
	gui_scale_current_value_label.text = "%d %%" % roundi(gui_scale_slider.value * 100.0)


func _on_v_sync_check_button_toggled(button_pressed):
	# There are multiple V-Sync Methods supported by Godot 
	# For now we just use the simple ones could be worth a consideration to add the others
	# Just sets V-Sync for the first window. So no support for multi window games
	if button_pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_changed()


func _on_anti_aliasing_2d_option_button_item_selected(index):
	set_msaa("msaa_2d", index)
	_changed()


func _on_anti_aliasing_3d_option_button_item_selected(index):
	set_msaa("msaa_3d", index)
	_changed()


func set_msaa(mode, index):
	if mode == "msaa_3d":
		OptionsConstants.apply_aa_3d(get_viewport(), index)
		return
	match index:
		0:
			get_viewport().set(mode,Viewport.MSAA_DISABLED)
		1:
			get_viewport().set(mode,Viewport.MSAA_2X)
		2:
			get_viewport().set(mode,Viewport.MSAA_4X)
		3:
			get_viewport().set(mode,Viewport.MSAA_8X)


## Writes the options now (the scene's old "Apply" name; tests use it).
func _on_apply_changes_pressed() -> void:
	if _loading:
		return
	_save_in = -1.0
	save_options()
	options_updated.emit()

func _on_tab_menu_resume():
	# reload options
	load_options.call_deferred()


## WP-121 (D-157): the Bindings tab, which said "Coming soon": the control options and every rebindable action.
func _add_bindings() -> void:
	var holder := get_node_or_null(^"Bindings/ScrollContainer/VBoxContainer/MarginContainer/VBoxContainer")
	var title := get_node_or_null(^"Bindings/ScrollContainer/VBoxContainer/BindingsTitle") as Label
	if holder == null or holder.get_node_or_null(^"BindingsPanel") != null:
		return
	if title:
		title.text = "Controls"
		title.hide()   # the tab says it
	var margin := get_node_or_null(^"Bindings/ScrollContainer/VBoxContainer/MarginContainer") as MarginContainer
	if margin:
		margin.add_theme_constant_override("margin_left", 0)
		margin.add_theme_constant_override("margin_right", 0)
	var scroll := get_node_or_null(^"Bindings/ScrollContainer") as Control
	if scroll:
		scroll.custom_minimum_size = Vector2(620, 0)
	holder.add_child(BindingsPanel.new())


## WP-098 (D-166): an Accessibility tab after Bindings: subtitles, colour vision, effects (AccessibilityPanel).
## WP-092 (D-178): a slider per bus in OptionsConstants.EXTRA_VOLUMES (Voice, Ambience), after the Music slider,
## built like it; each applies and saves at once.
func _add_volume_sliders() -> void:
	if music_volume_slider == null:
		return
	var box := music_volume_slider.get_parent()
	var at := music_volume_slider.get_index()
	var scene := load(music_volume_slider.scene_file_path) as PackedScene
	for bus in OptionsConstants.EXTRA_VOLUMES:
		var idx := AudioServer.get_bus_index(bus)
		if idx < 0 or scene == null or box.has_node(NodePath(bus + "VolumeSlider")):
			continue
		var sl := scene.instantiate() as HSliderWLabel
		sl.name = bus + "VolumeSlider"
		sl.title = bus
		at += 1
		box.add_child(sl)
		box.move_child(sl, at)
		sl.hslider.max_value = music_volume_slider.hslider.max_value
		sl.hslider.step = music_volume_slider.hslider.step
		sl.show_percentage = music_volume_slider.show_percentage
		sl.value_changed.connect(func(v: float):
			set_volume(idx, v)
			_changed())
		extra_volume_sliders[bus] = sl


## WP-254 (D-321): the field of view, after the mouse's sensitivity and built like it. It acts at once: the picture at the right, and the world behind the page.
func _add_fov() -> void:
	if mouse_sensitivity_slider == null:
		return
	var box := mouse_sensitivity_slider.get_parent()
	fov_slider = (load(mouse_sensitivity_slider.scene_file_path) as PackedScene).instantiate() as HSliderWLabel
	fov_slider.name = "FieldOfViewSlider"
	fov_slider.title = "Field of view"
	box.add_child(fov_slider)
	box.move_child(fov_slider, mouse_sensitivity_slider.get_index() + 1)
	var s := fov_slider.hslider
	s.max_value = OptionsConstants.FOV_MAX      # the larger end first: a slider pushes its other end along
	s.min_value = OptionsConstants.FOV_MIN
	s.step = 1.0
	s.value = OptionsConstants.FOV_DEFAULT
	fov_slider.show_percentage = false
	fov_slider.value_changed.connect(func(fov: float) -> void:
		if help:
			help.set_fov(fov)
		if !_loading:
			get_tree().call_group(&"field_of_view", &"set_fov", fov)
		_changed())


func _add_accessibility() -> void:
	if get_node_or_null(^"Accessibility") != null:
		return
	var tab := MarginContainer.new()
	tab.name = "Accessibility"
	for side in ["left", "right", "top", "bottom"]:
		tab.add_theme_constant_override("margin_" + side, 12 if side in ["top", "bottom"] else 18)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(620, 0)
	tab.add_child(scroll)
	var panel := AccessibilityPanel.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(panel)
	add_child(tab)
	# Gamepad tab navigation focuses the tab's first control.
	while nodes_to_focus.size() < get_tab_count() - 1:
		nodes_to_focus.append(null)
	nodes_to_focus.append(panel.difficulty_opt)
