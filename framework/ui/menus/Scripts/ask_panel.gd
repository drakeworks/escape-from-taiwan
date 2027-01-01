class_name AskPanel
extends CanvasLayer
## A question over everything, with two or three answers (WP-207): "Quit without saving?". Works with the mouse, the keys and
## a pad, also while the game is paused; Escape or a pad's B takes the last answer (the harmless one, which has the focus unless another is given).

signal answered(index: int)

var _buttons : Array[Button] = []
var _back : Control = null
var _first := -1


## Shows [param title] and [param text] with [param answers]; [param then] is called with the answer's index.
static func ask(from: Node, title: String, text: String, answers: Array, then: Callable, first := -1) -> AskPanel:
	var p := AskPanel.new()
	p._back = from.get_viewport().gui_get_focus_owner()
	p._first = first
	p.layer = 120
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p._build(title, text, answers)
	p.answered.connect(then, CONNECT_ONE_SHOT)
	from.get_tree().root.add_child(p)
	return p


static func current(tree: SceneTree) -> AskPanel:
	for c in tree.root.get_children():
		if c is AskPanel and !c.is_queued_for_deletion():
			return c
	return null


func _build(title: String, text: String, answers: Array) -> void:
	name = "AskPanel"
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.65)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.theme = load("res://framework/ui/theme/Cogito_Theme_A.tres")
	add_child(mid)
	var panel := PanelContainer.new()
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.055, 0.06, 0.07)
	back.border_color = Color(1, 1, 1, 0.25)
	back.set_border_width_all(1)
	back.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", back)
	mid.add_child(panel)
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(m)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.custom_minimum_size.x = 460
	m.add_child(box)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 28)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 19)
	box.add_child(l)
	for i in answers.size():
		var b := Button.new()
		b.name = "Answer%d" % i
		b.text = answers[i]
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size.y = 44
		b.pressed.connect(_answer.bind(i))
		box.add_child(b)
		_buttons.append(b)
	for i in _buttons.size():   # the arrows stay inside the question
		var up := _buttons[posmod(i - 1, _buttons.size())]
		var down := _buttons[(i + 1) % _buttons.size()]
		_buttons[i].focus_neighbor_top = NodePath("../" + up.name)
		_buttons[i].focus_neighbor_bottom = NodePath("../" + down.name)
		_buttons[i].focus_previous = _buttons[i].focus_neighbor_top
		_buttons[i].focus_next = _buttons[i].focus_neighbor_bottom
		_buttons[i].focus_neighbor_left = NodePath(".")
		_buttons[i].focus_neighbor_right = NodePath(".")


func _ready() -> void:
	_buttons[_first].grab_focus.call_deferred()
	UIFit.keep(get_child(1) as Control, true)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_answer(_buttons.size() - 1)


func _answer(i: int) -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	if is_instance_valid(_back) and _back.is_inside_tree() and _back.is_visible_in_tree():
		_back.grab_focus.call_deferred()
	answered.emit(i)
