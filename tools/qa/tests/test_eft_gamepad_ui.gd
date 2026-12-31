extends "res://tools/qa/test_case.gd"
## WP-098 stage 3: the gamepad through every screen, and button names and glyphs by pad (D-168; KI-027).
## - Pads are told apart by the name the system gives them: Xbox, PlayStation, Nintendo, else generic.
## - Each family names the buttons its own way (A / Cross / B for the bottom face button), on-screen hints follow
##   the device in use, and Controls > Button prompts can fix a family (saved, reset).
## - Prompt icons use the family's glyph sheet (a generic pad gets a neutral one); every sheet has a glyph in
##   every frame the bindings use (COGITO's own sheet did not follow Godot's button numbers past 4).
## - With gamepad events alone (the d-pad, A, B): the inventory, the workbench, the sleep menu, the travel and
##   dialogue box, the options menu and the end card each open with focus on a control, the d-pad moves it, A
##   presses, B closes.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const TEST_PATH := "user://test_gamepad_ui.cfg"

var p : EFTPlayer
var pic


func _pad(b: JoyButton) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = true
	send(e)
	await frames(2)
	var u := InputEventJoypadButton.new()
	u.button_index = b
	u.pressed = false
	send(u)
	await frames(2)


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


## Focus is on a visible control inside [param screen].
func _focused_in(screen: Node) -> bool:
	var f := _focus()
	return f != null and f.is_visible_in_tree() and screen.is_ancestor_of(f)


func _bottom_face(family: String) -> String:
	return InputLabels.BUTTON_NAMES[family][0]


