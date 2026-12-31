class_name InputLabels
extends RefCounted
## Human-readable labels for input actions, read from the live InputMap so on-screen hints follow
## rebinding instead of hard-coding key names.

## Label of the first keyboard key (or mouse button) bound to [param action], e.g. "F5", "V", "LMB".
## Returns "?" when the action has no keyboard or mouse binding.
static func key(action: StringName) -> String:
	if !InputMap.has_action(action):
		return "?"
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			var k := e as InputEventKey
			var code := k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
			return OS.get_keycode_string(code)
	for e in InputMap.action_get_events(action):
		if e is InputEventMouseButton:
			match (e as InputEventMouseButton).button_index:
				MOUSE_BUTTON_LEFT: return "LMB"
				MOUSE_BUTTON_RIGHT: return "RMB"
				MOUSE_BUTTON_MIDDLE: return "MMB"
				MOUSE_BUTTON_WHEEL_UP: return "Wheel up"
				MOUSE_BUTTON_WHEEL_DOWN: return "Wheel down"
	return "?"


## "KEY  text" pairs joined with spaces, e.g. hint([["interact", "use"], ["jump", "jump"]]); with a gamepad in
## use, the pad's button names instead (WP-098 stage 3).
static func hint(pairs: Array) -> String:
	var parts : PackedStringArray = []
	for p in pairs:
		parts.append("%s %s" % [label(p[0]), p[1]])
	return "   ".join(parts)


# --- Gamepads (WP-098 stage 3, D-168; KI-027) -------------------------------------------------------------------
## Pad families with their own button names and glyph sheets. "generic" pads use the Xbox positions' letters
## (SDL maps every known pad onto them) and a neutral sheet: COGITO's original gamepad sheet does not follow
## Godot's button numbers past 4 (its frame 9 is a stick, 10 is empty), so shoulders showed the wrong icon.
const FAMILIES := ["xbox", "playstation", "nintendo", "generic"]
const GLYPH_SHEETS := {
	"xbox": "res://assets/Graphics/InputIcons/PadGlyphs_xbox.png",
	"playstation": "res://assets/Graphics/InputIcons/PadGlyphs_playstation.png",
	"nintendo": "res://assets/Graphics/InputIcons/PadGlyphs_nintendo.png",
	"generic": "res://assets/Graphics/InputIcons/PadGlyphs_generic.png"}
## Button names by family, indexed by JoyButton (0 bottom face, 1 right, 2 left, 3 top, 4 back, 5 guide, 6 start,
## 7/8 stick clicks, 9/10 shoulders, 11-14 d-pad up/down/left/right), then the left and right triggers.
const BUTTON_NAMES := {
	"xbox": ["A", "B", "X", "Y", "View", "Xbox", "Menu", "LS", "RS", "LB", "RB", "D-pad up", "D-pad down", "D-pad left", "D-pad right", "LT", "RT"],
	"playstation": ["Cross", "Circle", "Square", "Triangle", "Create", "PS", "Options", "L3", "R3", "L1", "R1", "D-pad up", "D-pad down", "D-pad left", "D-pad right", "L2", "R2"],
	"nintendo": ["B", "A", "Y", "X", "−", "Home", "+", "LS", "RS", "L", "R", "D-pad up", "D-pad down", "D-pad left", "D-pad right", "ZL", "ZR"],
	"generic": ["A", "B", "X", "Y", "Back", "Guide", "Start", "L3", "R3", "LB", "RB", "D-pad up", "D-pad down", "D-pad left", "D-pad right", "LT", "RT"]}


## The family of a pad from the name the system gives it (Input.get_joy_name), matched loosely: names differ by
## platform and driver ("Xbox Series Controller", "PS4 Controller", "Wireless Controller", "Nintendo Switch Pro
## Controller", "Joy-Con (L)"...).
static func family_for_name(raw: String) -> String:
	var n := raw.to_lower()
	if n.contains("xbox") or n.contains("xinput") or n.contains("x-box"):
		return "xbox"
	for k in ["playstation", "dualshock", "dualsense", "sony", "ps3", "ps4", "ps5", "wireless controller"]:
		if n.contains(k):
			return "playstation"
	for k in ["nintendo", "switch", "joy-con", "joycon", "pro controller"]:
		if n.contains(k):
			return "nintendo"
	return "generic"


## The family whose names and glyphs to show: the player's choice in Controls ("Button prompts"), or on "auto" the
## pad last used (or the first connected).
static func pad_family() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var ib : Node = tree.root.get_node_or_null(^"InputBindings") if tree else null
	var chosen := String(ib.get("button_prompts")) if ib and ib.get("button_prompts") != null else "auto"
	if chosen in FAMILIES:
		return chosen
	var index := -1
	var ih : Node = tree.root.get_node_or_null(^"InputHelper") if tree else null
	if ih and int(ih.get("device_index")) >= 0:
		index = int(ih.get("device_index"))
	elif !Input.get_connected_joypads().is_empty():
		index = Input.get_connected_joypads()[0]
	return family_for_name(Input.get_joy_name(index)) if index >= 0 else "generic"


## True when the player is using a gamepad now (the last input came from one).
static func using_pad() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var ih : Node = tree.root.get_node_or_null(^"InputHelper") if tree else null
	return ih != null and String(ih.get("device")) != "keyboard"


## The name of a gamepad event in [param family] (default: [method pad_family]), e.g. "Cross", "RB", "Left stick up".
static func pad_text(e: InputEvent, family := "") -> String:
	var names : Array = BUTTON_NAMES.get(family if family != "" else pad_family(), BUTTON_NAMES["generic"])
	if e is InputEventJoypadButton:
		var i := (e as InputEventJoypadButton).button_index
		return names[i] if i >= 0 and i < 15 else "Button %d" % i
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion
		if m.axis == JOY_AXIS_TRIGGER_LEFT:
			return names[15]
		if m.axis == JOY_AXIS_TRIGGER_RIGHT:
			return names[16]
		var stick := "Left stick" if m.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y] else "Right stick"
		var dirs := ["left", "right"] if m.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_RIGHT_X] else ["up", "down"]
		return "%s %s" % [stick, dirs[0 if m.axis_value < 0 else 1]] if m.axis <= JOY_AXIS_RIGHT_Y else "Axis %d" % m.axis
	return e.as_text() if e else "?"


## Label of the first gamepad button or stick bound to [param action] ("?" when it has none).
static func pad(action: StringName, family := "") -> String:
	if !InputMap.has_action(action):
		return "?"
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadButton:
			return pad_text(e, family)
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadMotion:
			return pad_text(e, family)
	return "?"


## The label for the device in use: [method pad] with a gamepad, else [method key].
static func label(action: StringName) -> String:
	if using_pad():
		var p := pad(action)
		if p != "?":
			return p
	return key(action)


## The glyph frame for a gamepad event in the sheets (JoyButton index; 17/18 the triggers), or -1.
static func glyph_frame(e: InputEvent) -> int:
	if e is InputEventJoypadButton:
		return (e as InputEventJoypadButton).button_index
	if e is InputEventJoypadMotion:
		return {JOY_AXIS_TRIGGER_LEFT: 17, JOY_AXIS_TRIGGER_RIGHT: 18}.get((e as InputEventJoypadMotion).axis, -1)
	return -1
