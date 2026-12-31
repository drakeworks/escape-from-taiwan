class_name BindingsPanel
extends VBoxContainer
## WP-121 (D-157): the options menu's Bindings tab (it said "Coming soon"). The control options (crouch and aiming
## as toggles, the gamepad look sensitivity), then every rebindable action by group with its keyboard/mouse and
## gamepad bindings. Choosing a binding waits for the next key, mouse button, gamepad button or stick push (Escape
## cancels); a binding another gameplay action already has is refused, naming it. Reset restores the defaults.
## Every change is saved at once (InputBindings.save).

const IB := preload("res://game/systems/input/input_bindings.gd")
const GROUPS := [["Movement", [&"forward", &"back", &"left", &"right", &"jump", &"crouch", &"sprint"]],
	["Combat", [&"action_primary", &"action_secondary", &"reload", &"melee", &"throw", &"power_use", &"power_cycle"]],
	["Interaction", [&"interact", &"interact2", &"flashlight"]],
	["Screens", [&"inventory", &"map", &"journal", &"objective_marker", &"menu"]],
	["Quick slots", [&"quickslot_1", &"quickslot_2", &"quickslot_3", &"quickslot_4"]],
	["Camera", [&"free_look", &"zoom_in", &"zoom_out"]]]
const NAMES := {&"forward": "Forward", &"back": "Back", &"left": "Left", &"right": "Right", &"jump": "Jump", &"crouch": "Crouch",
	&"sprint": "Sprint", &"action_primary": "Fire / use", &"action_secondary": "Aim", &"reload": "Reload", &"melee": "Melee", &"throw": "Throw",
	&"power_use": "Use power", &"power_cycle": "Next power", &"interact": "Interact", &"interact2": "Pick up / carry",
	&"flashlight": "Flashlight", &"inventory": "Inventory", &"map": "Map", &"journal": "Journal", &"objective_marker": "Objective marker",
	&"menu": "Menu", &"quickslot_1": "Quick slot 1", &"quickslot_2": "Quick slot 2", &"quickslot_3": "Quick slot 3", &"quickslot_4": "Quick slot 4",
	&"free_look": "Free look", &"zoom_in": "Zoom in", &"zoom_out": "Zoom out"}

## [action, kind] being rebound, or [] (tests).
var waiting : Array = []
## The last message (tests): a refusal or "".
var message := ""
var buttons := {}   # "action/kind" -> Button
var _note : Label
var _crouch : CheckButton
var _aim : CheckButton
var _sprint : CheckButton
var _marker : CheckButton
var _sens : HSlider
var _bob : HSlider
var _prompts : OptionButton
const PROMPT_NAMES := ["Automatic (the pad in use)", "Xbox", "PlayStation", "Nintendo", "Generic"]
const PROMPT_KEYS := ["auto", "xbox", "playstation", "nintendo", "generic"]


func _ib() -> Node:
	return get_node_or_null(^"/root/InputBindings")


func _ready() -> void:
	name = "BindingsPanel"
	add_theme_constant_override("separation", 6)
	var ib := _ib()
	_crouch = _check("Crouch: toggle (off: hold)", ib.crouch_toggle if ib else false, func(on: bool): _set_option("crouch_toggle", on))
	_aim = _check("Aim: toggle (off: hold)", ib.aim_toggle if ib else false, func(on: bool): _set_option("aim_toggle", on))
	# WP-173 (D-239): a sprint toggle; it switches off when Zhen stops moving.
	_sprint = _check("Sprint: toggle (off: hold; stops when you stop)", ib.sprint_toggle if ib else false, func(on: bool): _set_option("sprint_toggle", on))
	_sprint.name = "SprintToggle"
	_sens = _slider("Gamepad look sensitivity", 0.5, 2.0, 0.1, ib.gamepad_sensitivity if ib else 1.0, "gamepad_sensitivity")
	_bob = _slider("Head bob (comfort)", 0.0, 1.0, 0.1, ib.headbob if ib else 1.0, "headbob")
	# WP-157 (KI-037): the marker toggle where a gamepad reaches it (K on the keyboard).
	_marker = _check("Objective marker on screen", ib.objective_marker if ib else true, func(on: bool): _set_option("objective_marker", on))
	_marker.name = "ObjectiveMarker"
	_prompts = _prompt_picker(ib)
	_note = Label.new()
	_note.add_theme_color_override("font_color", UILook.WARN)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_note)
	for g in GROUPS:
		var gap := Control.new()
		gap.custom_minimum_size.y = 12
		add_child(gap)
		add_child(UILook.heading(g[0]))
		for a in g[1]:
			if InputMap.has_action(a):
				_row(a)
	var reset := Button.new()
	reset.text = "Reset all to defaults"
	reset.pressed.connect(reset_all)
	add_child(reset)
	UILook.settings(self)
	refresh()


