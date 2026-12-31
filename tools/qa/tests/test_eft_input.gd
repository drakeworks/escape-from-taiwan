extends "res://tools/qa/test_case.gd"
## WP-002: the Escape from Taiwan control scheme (game/core/controls.gd, documentation/project/CONTROLS.md).
## Every action is classified; gameplay actions have keyboard and gamepad bindings; no keyboard conflicts
## between gameplay actions; gamepad sharing only where documented; dev keys stay off gameplay keys.


func _kb(action: StringName) -> Array:
	var out := []
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			var k := e as InputEventKey
			out.append("K%d" % (k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode))
		elif e is InputEventMouseButton:
			out.append("M%d" % (e as InputEventMouseButton).button_index)
	return out


func _pad(action: StringName) -> Array:
	var out := []
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadButton:
			out.append("B%d" % (e as InputEventJoypadButton).button_index)
		elif e is InputEventJoypadMotion:
			var m := e as InputEventJoypadMotion
			out.append("A%d%s" % [m.axis, "+" if m.axis_value > 0 else "-"])
	return out


func _shared_ok(a: StringName, b: StringName) -> bool:
	for pair in EFTControls.GAMEPAD_SHARED:
		if (pair[0] == a and pair[1] == b) or (pair[0] == b and pair[1] == a):
			return true
	return false


func run() -> void:
	var all : Array[StringName] = []
	all.append_array(EFTControls.GAMEPLAY)
	all.append_array(EFTControls.UI)
	all.append_array(EFTControls.CAMERA)
	all.append_array(EFTControls.DEV)

	# 1. Every documented action exists.
	var missing := all.filter(func(a): return !InputMap.has_action(a))
	check(missing.is_empty(), "every documented action exists (missing %s)" % [missing])

	# 2. Every project action is classified (new actions must be added to controls.gd and CONTROLS.md).
	var unclassified := []
	for a in InputMap.get_actions():
		var n := String(a)
		if n.begins_with("ui_") and !all.has(a):
			continue # Godot built-in UI actions
		if n == "pause":
			continue # added at runtime by the framework menus (Esc / Start)
		if !all.has(a):
			unclassified.append(n)
	check(unclassified.is_empty(), "every input action is classified (unclassified %s)" % [unclassified])

	# 3. Gameplay: keyboard/mouse binding and gamepad binding.
	var no_kb := []
	var no_pad := []
	for a in EFTControls.GAMEPLAY:
		if _kb(a).is_empty():
			no_kb.append(a)
		if _pad(a).is_empty() and !EFTControls.GAMEPAD_VIA_MENU.has(a):
			no_pad.append(a)
	check(no_kb.is_empty(), "every gameplay action has a keyboard/mouse binding (missing %s)" % [no_kb])
	check(no_pad.is_empty(), "every gameplay action has a gamepad binding or a documented menu route (missing %s)" % [no_pad])

	# 4. No keyboard/mouse conflicts between gameplay actions.
	var kb_owner := {}
	var kb_conflicts := []
	for a in EFTControls.GAMEPLAY:
		for k in _kb(a):
			if kb_owner.has(k):
				kb_conflicts.append("%s: %s/%s" % [k, kb_owner[k], a])
			kb_owner[k] = a
	check(kb_conflicts.is_empty(), "no two gameplay actions share a key or mouse button (%s)" % [kb_conflicts])

	# 5. Gamepad sharing only where documented.
	var pad_owner := {}
	var pad_conflicts := []
	for a in EFTControls.GAMEPLAY:
		for k in _pad(a):
			if pad_owner.has(k) and !_shared_ok(pad_owner[k], a):
				pad_conflicts.append("%s: %s/%s" % [k, pad_owner[k], a])
			pad_owner[k] = a
	check(pad_conflicts.is_empty(), "gamepad buttons shared only by documented pairs (%s)" % [pad_conflicts])
	for pair in EFTControls.GAMEPAD_SHARED:
		var common := _pad(pair[0]).filter(func(k): return _pad(pair[1]).has(k))
		check(!common.is_empty(), "documented pair %s/%s really shares a button" % [pair[0], pair[1]])

	# 6. Dev keys: keyboard only, F-keys, N, B or the key left of 1 (WP-233), never on a gameplay key.
	var dev_bad := []
	for a in EFTControls.DEV:
		var keys := _kb(a)
		if keys.is_empty() or !_pad(a).is_empty():
			dev_bad.append("%s (kb %s pad %s)" % [a, keys, _pad(a)])
		for k in keys:
			var code := int(String(k).substr(1))
			var is_f := code >= KEY_F1 and code <= KEY_F12
			if !(is_f or code in [KEY_N, KEY_QUOTELEFT, KEY_B]) or kb_owner.has(k):
				dev_bad.append("%s on %s" % [a, OS.get_keycode_string(code)])
	check(dev_bad.is_empty(), "dev actions are keyboard-only on F-keys, N, B and the key left of 1, off gameplay keys (%s)" % [dev_bad])

	# 7. Expected defaults for the first-person scheme.
	var expect := {&"action_primary": "LMB", &"action_secondary": "RMB", &"interact": "F", &"interact2": "E",
		&"reload": "R", &"melee": "V", &"throw": "G", &"power_use": "Q", &"flashlight": "T", &"map": "M",
		&"journal": "J", &"inventory": "Tab", &"camera_toggle": "F5", &"t101_time_next": "F6", &"dev_teleport": "F2"}
	var wrong := []
	for a in expect:
		if InputLabels.key(a) != expect[a]:
			wrong.append("%s=%s (want %s)" % [a, InputLabels.key(a), expect[a]])
	check(wrong.is_empty(), "default keys and InputLabels match the scheme (%s)" % [wrong])

	# 8. CONTROLS.md documents every classified action.
	var doc := FileAccess.get_file_as_string("res://documentation/project/CONTROLS.md")
	var undocumented := all.filter(func(a): return doc.find("`%s`" % a) < 0)
	check(doc.length() > 0 and undocumented.is_empty(), "CONTROLS.md documents every action (missing %s)" % [undocumented])
