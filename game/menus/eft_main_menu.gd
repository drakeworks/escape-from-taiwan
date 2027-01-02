class_name EFTMainMenu
extends Control
## Escape from Taiwan main menu: the framework main menu (instanced as "MainMenu") with game titles.
## Entries: Continue, New Game (save slots -> the prologue), Options, Credits (WP-100), Quit; small at the foot the test menu, which holds what is for the makers
## (free roam, the Taipei 101 showcase, the framework's demo: WP-254, D-321). See documentation/work_packages/WP-001.md.

const COLUMN := Vector2(76, 26)      # where the title's one column begins
## The command-line switch for a build's smoke run (tools/build/build.py): godot -- --smoke-test
const SMOKE_ARG := "--smoke-test"


func _ready() -> void:
	DevTools.at_title()   # WP-233: what the test menu switched on, and its own save slots
	# WP-149 (D-215): the backdrop, behind the menu.
	var bd := MenuBackdrop.new()
	add_child(bd)
	move_child(bd, 0)
	# Back at the menu: story mode unless free roam is chosen in the test menu (D-024).
	GameMode.set_mode(GameMode.Mode.STORY)
	var slots := find_child("MainMenu_SaveSlotManager", true, false)
	if slots and slots.has_signal("visibility_changed"):
		slots.visibility_changed.connect(func(): if slots.visible: GameMode.set_mode(GameMode.Mode.STORY))
		slots.before_new_game = ask_how_hard
	_lay_out()
	# At a large GUI scale the buttons ran off the bottom of the screen (WP-193): the column scales to fit.
	UIFit.keep(find_child("ContentMain", true, false) as Control)
	if OS.get_cmdline_user_args().has(SMOKE_ARG):
		SmokeTest.run.call_deferred(get_tree())
	_add_credits.call_deferred()   # after the framework menu's own extra entries
	_add_continue()
	_music()


## WP-230: the title as a lit exit sign, one column of plain entries under it, the version in the corner, what is for trying things out small at the foot.
func _lay_out() -> void:
	var col := find_child("ContentMain", true, false) as VBoxContainer
	var title := find_child("TitleLabel", true, false) as Label
	var small := find_child("TitleLabel2", true, false) as Label
	var list := col.get_node(^"GameMenu/VBoxContainer") as VBoxContainer
	col.position = COLUMN
	col.grow_horizontal = Control.GROW_DIRECTION_END
	col.grow_vertical = Control.GROW_DIRECTION_END
	col.size.x = TitleSign.SIZE.x
	col.add_theme_constant_override("separation", 6)
	var sign_ := TitleSign.new()
	col.add_child(sign_)
	col.move_child(sign_, 0)
	# The options page needs the sign's room (WP-254): over it stands what it is.
	title.text = "Options"
	title.theme = load("res://framework/ui/theme/Cogito_Theme_A.tres")
	title.theme_type_variation = &"Title"
	title.add_theme_font_size_override(&"font_size", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.hide()
	var options := col.get_node(^"OptionsTabMenu") as Control
	# The column as large as what it shows now, and where it belongs. By itself it keeps the largest size it ever had (the page's text is very high for a moment,
	# until it knows its width) and is shrunk for that: the page came out at less than half its size when it was opened for the first time.
	var settle := func() -> void:
		col.scale = Vector2.ONE
		col.position = COLUMN
		col.reset_size()
		UIFit.fit_box(col)
	options.visibility_changed.connect(func() -> void:
		title.visible = options.visible
		sign_.visible = !options.visible
		settle.call_deferred())
	col.minimum_size_changed.connect(func() -> void: settle.call_deferred())
	small.reparent(self)
	small.text = "v" + version()
	small.theme = load("res://framework/ui/theme/Cogito_Theme_A.tres")
	small.theme_type_variation = &"Muted"
	small.remove_theme_font_size_override("font_size")
	small.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 18)
	for side in ["top", "bottom"]:
		(col.get_node(^"GameMenu") as MarginContainer).add_theme_constant_override("margin_" + side, 6)
	list.custom_minimum_size.x = 600
	list.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	list.add_theme_constant_override("separation", 4)
	(list.get_node(^"Separator_PanelContainer2") as Control).custom_minimum_size.y = 4
	var foot := HBoxContainer.new()
	foot.name = "Foot"
	for b in list.get_children():
		if !(b is Button) or b is CogitoSaveSlotButton:
			continue
		if String(b.name).begins_with("Extra_"):
			_entry(b, &"SmallEntry")
			b.reparent(foot)
		else:
			_entry(b, &"MenuEntry")
	if DevTools.enabled:           # WP-233
		var t := Button.new()
		t.name = "TestMenuButton"
		t.text = "Test menu"
		_entry(t, &"SmallEntry")
		t.pressed.connect(func() -> void: DevTools.open_menu())
		foot.add_child(t)
	list.add_child(foot)


