extends Control

@export var default_hint_icon : Texture2D

@onready var spacer_x: Panel = $HBoxContainer/SpacerX
@onready var hint_icon: TextureRect = $HBoxContainer/MarginContainer/HBoxContainer/HintIcon
@onready var hint_text: Label = $HBoxContainer/MarginContainer/HBoxContainer/HintText
@onready var hint_timer: Timer = $HintTimer

## Reading time: this many characters a second, after a moment to notice it.
const READ_CHARS := 16.0
const READ_BASE := 1.5
const READ_MAX := 15.0

var tween_time: float = 0.5
var hint_time: float = 4.5
var fade_in_tween : Tween
var fade_out_tween : Tween
## How much of the screen's width the words may take before they wrap.
var widest := 0.45



func _ready() -> void:
	hint_timer.timeout.connect(on_hint_timeout)
	hint_timer.wait_time = hint_time
	# As tall as its text (WP-196): one line's height was kept whatever it held, and the next hint lay over the rest.
	var row := $HBoxContainer as Control
	row.resized.connect(func(): custom_minimum_size.y = maxf(40.0, row.size.y))

	fade_in_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).set_parallel()
	fade_in_tween.tween_property(spacer_x,"custom_minimum_size", Vector2(0,0),tween_time)
	

func set_hint(passed_hint_icon:Texture2D, passed_hint_text:String):
	hint_text.text = passed_hint_text
	# EFT (WP-193): a long hint wraps at about half the screen instead of running off its right edge (it did at a
	# large GUI scale).
	var max_w := get_viewport_rect().size.x * widest if is_inside_tree() else 520.0
	var font := hint_text.get_theme_font(&"font")
	var fs := hint_text.get_theme_font_size(&"font_size")
	var w := font.get_string_size(passed_hint_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if font else 0.0
	if w > max_w:
		hint_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint_text.custom_minimum_size.x = max_w
	else:
		hint_text.autowrap_mode = TextServer.AUTOWRAP_OFF
		hint_text.custom_minimum_size.x = 0.0
	if passed_hint_icon != null:
		hint_icon.set_texture(passed_hint_icon)
	else:
		hint_icon.set_texture(default_hint_icon)

	# Starts the timer that sets how long the hint is going to be displayed: time enough to read it (WP-196).
	hint_timer.start(clampf(READ_BASE + passed_hint_text.length() / READ_CHARS, hint_time, READ_MAX))


## Out of sight, its time standing still, while a screen is open (WP-240).
func hold(on: bool) -> void:
	visible = !on
	hint_timer.paused = on


func on_hint_timeout():
	leave(tween_time * 2.0)


## On its way out (it no longer counts).
var leaving := false

func leave(seconds: float) -> void:
	if leaving:
		return
	leaving = true
	fade_out_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	fade_out_tween.tween_property(self, "modulate", Color.TRANSPARENT, seconds)
	fade_out_tween.tween_callback(queue_free)
