extends CanvasLayer
## FrameTimeOverlay autoload (WP-161, D-234): a small readout in the top-right corner with the frame rate, the
## average frame time and the worst frame of the last second, so the owner can measure the game on real hardware
## (KI-004). Unlike DevTools' overlay it works in release exports. Shown while Accessibility.show_frame_rate is on.
## Five set places to measure are listed in FULL_GAME_TEST_PLAN.md, section 8.

const WINDOW := 1.0      # seconds averaged
const REFRESH := 0.25    # seconds between updates of the text

var label : Label
var _frames := 0
var _sum := 0.0
var _worst := 0.0
var _since := 0.0
var _shown_since := 0.0
## The last second's numbers (for tests): fps, average ms, worst ms.
var fps := 0.0
var avg_ms := 0.0
var worst_ms := 0.0


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	label = Label.new()
	label.name = "FrameTime"
	label.anchor_left = 1.0
	label.anchor_right = 1.0
	label.offset_left = -300.0
	label.offset_right = -12.0
	label.offset_top = 8.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override(&"font_size", 15)
	label.add_theme_color_override(&"font_color", Color(1, 1, 1, 0.9))
	label.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override(&"outline_size", 4)
	add_child(label)
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc:
		acc.changed.connect(_sync)
	_sync()


func _sync() -> void:
	var acc := get_node_or_null(^"/root/Accessibility")
	var on : bool = acc != null and bool(acc.get("show_frame_rate"))
	visible = on
	set_process(on)
	_frames = 0
	_sum = 0.0
	_worst = 0.0
	_since = 0.0
	if on:
		label.text = "measuring…"


func _process(delta: float) -> void:
	_frames += 1
	_sum += delta
	_worst = maxf(_worst, delta)
	_since += delta
	_shown_since += delta
	if _sum >= WINDOW:
		fps = _frames / _sum
		avg_ms = _sum / _frames * 1000.0
		worst_ms = _worst * 1000.0
		_frames = 0
		_sum = 0.0
		_worst = 0.0
	if _shown_since >= REFRESH and fps > 0.0:
		_shown_since = 0.0
		label.text = "%d fps · avg %.1f ms · worst %.1f ms" % [roundi(fps), avg_ms, worst_ms]