## Makes [param b] an entry of the list: words to the left, nothing round them until it is chosen.
static func _entry(b: Button, kind := &"MenuEntry") -> void:
	b.theme_type_variation = kind
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.remove_theme_font_size_override("font_size")
	b.custom_minimum_size = Vector2.ZERO
	if b is CogitoUiButton:   # it took the boxes of its old look when it was made
		for k in ["normal", "hover", "focus", "pressed"]:
			b.remove_theme_stylebox_override(k)
		b._take_boxes()


## WP-247 (D-314): a new game asks how hard it should be; Escape goes back to the slots. [param begin] starts it.
func ask_how_hard(begin: Callable) -> void:
	AskPanel.ask(self, "How hard should it be?", "You can change it at any time: Options, Accessibility.", AccessibilityPanel.DIFFICULTY_NAMES + ["Back"], func(i: int):
		if i < Accessibility.DIFFICULTIES.size():
			Accessibility.set_option("difficulty", Accessibility.DIFFICULTIES[i])
			begin.call(), maxi(Accessibility.DIFFICULTIES.find(Accessibility.difficulty), 0))


## WP-206: a low, uneasy track under the menu (the Music slider sets it); it comes up slowly.
func _music() -> void:
	var stream := MusicDirector._loop("menu")
	if stream == null or !MusicDirector.enabled:
		return
	var p := AudioStreamPlayer.new()
	p.name = "MenuMusic"
	p.bus = &"Music"
	p.stream = stream
	p.volume_db = -40.0
	add_child(p)
	p.play()
	create_tween().tween_property(p, "volume_db", -3.0, 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## WP-207: "Continue", first in the list, when there is a game to go on with (EFTSave.newest: a slot or the autosave).
func _add_continue() -> void:
	var go := EFTSave.newest()
	var first := find_child("SaveSlot_A", true, false) as Control
	if go.is_empty() or first == null or first.get_parent().has_node(^"ContinueButton"):
		return
	var st := go.state as CogitoPlayerState
	var b := Button.new()
	b.name = "ContinueButton"
	var line := String((st.extension_data.get(EFTSave.SAVE_KEY, {}) as Dictionary).get("line", ""))
	b.text = "Continue" + (": " + line if line != "" else "")
	b.tooltip_text = "Saved " + CogitoSaveSlotButton.when(st.player_state_savetime) + (" on the way (autosave)" if go.slot == EFTSave.autosave_slot else "")
	_entry(b)
	first.get_parent().add_child(b)
	first.get_parent().move_child(b, first.get_index())
	b.pressed.connect(func():
		if !CogitoSceneManager.is_loading:
			CogitoSaveSlotButton.load_slot(get_tree(), go.slot, go.active))
	b.grab_focus.call_deferred()


## The game's version (WP-099): application/config/version.
static func version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "0.0.0"))


## True in an exported build (a template), false in the editor and headless runs of the project.
static func is_export() -> bool:
	return OS.has_feature("template")


## WP-100 (D-169): "Credits", above Quit.
func _add_credits() -> void:
	var quit := find_child("QuitButton", true, false) as Button
	if quit == null or quit.get_parent().has_node(^"CreditsButton"):
		return
	var b := Button.new()
	if quit.get_script():
		b.set_script(quit.get_script())   # the menu's own button (focus sounds), like Options and Quit
	b.name = "CreditsButton"
	b.text = "Credits"
	quit.get_parent().add_child(b)
	_entry(b)
	quit.get_parent().move_child(b, quit.get_index())
	b.pressed.connect(open_credits)


func open_credits() -> CreditsScreen:
	var s := CreditsScreen.open(self)
	var b := find_child("CreditsButton", true, false) as Button
	s.closed.connect(func(): if is_instance_valid(b): b.grab_focus.call_deferred())
	return s
