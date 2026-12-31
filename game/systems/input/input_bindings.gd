extends Node
## WP-121 (checkpoint 0144, D-157): rebinding and control options. Autoload "InputBindings".
## - The defaults are the project's InputMap as it stands at start-up (captured once); the player's bindings are
##   kept in [constant PATH] (section "bindings": per action, its keyboard/mouse event and its gamepad event) and
##   applied over them at start-up.
## - rebind(): one action's keyboard/mouse binding (a key or mouse button) or gamepad binding (a button, or an
##   axis pushed past half way) is replaced. Among the gameplay actions (EFTControls.GAMEPLAY) a keyboard or mouse
##   binding may not be shared: it is refused, naming the action that has it. Gamepad buttons the scheme already
##   shares on purpose (EFTControls.GAMEPAD_SHARED) stay allowed; other shared buttons are refused the same way.
## - reset() one action or reset_all(); save() writes the file.
## - Options (section "options"): crouch as a toggle, aiming as a toggle, sprint as a toggle (WP-173, D-239: it
##   switches off when Zhen stops moving), the gamepad look sensitivity (0.5-2.0).
##   is_held() answers for the player and the weapon rig: a toggled action flips on each press.
## On-screen hints follow by themselves (InputLabels reads the live InputMap).

signal bindings_changed
## An option changed (crouch_toggle, aim_toggle, gamepad_sensitivity, headbob, objective_marker).
signal options_changed

const PATH := "user://input_bindings.cfg"
const KINDS := ["kbm", "pad"]
## Actions that can be toggles, and their option keys.
const TOGGLES := {&"crouch": "crouch_toggle", &"action_secondary": "aim_toggle", &"sprint": "sprint_toggle"}

## Where the player's file is (tests point it elsewhere).
var path := PATH
var crouch_toggle := false
var aim_toggle := false
## WP-173: sprint as a toggle (the player releases it when the move input stops).
var sprint_toggle := false
var gamepad_sensitivity := 1.0
## Head bob strength, 0 (off) to 1 (the movement preset's); the player applies it (EFTPlayer.apply_headbob_comfort).
var headbob := 1.0
## WP-157 (KI-037): the objective marker on screen; K toggles it, Options > Controls too (the gamepad's way).
var objective_marker := true
## Which pad's button names and glyphs prompts show: "auto" (the pad in use) or one of InputLabels.FAMILIES (D-168).
var button_prompts := "auto"
var _defaults := {}   # action -> Array[InputEvent]
var _toggled := {}    # action -> bool


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	capture_defaults()
	load_file()
	# A Mac trackpad's scroll and pinch as the wheel's zoom (WP-146).
	var tg := TrackpadGestures.new()
	tg.name = "TrackpadGestures"
	add_child(tg)


func capture_defaults() -> void:
	_defaults.clear()
	for a in actions():
		_defaults[a] = InputMap.action_get_events(a).duplicate()


## The actions the player can rebind: the gameplay ones, the camera extras.
func actions() -> Array[StringName]:
	var out : Array[StringName] = []
	for a in EFTControls.GAMEPLAY + EFTControls.CAMERA:
		if InputMap.has_action(a):
			out.append(a)
	return out


static func kind_of(e: InputEvent) -> String:
	if e is InputEventKey or e is InputEventMouseButton:
		return "kbm"
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		return "pad"
	return ""


## The action's current binding of [param kind] ("kbm" or "pad"), or null.
func binding(action: StringName, kind: String) -> InputEvent:
	if !InputMap.has_action(action):
		return null
	for e in InputMap.action_get_events(action):
		if kind_of(e) == kind:
			return e
	return null


## Human-readable text for a binding.
static func text(e: InputEvent) -> String:
	if e == null:
		return "—"
	if e is InputEventKey:
		var k := e as InputEventKey
		var code := k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
		return OS.get_keycode_string(code)
	if e is InputEventMouseButton:
		return {MOUSE_BUTTON_LEFT: "LMB", MOUSE_BUTTON_RIGHT: "RMB", MOUSE_BUTTON_MIDDLE: "MMB", MOUSE_BUTTON_WHEEL_UP: "Wheel up",
			MOUSE_BUTTON_WHEEL_DOWN: "Wheel down", MOUSE_BUTTON_XBUTTON1: "Mouse 4", MOUSE_BUTTON_XBUTTON2: "Mouse 5"}.get((e as InputEventMouseButton).button_index, "Mouse %d" % (e as InputEventMouseButton).button_index)
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		return InputLabels.pad_text(e)   # D-168: named for the pad family (Cross / A / B...)
	return e.as_text()


static func _same(a: InputEvent, b: InputEvent) -> bool:
	if a == null or b == null or kind_of(a) != kind_of(b):
		return false
	if a is InputEventKey and b is InputEventKey:
		var ka := (a as InputEventKey).physical_keycode if (a as InputEventKey).physical_keycode != KEY_NONE else (a as InputEventKey).keycode
		var kb := (b as InputEventKey).physical_keycode if (b as InputEventKey).physical_keycode != KEY_NONE else (b as InputEventKey).keycode
		return ka == kb
	if a is InputEventMouseButton and b is InputEventMouseButton:
		return (a as InputEventMouseButton).button_index == (b as InputEventMouseButton).button_index
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	if a is InputEventJoypadMotion and b is InputEventJoypadMotion:
		return (a as InputEventJoypadMotion).axis == (b as InputEventJoypadMotion).axis and signf((a as InputEventJoypadMotion).axis_value) == signf((b as InputEventJoypadMotion).axis_value)
	return false


