extends Node
class_name OptionsConstants

const sfx_bus_name = "SFX"
const music_bus_name = "Music" 
const config_file_name = "user://options.cfg"

const section_name = "Options" 
# Auido options
const sfx_volume_key_name = "sfx_volume"
const music_volume_key_name = "music_volume"
## WP-092 (D-178): further volume sliders, bus name -> options key.
const EXTRA_VOLUMES := {"Voice": "voice_volume", "Ambience": "ambience_volume"} 
# Graphics options
const windowmode_key_name = "window_mode"
const resolution_index_key_name = "resolution_index"
const render_scale_key = "render_scale"


## WP-146 (D-212): the render scale before the player sets one. 1 on an ordinary screen; on a high-density one
## (a Mac's Retina, scale 2) the 3D draws at the screen's point size (1/scale, not below 0.5) while text stays
## sharp: full backing resolution is four times the pixels for little gain. Set in Options like before.
static func default_render_scale(screen_scale: float = -1.0) -> float:
	if screen_scale < 0.0:
		screen_scale = DisplayServer.screen_get_scale() if DisplayServer.get_name() != "headless" else 1.0
	return clampf(1.0 / maxf(screen_scale, 1.0), 0.5, 1.0)
const gui_scale_key = "gui_scale"
## The interface scale's range: smaller than 0.75 cannot be read, so it could not be put back either.
const GUI_SCALE_MIN := 0.75
## Window modes, as the options page lists them.
const WINDOW_MODES : Array[String] = ["Exclusive full screen", "Full screen", "Windowed", "Borderless windowed"]
const DEFAULT_WINDOW_MODE := 1
## Sizes of a window (windowed and borderless); full screen uses the screen's own.
const WINDOW_SIZES : Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1366, 768), Vector2i(1440, 900),
	Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]
static var _window_now := Vector2i(-1, -1)   # (mode, size) as set last


## Writes [param values] (key -> value) into the options file beside whatever else is in it now. Every writer of the file
## goes through here: the options page used to write back the copy it had read earlier, and undid a graphics quality chosen since.
static func store(values: Dictionary) -> void:
	var cfg := ConfigFile.new()
	cfg.load(config_file_name)
	for k in values:
		cfg.set_value(section_name, k, values[k])
	cfg.save(config_file_name)


## True when the window's size and mode were asked for on the command line (tests, captures): then they stay.
static func window_given() -> bool:
	for a in OS.get_cmdline_args():
		if a in ["--resolution", "--position", "--windowed", "-w", "--fullscreen", "-f", "--maximized", "-m", "--headless"]:
			return true
	return DisplayServer.get_name() == "headless"


## The window sizes that fit on [param screen] (with room for a title bar), by index.
static func size_fits(index: int, screen := Vector2i.ZERO) -> bool:
	if screen == Vector2i.ZERO:
		screen = DisplayServer.screen_get_usable_rect().size
	if screen.x <= 0 or screen.y <= 0:
		return true
	return WINDOW_SIZES[index].x <= screen.x and WINDOW_SIZES[index].y <= screen.y


## The window size before the player chooses: the largest 16:9 one that leaves some of the screen free.
static func default_size_index(screen := Vector2i.ZERO) -> int:
	if screen == Vector2i.ZERO:
		screen = DisplayServer.screen_get_usable_rect().size
	var best := 0
	for i in WINDOW_SIZES.size():
		var s := WINDOW_SIZES[i]
		if s.x * 9 == s.y * 16 and s.x <= screen.x * 0.9 and s.y <= screen.y * 0.9:
			best = i
	return best


## Puts the window in [param mode] at size [param index], once: asked again for what it already is, it leaves the window
## alone (a volume slider used to set the mode again at every step, and closing the pause menu undid a window the
## player had resized by hand).
static func apply_window(mode: int, index: int) -> void:
	mode = clampi(mode, 0, WINDOW_MODES.size() - 1)
	index = clampi(index, 0, WINDOW_SIZES.size() - 1)
	var full := mode < 2
	var want := Vector2i(mode, 0 if full else index)
	if want == _window_now or window_given():
		return
	_window_now = want
	match mode:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, mode == 3)
			_place_window(index)
			# A Mac leaves full screen with an animation and ignores a size set meanwhile: once more when it is over.
			var tree := Engine.get_main_loop() as SceneTree
			if tree and OS.get_name() == "macOS":
				tree.create_timer(1.0, true, false, true).timeout.connect(func(): if _window_now == want: _place_window(index))


