class_name SleepMenu
extends CanvasLayer
## Sleep choices at the safehouse bed (WP-044): until morning (06:00), until evening (18:00), a 2-hour
## nap, cancel. Shows the time and why sleep is refused. A short fade to black covers the skip.

const CHOICES := [["Sleep until morning (06:00)", "morning"], ["Sleep until evening (18:00)", "evening"], ["Nap for 2 hours", "nap"]]

var bed : SafehouseBed
var pic
var player : Node
var is_open := false
var _panel : PanelContainer
var _label : Label
var _box : VBoxContainer
var _fade : ColorRect


func _init() -> void:
	layer = 8
	visible = false


func _ready() -> void:
	var pg := UILook.page("Sleep", 420.0)
	_panel = pg[0]
	UILook.centred(self, _panel)
	_box = pg[1]
	_box.add_theme_constant_override("separation", 6)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size.x = 370
	_box.add_child(_label)
	for c in CHOICES:
		var b := Button.new()
		b.text = c[0]
		b.name = "Sleep_" + c[1]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(choose.bind(c[1]))
		_box.add_child(b)
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.name = "Cancel"
	cancel.alignment = HORIZONTAL_ALIGNMENT_LEFT
	cancel.pressed.connect(close)
	_box.add_child(cancel)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


func open(p_pic) -> void:
	pic = p_pic
	player = pic.get_parent() if pic else null
	is_open = true
	visible = true
	_panel.visible = true
	var why := bed.sleep_refusal()
	_label.text = "It is %s.%s" % [TimeSkip.clock_text(bed.clock()), ("\n" + why) if why != "" else ""]
	for c in _box.get_children():
		if c is Button and c.name != "Cancel":
			(c as Button).disabled = why != ""
	if player:
		player.set("is_showing_ui", true)
		if player.has_method("_on_pause_movement"):
			player._on_pause_movement()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	(_box.get_child(_box.get_child_count() - 1) as Button).grab_focus.call_deferred()


func close() -> void:
	if !is_open:
		return
	is_open = false
	visible = false
	if player:
		player.set("is_showing_ui", false)
		if player.has_method("_on_resume_movement"):
			player._on_resume_movement()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func choose(which: String) -> void:
	var now := bed.clock()
	var hours := 2.0
	match which:
		"morning":
			hours = TimeSkip.hours_until(now, 6.0)
		"evening":
			hours = TimeSkip.hours_until(now, 18.0)
	_panel.visible = false
	_fade.color.a = 1.0
	var result := bed.sleep(hours, pic)
	close()
	visible = true   # keep the fade
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 1.2)
	tw.tween_callback(func(): if !is_open: visible = false)
	if !result.ok and pic:
		pic.send_hint(null, result.reason)


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