func _check(label: String, on: bool, cb: Callable) -> CheckButton:
	var c := CheckButton.new()
	c.text = label
	c.button_pressed = on
	c.toggled.connect(cb)
	add_child(c)
	return c


func _slider(label: String, lo: float, hi: float, step: float, value: float, key: String) -> HSlider:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(230, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(220, 0)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v: float): _set_option(key, v))
	row.add_child(s)
	add_child(row)
	return s


## "Button prompts": which pad's names and glyphs to show (D-168, KI-027).
func _prompt_picker(ib: Node) -> OptionButton:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = "Button prompts"
	l.custom_minimum_size = Vector2(170, 0)
	row.add_child(l)
	var o := OptionButton.new()
	o.name = "ButtonPrompts"
	for n in PROMPT_NAMES:
		o.add_item(n)
	o.select(maxi(PROMPT_KEYS.find(String(ib.button_prompts) if ib else "auto"), 0))
	o.item_selected.connect(func(i: int):
		_set_option("button_prompts", PROMPT_KEYS[i])
		refresh())
	row.add_child(o)
	add_child(row)
	return o


func _set_option(key: String, value) -> void:
	var ib := _ib()
	if ib == null:
		return
	ib.set(key, value)
	ib.save()
	ib.options_changed.emit()


func _row(action: StringName) -> void:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = NAMES.get(action, String(action))
	l.custom_minimum_size = Vector2(170, 0)
	row.add_child(l)
	for kind in ["kbm", "pad"]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(160, 0)
		b.theme_type_variation = &"KeyButton"
		UILook.clipped(b)   # the picture check: "Press a key…" widened the row and scrolled the tab sideways
		b.pressed.connect(begin.bind(action, kind))
		row.add_child(b)
		buttons["%s/%s" % [action, kind]] = b
	add_child(row)


## Shows every binding as it is.
func refresh() -> void:
	var ib := _ib()
	for key in buttons:
		var parts := String(key).split("/")
		var e : InputEvent = ib.binding(StringName(parts[0]), parts[1]) if ib else null
		(buttons[key] as Button).text = IB.text(e)


## Waits for the next input for [param action]'s [param kind] binding.
func begin(action: StringName, kind: String) -> void:
	waiting = [action, kind]
	(buttons["%s/%s" % [action, kind]] as Button).text = "Press a %s" % ("key" if kind == "kbm" else "button")
	_note.text = "Press the new %s for %s. Escape cancels." % ["key or mouse button" if kind == "kbm" else "gamepad button or stick", NAMES.get(action, String(action))]


func _input(event: InputEvent) -> void:
	if waiting.is_empty() or !event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and (event as InputEventKey).keycode == KEY_ESCAPE:
		waiting = []
		refresh()
		get_viewport().set_input_as_handled()
		return
	if IB.kind_of(event) != waiting[1]:
		return
	if event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) < 0.6:
		return
	get_viewport().set_input_as_handled()
	capture(event)


## Takes [param event] as the waited-for binding.
func capture(event: InputEvent) -> void:
	var ib := _ib()
	if waiting.is_empty() or ib == null:
		return
	var action : StringName = waiting[0]
	waiting = []
	var why : String = ib.rebind(action, event)
	if why != "":
		message = "%s is already %s." % [IB.text(event), NAMES.get(StringName(why), why)]
		_note.text = message + " Choose another, or rebind that first."
	else:
		message = ""
		_note.text = ""
		ib.save()
	refresh()


func reset_all() -> void:
	var ib := _ib()
	if ib == null:
		return
	ib.reset_all()
	ib.save()
	_crouch.set_pressed_no_signal(false)
	_aim.set_pressed_no_signal(false)
	_sprint.set_pressed_no_signal(false)
	_sens.set_value_no_signal(1.0)
	_bob.set_value_no_signal(1.0)
	_marker.set_pressed_no_signal(true)
	message = ""
	_note.text = ""
	refresh()
