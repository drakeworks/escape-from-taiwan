class_name AccessibilityPanel
extends VBoxContainer
## WP-098 stage 1 (D-166): the options menu's Accessibility tab; stage 2 (D-167) adds the difficulty at its top. Subtitles (on, size), colour vision (the HUD
## palette, with a swatch row showing it), camera shake when hit, the infection's blur, reduced motion (WP-150,
## D-216: while it is on, the shake switch is greyed: reduced motion stills the shake too), and a reset. Every
## change goes to the Accessibility autoload, which applies and saves it at once.

const SIZES := ["Small", "Medium", "Large"]
const VISION_NAMES := ["Normal", "Deuteranopia (red-green)", "Protanopia (red-green)", "Tritanopia (blue-yellow)"]
const SWATCHES := [&"health", &"stamina", &"hunger", &"thirst", &"fatigue", &"serum", &"hit_head", &"hit_kill", &"current", &"done"]

var subtitles : CheckButton
var size_opt : OptionButton
var vision_opt : OptionButton
var shake : CheckButton
var blur : CheckButton
var motion : CheckButton
var gore_opt : OptionButton
var remarks_opt : OptionButton
const GORE_NAMES := ["Full", "Less: small marks, none on walls", "None"]
const REMARK_NAMES := ["Often", "Sometimes", "Never"]
var frame_rate : CheckButton
var play_log : CheckButton
var lessons : CheckButton
var swatch_row : HBoxContainer
var difficulty_opt : OptionButton
const DIFFICULTY_NAMES := ["Easy: half the damage, fewer infected, more loot", "Normal", "Hard: more damage, more infected, less loot"]


func _acc() -> Node:
	return get_node_or_null(^"/root/Accessibility")


func _ready() -> void:
	name = "AccessibilityPanel"
	add_theme_constant_override("separation", 10)
	var acc := _acc()
	_header("Difficulty")
	var di : int = Accessibility.DIFFICULTIES.find(acc.difficulty) if acc else 1
	difficulty_opt = _options("How hard it is", DIFFICULTY_NAMES, maxi(di, 0), func(i: int): _apply_option("difficulty", Accessibility.DIFFICULTIES[i]))
	var note := Label.new()
	note.text = "The number of infected changes from the next region you enter."
	note.theme_type_variation = &"Muted"
	add_child(note)
	lessons = _check("Show a control when it is first needed", acc.lessons if acc else true, "lessons")
	lessons.name = "Lessons"
	_header("Subtitles")
	subtitles = _check("Show subtitles for spoken lines", acc.subtitles if acc else true, "subtitles")
	size_opt = _options("Subtitle size", SIZES, acc.subtitle_size if acc else 1, func(i: int): _apply_option("subtitle_size", i))
	var ri : int = Accessibility.REMARKS.find(acc.remarks) if acc else 0
	remarks_opt = _options("Remarks between scenes", REMARK_NAMES, maxi(ri, 0), func(i: int): _apply_option("remarks", Accessibility.REMARKS[i]))
	_header("Colour vision")
	var vi : int = Accessibility.VISIONS.find(acc.vision) if acc else 0
	vision_opt = _options("HUD colours for", VISION_NAMES, maxi(vi, 0), func(i: int): _apply_option("vision", Accessibility.VISIONS[i]))
	swatch_row = HBoxContainer.new()
	swatch_row.name = "Swatches"
	swatch_row.add_theme_constant_override("separation", 6)
	add_child(swatch_row)
	_header("Effects")
	shake = _check("Camera shake when hit", acc.camera_shake if acc else true, "camera_shake")
	blur = _check("Infection blur and vignette", acc.infection_effects if acc else true, "infection_effects")
	motion = _check("Reduced motion: still the menu, head bob, weapon sway and camera shake", acc.reduced_motion if acc else false, "reduced_motion")
	motion.name = "ReducedMotion"
	var gi : int = Accessibility.GORES.find(acc.gore) if acc else 0
	gore_opt = _options("Blood", GORE_NAMES, maxi(gi, 0), func(i: int): _apply_option("gore", Accessibility.GORES[i]))
	_header("Performance")
	frame_rate = _check("Show frame rate and frame times (top right)", acc.show_frame_rate if acc else false, "show_frame_rate")
	frame_rate.name = "ShowFrameRate"
	play_log = _check("Keep a play log on this computer (time per act, deaths, saves)", acc.play_log if acc else true, "play_log")
	play_log.name = "PlayLog"
	var open_logs := Button.new()
	open_logs.name = "OpenPlayLogs"
	open_logs.text = "Open the play-log folder"
	open_logs.pressed.connect(func():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://playlogs"))
		OS.shell_open(ProjectSettings.globalize_path("user://playlogs")))
	add_child(open_logs)
	var reset := Button.new()
	reset.name = "ResetAccessibility"
	reset.text = "Reset accessibility to defaults"
	reset.pressed.connect(reset_all)
	add_child(reset)
	_swatches()
	_grey()
	UILook.settings(self)


func _header(text: String) -> void:
	if get_child_count() > 0:
		var gap := Control.new()
		gap.custom_minimum_size.y = 12
		add_child(gap)
	add_child(UILook.heading(text))


func _check(text: String, on: bool, key: String) -> CheckButton:
	var c := CheckButton.new()
	c.text = text
	c.button_pressed = on
	c.toggled.connect(func(v: bool): _apply_option(key, v))
	add_child(c)
	return c


func _options(label: String, items: Array, selected: int, on_pick: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(200, 0)
	row.add_child(l)
	var o := OptionButton.new()
	for it in items:
		o.add_item(it)
	o.select(selected)
	o.custom_minimum_size = Vector2(300, 0)
	o.item_selected.connect(on_pick)
	row.add_child(o)
	add_child(row)
	return o


func _apply_option(key: String, value) -> void:
	var acc := _acc()
	if acc:
		acc.set_option(key, value)
	_swatches()
	_grey()


## The shake switch is greyed while reduced motion is on (it stills the shake as well).
func _grey() -> void:
	if shake and motion:
		shake.disabled = motion.button_pressed


func _swatches() -> void:
	if swatch_row == null:
		return
	for c in swatch_row.get_children():
		c.queue_free()
	var acc := _acc()
	for k in SWATCHES:
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(28, 18)
		r.color = acc.colour(k) if acc else Color.WHITE
		r.tooltip_text = String(k)
		swatch_row.add_child(r)


func reset_all() -> void:
	var acc := _acc()
	if acc:
		acc.reset()
	subtitles.set_pressed_no_signal(true)
	size_opt.select(1)
	vision_opt.select(0)
	shake.set_pressed_no_signal(true)
	blur.set_pressed_no_signal(true)
	motion.set_pressed_no_signal(false)
	gore_opt.select(0)
	remarks_opt.select(0)
	frame_rate.set_pressed_no_signal(false)
	play_log.set_pressed_no_signal(true)
	difficulty_opt.select(1)
	_swatches()
	_grey()
