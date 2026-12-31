class_name CreditsScreen
extends CanvasLayer
## WP-100 (D-169): the credits, from the main menu. Built from the asset register (AssetRegister.credits_text) with
## Godot's licence and components. Scrolls by itself; the d-pad, stick or wheel scroll it; Back (or B / Esc) closes.

signal closed

const SCROLL_SPEED := 40.0   # px/s when left alone

var text : RichTextLabel
var back : Button
var auto_scroll := true


static func open(parent: Node) -> CreditsScreen:
	var s := CreditsScreen.new()
	parent.add_child(s)
	return s


func _ready() -> void:
	name = "CreditsScreen"
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.045, 0.052)   # opaque: the picture check saw the menu's title through it
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 160)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)
	text = RichTextLabel.new()
	text.name = "CreditsText"
	text.bbcode_enabled = true
	text.fit_content = false
	text.scroll_active = true
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text.focus_mode = Control.FOCUS_NONE
	text.add_theme_font_size_override("normal_font_size", 18)
	text.text = AssetRegister.credits_text(true)
	col.add_child(text)
	back = Button.new()
	back.name = "Back"
	back.text = "Back"
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.custom_minimum_size = Vector2(220, 46)
	back.pressed.connect(close)
	col.add_child(back)
	back.grab_focus.call_deferred()


func _process(delta: float) -> void:
	if !auto_scroll:
		return
	var bar := text.get_v_scroll_bar()
	bar.value += SCROLL_SPEED * delta


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
		return
	var step := 0.0
	if event.is_action_pressed("ui_down", true):
		step = 120.0
	elif event.is_action_pressed("ui_up", true):
		step = -120.0
	elif event is InputEventMouseButton and event.pressed:
		step = {MOUSE_BUTTON_WHEEL_DOWN: 60.0, MOUSE_BUTTON_WHEEL_UP: -60.0}.get(event.button_index, 0.0)
	elif event is InputEventPanGesture:
		step = (event as InputEventPanGesture).delta.y * 40.0   # a Mac trackpad's two-finger scroll (WP-146)
	if step != 0.0:
		auto_scroll = false   # the player took over
		text.get_v_scroll_bar().value += step
		get_viewport().set_input_as_handled()


func close() -> void:
	closed.emit()
	queue_free()