static func _place_window(index: int) -> void:
	var room := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var size := WINDOW_SIZES[index]
	if room.size.x > 0 and room.size.y > 0:
		size = Vector2i(mini(size.x, room.size.x), mini(size.y, room.size.y))   # never larger than the screen
	DisplayServer.window_set_size(size)
	if room.size.x > 0 and room.size.y > 0:
		DisplayServer.window_set_position(room.position + (room.size - size) / 2)
## WP-198: which set of defaults the file was written with. Files from before 2 were written half filled in on the first
## launch (the Ambience slider's 0, v-sync off, smoothing off): see repair().
const version_key = "options_version"
const VERSION := 2
## The 3D edge smoothing before the player chooses: 1, the quick kind.
const DEFAULT_AA_3D := 1
const vsync_key = "vsync"
const msaa_2d_key = "msaa_2d" 
const msaa_3d_key = "msaa_3d"

# Gameplay options
const invert_vertical_axis_key = "invert_vertical_axis"
const head_bobble_key = "head_bobble"
const mouse_sensitivity_key = "mouse_sensitivity"
## WP-254 (D-321): how much one sees at once, in degrees from top to bottom (at 16:9, 75 is 107 from side to side).
const fov_key = "field_of_view"
const FOV_MIN := 65.0
const FOV_MAX := 100.0
const FOV_DEFAULT := 75.0


## 3D edge smoothing: 0 off, 1 quick (FXAA), 2 4x, 3 8x (MSAA). 2x MSAA is not offered: with the ambient occlusion,
## bounce light or reflections of Medium and High it took nearly all the soft light out of the picture (WP-198).
static func apply_aa_3d(vp: Viewport, index: int) -> void:
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if index == 1 else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_4X, Viewport.MSAA_8X][clampi(index, 0, 3)]


## What each setting may be: [smallest, largest], or a switch. A value of another kind or outside it is dropped, so that the default holds
## (WP-242: a damaged file could leave the picture at no size, the mouse turning nothing, or stop the reading half-way).
const RANGES := {
	sfx_volume_key_name: [0.0, 1.0], music_volume_key_name: [0.0, 1.0], "voice_volume": [0.0, 1.0], "ambience_volume": [0.0, 1.0],
	windowmode_key_name: [0, 3], resolution_index_key_name: [0, 7], render_scale_key: [0.25, 2.0], gui_scale_key: [0.5, 2.0],
	msaa_2d_key: [0, 3], msaa_3d_key: [0, 3], mouse_sensitivity_key: [0.001, 10.0], fov_key: [FOV_MIN, FOV_MAX], version_key: [0, 1000],
	vsync_key: true, invert_vertical_axis_key: true,
}


## Drops what cannot be a setting. True if there was any.
static func drop_nonsense(cfg: ConfigFile) -> bool:
	var found := false
	for key in RANGES:
		if !cfg.has_section_key(section_name, key):
			continue
		var v = cfg.get_value(section_name, key)
		var good : bool
		if RANGES[key] is bool:
			good = v is bool or ((v is int or v is float) and (v == 0 or v == 1))
		else:
			good = (v is int or v is float) and v >= RANGES[key][0] and v <= RANGES[key][1]   # (not a number is neither)
		if !good:
			cfg.erase_section_key(section_name, key)
			found = true
	return found


## Puts right an options file from before VERSION, or a damaged one. True if it changed anything.
static func repair(cfg: ConfigFile, screen_scale := -1.0) -> bool:
	var nonsense := drop_nonsense(cfg)
	if int(cfg.get_value(section_name, version_key, 1)) >= VERSION:
		return nonsense
	if float(cfg.get_value(section_name, EXTRA_VOLUMES["Ambience"], 1.0)) == 0.0:
		cfg.set_value(section_name, EXTRA_VOLUMES["Ambience"], 1.0)
	if int(cfg.get_value(section_name, msaa_3d_key, 0)) == 0:
		cfg.set_value(section_name, msaa_3d_key, DEFAULT_AA_3D)
	# From before the render scale's default knew high-density screens (WP-239): 1 was written, not chosen, and is four times the pixels there
	# (an M1 at 2560x1600: 15 to 20 frames a second instead of about 50).
	if float(cfg.get_value(section_name, render_scale_key, 1.0)) == 1.0:
		cfg.set_value(section_name, render_scale_key, default_render_scale(screen_scale))
	cfg.set_value(section_name, vsync_key, true)
	cfg.set_value(section_name, version_key, VERSION)
	return true
