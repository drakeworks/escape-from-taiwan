extends "res://tools/qa/test_case.gd"
## WP-121: rebinding and control options (InputBindings, BindingsPanel; D-157).
## - The defaults are the project's; jump on a free key: the InputMap and the on-screen labels follow.
## - A key another gameplay action has is refused, naming it; a gamepad button likewise, except the pairs the
##   scheme shares on purpose.
## - Saved, reset, loaded again: the player's binding returns.
## - Crouch as a toggle: a press turns it on, the next off; as a hold, it follows the button.
## - Head bob (comfort) from the tab reaches the player and the file.
## - The options menu's Bindings tab: "Controls", the options and a row per action; a binding chosen there, a
##   refusal shown there; reset to defaults.

const TEST_PATH := "user://test_input_bindings.cfg"


func _key(code: Key) -> InputEventKey:
	var k := InputEventKey.new()
	k.physical_keycode = code
	k.keycode = code
	k.pressed = true
	return k


func _pad(b: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = true
	return e


## A letter no action has (the scheme uses many: K is the objective marker's).
func _free_key(skip: Array) -> Key:
	for code in range(KEY_A, KEY_Z + 1):
		var used := skip.has(code)
		for a in InputMap.get_actions():
			for e in InputMap.action_get_events(a):
				if e is InputEventKey and ((e as InputEventKey).physical_keycode == code or (e as InputEventKey).keycode == code):
					used = true
		if !used:
			return code as Key
	return KEY_NONE


func run() -> void:
	var ib := get_node("/root/InputBindings")
	ib.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.reset_all()
	var jump0 : String = ib.text(ib.binding(&"jump", "kbm"))
	var all_kbm := true
	for a in EFTControls.GAMEPLAY:
		all_kbm = all_kbm and ib.binding(a, "kbm") != null
	var free1 := _free_key([])
	var free2 := _free_key([free1])
	var n1 := OS.get_keycode_string(free1)
	var r1 : String = ib.rebind(&"jump", _key(free1))
	check(jump0 == "Space" and all_kbm and r1 == "" and InputLabels.key(&"jump") == n1 and ib.is_changed(&"jump"),
		"defaults: every gameplay action bound (jump on %s); jump on %s: the InputMap and the labels follow" % [jump0, n1])

	var w : InputEvent = ib.binding(&"forward", "kbm")
	var r2 : String = ib.rebind(&"jump", w)
	var r3 : String = ib.rebind(&"flashlight", _pad(JOY_BUTTON_X))
	var r4 : String = ib.rebind(&"power_cycle", _pad(JOY_BUTTON_LEFT_SHOULDER))
	check(r2 == "forward" and InputLabels.key(&"jump") == n1 and (r3 == "interact" or r3 == "reload") and r4 == "",
		"refused: jump on forward's key (%s), the flashlight on X (%s); allowed: the next power on LB, shared with the power by design" % [r2, r3])

	ib.save()
	ib.reset_all()
	var reset_ok : bool = InputLabels.key(&"jump") == "Space"
	ib.load_file()
	check(reset_ok and InputLabels.key(&"jump") == n1 and FileAccess.file_exists(TEST_PATH), "saved, reset (Space), loaded again: %s" % n1)

	ib.reset_all()
	ib.crouch_toggle = true
	Input.action_press(&"crouch")
	await frames(3)
	var on1 : bool = ib.is_held(&"crouch")
	Input.action_release(&"crouch")
	await frames(3)
	var still : bool = ib.is_held(&"crouch")
	Input.action_press(&"crouch")
	await frames(3)
	Input.action_release(&"crouch")
	await frames(3)
	var off : bool = !ib.is_held(&"crouch")
	ib.crouch_toggle = false
	Input.action_press(&"crouch")
	await frames(2)
	var held : bool = ib.is_held(&"crouch")
	Input.action_release(&"crouch")
	await frames(2)
	check(on1 and still and off and held and !ib.is_held(&"crouch"), "crouch as a toggle: on with a press, still on released, off with the next; as a hold it follows the key")

	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await frames(5)
	var panel := menu.find_child("BindingsPanel", true, false) as BindingsPanel
	var title := menu.get_node_or_null(^"Bindings/ScrollContainer/VBoxContainer/BindingsTitle") as Label
	var rows := 0
	for g in BindingsPanel.GROUPS:
		for a in g[1]:
			if InputMap.has_action(a):
				rows += 1
	check(panel != null and title.text == "Controls" and panel.buttons.size() == rows * 2 and String((panel.buttons["jump/kbm"] as Button).text) == "Space",
		"the Bindings tab: 'Controls', %d actions with two bindings each" % rows)
	panel.begin(&"jump", "kbm")
	var waiting_text : String = (panel.buttons["jump/kbm"] as Button).text
	panel.capture(_key(free2))
	var bound : String = (panel.buttons["jump/kbm"] as Button).text
	panel.begin(&"sprint", "kbm")
	panel.capture(_key(free2))
	var refusal : String = panel.message
	var player := (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	get_tree().root.add_child(player)
	await frames(3)
	var bob_full : float = player.WIGGLE_ON_WALKING_INTENSITY
	panel._bob.value = 0.0
	await frames(1)
	var bob_off : float = player.WIGGLE_ON_WALKING_INTENSITY
	var saved_bob : float = 1.0
	var cf := ConfigFile.new()
	if cf.load(TEST_PATH) == OK:
		saved_bob = float(cf.get_value("options", "headbob", 1.0))
	player.free()
	check(bob_full > 0.0 and bob_off == 0.0 and ib.headbob == 0.0 and saved_bob == 0.0,
		"head bob (comfort) set to off in the tab: saved, and the player's walking bob %.2f -> %.2f" % [bob_full, bob_off])
	panel.reset_all()
	check(waiting_text.begins_with("Press") and bound == OS.get_keycode_string(free2) and refusal.contains("Jump") and InputLabels.key(&"jump") == "Space" and !ib.is_changed(&"sprint"),
		"in the tab: jump on a free key; sprint on it refused ('%s'); reset to defaults" % refusal)
	menu.queue_free()
	ib.reset_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.path = ib.PATH