func run() -> void:
	EndFilm.enabled = false   # the pages are what is looked at here (the films: test_eft_end_film)
	var ib := get_node("/root/InputBindings")
	var ih := get_node("/root/InputHelper")
	ib.path = TEST_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.reset_all()

	# 1. Families from system names.
	var names := {"Xbox Series Controller": "xbox", "XInput Gamepad": "xbox", "PS4 Controller": "playstation", "Sony DualSense": "playstation",
		"Wireless Controller": "playstation", "Nintendo Switch Pro Controller": "nintendo", "Joy-Con (L)": "nintendo", "8BitDo SN30": "generic", "": "generic"}
	var wrong := []
	for n in names:
		if InputLabels.family_for_name(n) != names[n]:
			wrong.append("%s -> %s" % [n, InputLabels.family_for_name(n)])
	check(wrong.is_empty(), "pads told apart by their system names: Xbox, PlayStation (DualShock/DualSense/'Wireless Controller'), Nintendo, else generic %s" % [wrong])

	# 2. Names by family; hints follow the device; the Controls option fixes a family.
	var jump := [InputLabels.pad(&"jump", "xbox"), InputLabels.pad(&"jump", "playstation"), InputLabels.pad(&"jump", "nintendo")]
	var fire := [InputLabels.pad(&"action_primary", "xbox"), InputLabels.pad(&"action_primary", "playstation"), InputLabels.pad(&"action_primary", "nintendo")]
	ih.device = "keyboard"
	var kb_hint := InputLabels.hint([[&"jump", "jump"]])
	ih.device = "playstation"
	ih.device_index = 0
	ib.button_prompts = "playstation"
	var ps_hint := InputLabels.hint([[&"jump", "jump"]])
	ib.save()
	ib.reset_all()
	var after_reset : String = ib.button_prompts
	ib.load_file()
	var loaded : String = ib.button_prompts
	check(jump == ["A", "Cross", "B"] and fire == ["RT", "R2", "ZR"] and kb_hint == "Space jump" and ps_hint == "Cross jump"
			and after_reset == "auto" and loaded == "playstation" and InputLabels.pad_family() == "playstation",
		"jump is %s, fire %s (Xbox / PlayStation / Nintendo); the hint '%s' with the keyboard, '%s' with a PlayStation pad; Button prompts saved, reset to auto, loaded" % [jump, fire, kb_hint, ps_hint])

	# 3. Glyph sheets: one per family, every bound frame drawn; icons switch with the family.
	var frames_used := {}
	for a in InputMap.get_actions():
		for e in InputMap.action_get_events(a):
			var f := InputLabels.glyph_frame(e)
			if f >= 0:
				frames_used[f] = true
	var empty := []
	for fam in InputLabels.GLYPH_SHEETS:
		var img := (load(InputLabels.GLYPH_SHEETS[fam]) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		var cw := img.get_width() / 10
		for f in frames_used:
			var r := img.get_region(Rect2i((f % 10) * cw, (f / 10) * cw, cw, cw))
			var opaque := 0
			for y in range(0, cw, 4):
				for x in range(0, cw, 4):
					if r.get_pixel(x, y).a > 0.5:
						opaque += 1
			if opaque < 20:
				empty.append("%s:%d" % [fam, f])
	var icon := (load("res://framework/input/DynamicInputIcon.tscn") as PackedScene).instantiate() as Sprite2D
	icon.set("action_name", "jump")
	get_tree().root.add_child(icon)
	await frames(2)
	var sheets := []
	for fam in ["playstation", "xbox", "nintendo", "generic"]:
		ib.button_prompts = fam
		ib.options_changed.emit()
		icon.call("update_device", fam, 0)
		sheets.append(icon.texture.resource_path.get_file() + "#%d" % icon.frame)
	icon.set("action_name", "action_primary")
	ib.button_prompts = "xbox"
	icon.call("update_input_icon")
	var trigger_frame := icon.frame
	icon.queue_free()
	check(empty.is_empty() and sheets == ["PadGlyphs_playstation.png#0", "PadGlyphs_xbox.png#0", "PadGlyphs_nintendo.png#0", "PadGlyphs_generic.png#0"] and trigger_frame == 18,
		"glyph sheets: frames %s drawn in all 4 %s; the jump prompt icon %s; fire on the right trigger (frame %d)" % [frames_used.keys(), empty, sheets, trigger_frame])

	# 4. The screens, by gamepad alone.
	ib.button_prompts = "auto"
	ib.reset_all()
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	ih.device = "xbox"
	ih.device_index = 0
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth

	# Inventory: open with its pad button; focus on a slot; the d-pad moves; B closes.
	var hud = p.get_node(p.player_hud)
	var iface = hud.inventory_interface
	var screen := iface.get_node("EFTInventoryScreen") as EFTInventoryScreen
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bandage", 2))
	await tap("inventory")
	await frames(3)
	var inv_open : bool = iface.is_inventory_open
	var inv_focus := _focused_in(iface)
	var f0 := _focus()
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	var inv_moved := _focus() != f0 and _focused_in(iface)
	screen._refresh_hints()
	var inv_hint : String = screen.hint_label.text
	await tap("inventory")
	await frames(3)
	check(inv_open and inv_focus and inv_moved and inv_hint.begins_with("(B) pick up") and inv_hint.contains("(A) use") and inv_hint.contains("(Y) drop") and !iface.is_inventory_open,
		"inventory: focus on the first slot, the d-pad moves it, Xbox hints ('%s'), closed with its button [open %s focus %s moved %s closed %s]" % [inv_hint.get_slice("\n", 0), inv_open, inv_focus, inv_moved, !iface.is_inventory_open])

	# The workbench: focus on a recipe or Close; the d-pad; B closes.
	var wb := xs.safehouse.workbench
	wb.interact(pic)
	await frames(4)
	var m = wb.menu
	var wb_focus := _focused_in(m)
	var wf0 := _focus()
	await _pad(JOY_BUTTON_DPAD_UP)
	var wb_moved := _focus() != wf0 and _focused_in(m)
	await _pad(JOY_BUTTON_B)
	check(wb_focus and wb_moved and !m.is_open and !p.is_showing_ui,
		"workbench: opens focused on '%s', the d-pad moves (%s), B closes" % [wf0.get("text") if wf0 else "-", wb_moved])

	# The sleep menu: focused; the d-pad moves; A presses (Close is focused first: it closes).
	var bed := xs.safehouse.bed
	bed.interact_alt(pic)
	await frames(4)
	var sm = bed.menu
	var s_focus := _focused_in(sm)
	var sf0 := _focus()
	await _pad(JOY_BUTTON_DPAD_UP)
	var s_moved := _focus() != sf0 and _focused_in(sm)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	var back_on_close := _focus() == sf0
	await _pad(JOY_BUTTON_A)
	await frames(3)
	check(s_focus and s_moved and back_on_close and !sm.visible and !p.is_showing_ui,
		"sleep menu: focused on '%s', the d-pad moves up and back, A presses it and the menu closes" % [sf0.get("text") if sf0 else "-"])

	# The travel and dialogue box: a travel offer; focus on the first choice; the d-pad; A chooses.
	var exits := get_tree().current_scene.find_children("*", "TravelExit", true, false)
	var exit : TravelExit = null
	for e in exits:
		if e.destination_exists():
			exit = e
			break
	if exit:
		exit.required_flag = ""   # Act 1 keeps Taipei's exits shut; the box is what is tested here
		Travel.offer(exit)
	var box_up := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)
	await frames(2)
	var box := DialogueBox.current(get_tree())
	var d_focus := box != null and _focused_in(box)
	var df0 := _focus()
	var n_choices : int = box.choice_texts().size() if box else 0
	if n_choices > 1:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	var d_moved := n_choices <= 1 or (_focus() != df0 and _focused_in(box))
	# Leave on the last choice ("Stay"/"Not now"), pressed with A.
	for k in n_choices:
		await _pad(JOY_BUTTON_DPAD_DOWN)
	var last_text : String = String(_focus().get("text")) if _focus() else ""
	await _pad(JOY_BUTTON_A)
	await frames(6)
	var still_here := get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion"
	var closed := DialogueBox.current(get_tree()) == null
	check(exit != null and box_up and d_focus and d_moved and closed and still_here,
		"travel box at %s: %d choices, focus on the first, the d-pad moves, A on the last ('%s') closes it" % [exit.name if exit else "-", n_choices, last_text])
	Travel.current = null

	# The options menu: focus on a tab control; LB / RB change tabs; the d-pad moves.
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await frames(5)
	var tc := menu as TabContainer
	menu.show()
	(menu.nodes_to_focus[tc.current_tab] as Control).grab_focus()   # as the pause menu does when it opens Options
	await frames(2)
	var o_focus := _focused_in(menu)
	var t0 := tc.current_tab if tc else -1
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	var t1 := tc.current_tab if tc else -1
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	var t2 := tc.current_tab if tc else -1
	var of0 := _focus()
	await _pad(JOY_BUTTON_DPAD_DOWN)
	var o_moved := _focus() != of0 and _focused_in(menu)
	var prompt_opt := menu.find_child("ButtonPrompts", true, false) as OptionButton
	check(o_focus and tc != null and t1 != t0 and t2 == t0 and o_moved and prompt_opt != null and prompt_opt.item_count == 5,
		"options: focused, RB / LB change tabs (%d -> %d -> %d), the d-pad moves; Controls has 'Button prompts' (5 choices)" % [t0, t1, t2])
	menu.queue_free()
	await frames(3)

	# The end card: Next is focused; A turns the page.
	var card := EndCard.show_for(get_tree(), &"boat")
	await seconds(3.0)
	var c_focus := _focused_in(card)
	var page0 := card.page
	await _pad(JOY_BUTTON_A)
	var page1 := card.page
	check(c_focus and page0 == 0 and page1 == 1, "end card: 'Next' focused, A turns the page (%d -> %d)" % [page0, page1])
	card.close()
	await frames(5)

	ih.device = "keyboard"
	ih.device_index = -1
	ib.reset_all()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	ib.path = ib.PATH