## The gameplay action other than [param action] already bound to [param e] (allowed gamepad pairs excepted), or &"".
func conflict(action: StringName, e: InputEvent) -> StringName:
	if !EFTControls.GAMEPLAY.has(action):
		return &""
	for other in EFTControls.GAMEPLAY:
		if other == action or !InputMap.has_action(other):
			continue
		for ev in InputMap.action_get_events(other):
			if _same(ev, e):
				if kind_of(e) == "pad":
					var allowed := false
					for pair in EFTControls.GAMEPAD_SHARED:
						allowed = allowed or ((pair[0] == action and pair[1] == other) or (pair[1] == action and pair[0] == other))
					if allowed:
						continue
				return other
	return &""


## A clean copy of a captured event (no device, no pressed state; a key by its physical code).
static func clean(e: InputEvent) -> InputEvent:
	if e is InputEventKey:
		var k := InputEventKey.new()
		var src := e as InputEventKey
		k.physical_keycode = src.physical_keycode if src.physical_keycode != KEY_NONE else src.keycode
		return k
	if e is InputEventMouseButton:
		var m := InputEventMouseButton.new()
		m.button_index = (e as InputEventMouseButton).button_index
		return m
	if e is InputEventJoypadButton:
		var b := InputEventJoypadButton.new()
		b.button_index = (e as InputEventJoypadButton).button_index
		return b
	if e is InputEventJoypadMotion:
		var j := InputEventJoypadMotion.new()
		j.axis = (e as InputEventJoypadMotion).axis
		j.axis_value = 1.0 if (e as InputEventJoypadMotion).axis_value > 0.0 else -1.0
		return j
	return null


## Binds [param e] as [param action]'s binding of its kind. Returns "" or why not (the action that has it).
func rebind(action: StringName, e: InputEvent) -> String:
	var kind := kind_of(e)
	if !InputMap.has_action(action) or kind == "":
		return "not a binding"
	var c := clean(e)
	var other := conflict(action, c)
	if other != &"":
		return String(other)
	var old := binding(action, kind)
	if old:
		InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, c)
	bindings_changed.emit()
	return ""


func reset(action: StringName) -> void:
	if !_defaults.has(action):
		return
	InputMap.action_erase_events(action)
	for e in _defaults[action]:
		InputMap.action_add_event(action, e)
	bindings_changed.emit()


func reset_all() -> void:
	for a in _defaults:
		reset(a)
	crouch_toggle = false
	aim_toggle = false
	sprint_toggle = false
	gamepad_sensitivity = 1.0
	headbob = 1.0
	objective_marker = true
	button_prompts = "auto"
	_toggled.clear()
	options_changed.emit()


## True if the player's binding differs from the default.
func is_changed(action: StringName) -> bool:
	for kind in KINDS:
		var now := binding(action, kind)
		var was : InputEvent = null
		for e in _defaults.get(action, []):
			if kind_of(e) == kind:
				was = e
				break
		if (now == null) != (was == null) or (now and !_same(now, was)):
			return true
	return false


func save() -> int:
	var cf := ConfigFile.new()
	for a in actions():
		if !is_changed(a):
			continue
		for kind in KINDS:
			var e := binding(a, kind)
			if e:
				cf.set_value("bindings", "%s/%s" % [a, kind], e)
	cf.set_value("options", "crouch_toggle", crouch_toggle)
	cf.set_value("options", "aim_toggle", aim_toggle)
	cf.set_value("options", "sprint_toggle", sprint_toggle)
	cf.set_value("options", "gamepad_sensitivity", gamepad_sensitivity)
	cf.set_value("options", "headbob", headbob)
	cf.set_value("options", "objective_marker", objective_marker)
	cf.set_value("options", "button_prompts", button_prompts)
	return cf.save(path)


## Applies the player's file over the defaults (nothing if there is none).
func load_file() -> void:
	var cf := ConfigFile.new()
	if cf.load(path) != OK:
		return
	if cf.has_section("bindings"):
		for key in cf.get_section_keys("bindings"):
			var parts := String(key).split("/")
			if parts.size() != 2 or !InputMap.has_action(StringName(parts[0])):
				continue
			var e = cf.get_value("bindings", key)
			if e is InputEvent:
				var old := binding(StringName(parts[0]), parts[1])
				if old:
					InputMap.action_erase_event(StringName(parts[0]), old)
				InputMap.action_add_event(StringName(parts[0]), e)
	crouch_toggle = bool(cf.get_value("options", "crouch_toggle", false))
	aim_toggle = bool(cf.get_value("options", "aim_toggle", false))
	sprint_toggle = bool(cf.get_value("options", "sprint_toggle", false))
	gamepad_sensitivity = clampf(float(cf.get_value("options", "gamepad_sensitivity", 1.0)), 0.5, 2.0)
	headbob = clampf(float(cf.get_value("options", "headbob", 1.0)), 0.0, 1.0)
	objective_marker = bool(cf.get_value("options", "objective_marker", true))
	var bp := String(cf.get_value("options", "button_prompts", "auto"))
	button_prompts = bp if bp == "auto" or bp in InputLabels.FAMILIES else "auto"
	bindings_changed.emit()
	options_changed.emit()


## Held, or toggled on by its last press when it is set as a toggle (crouch, aiming, sprint).
func is_held(action: StringName) -> bool:
	var toggle := (action == &"crouch" and crouch_toggle) or (action == &"action_secondary" and aim_toggle) or (action == &"sprint" and sprint_toggle)
	if !toggle:
		return Input.is_action_pressed(action)
	return bool(_toggled.get(action, false))


func _process(_delta: float) -> void:
	for a in TOGGLES:
		if InputMap.has_action(a) and Input.is_action_just_pressed(a):
			_toggled[a] = !bool(_toggled.get(a, false))


## A toggled action released (e.g. aiming when the weapon is put away).
func release(action: StringName) -> void:
	_toggled[action] = false
