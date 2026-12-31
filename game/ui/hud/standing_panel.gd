extends CanvasLayer
class_name StandingPanel
## The Standing screen (WP-055, D-141): the player's standing with each faction met so far, opened with the
## "journal" action (J; J again turns to the Routes page, WP-088, again to the Journal page of notes, phones and the radio, WP-070, and once more closes), in two columns at the top centre. For each: the name, the leader, the tier and
## a bar from -100 to 100, and what they want and offer. It does not pause the game. Rebuilt when it opens and whenever a standing changes.

const TIER_COLORS := [Color(0.95, 0.35, 0.3), Color(0.95, 0.7, 0.35), Color(0.85, 0.85, 0.85), Color(0.55, 0.85, 0.55), Color(0.45, 0.8, 1.0)]

var _panel : PanelContainer
var _list : GridContainer
var skills_label : Label     # WP-090
var _skills : GridContainer
var _margin : MarginContainer
var _tracker_was := true
var factions : Node


func _ready() -> void:
	add_to_group(&"eft_overlay_page")   # the menu key closes an open page before it pauses (player_controller)
	layer = 6
	factions = get_node_or_null(^"/root/Factions")
	_build()
	_panel.visible = false
	_add_pause_button.call_deferred()
	if factions:
		factions.standing_changed.connect(func(_i, _o, _n, _r): if _panel.visible: refresh())


func _build() -> void:
	var pg := UILook.journal_page(self, 0)
	_margin = pg[0]
	_panel = pg[1]
	var v : VBoxContainer = pg[2]
	_list = GridContainer.new()
	_list.columns = 2
	_list.add_theme_constant_override("h_separation", 14)
	_list.add_theme_constant_override("v_separation", 10)
	v.add_child(_list)
	# WP-090: Zhen's skills, under the factions.
	v.add_child(UILook.heading("Skills"))
	_skills = GridContainer.new()
	_skills.columns = 3
	_skills.add_theme_constant_override("h_separation", 14)
	_skills.add_theme_constant_override("v_separation", 8)
	v.add_child(_skills)
	skills_label = Label.new()   # the same in words, for what reads the page (tests)
	skills_label.visible = false
	v.add_child(skills_label)


func is_open() -> bool:
	return _panel.visible


func close() -> void:
	if _panel.visible:
		_show(false)


func toggle() -> void:
	_show(!_panel.visible)


## Opens or closes the page; the mission panel steps aside, as for the other two.
func _show(on: bool) -> void:
	_panel.visible = on
	var t := get_parent().get_node_or_null(^"MissionTracker") as CanvasLayer if get_parent() else null
	if t:
		if on:
			_tracker_was = t.visible
		t.visible = false if on else _tracker_was
	if on:
		refresh()


## Rebuilds the rows from the Factions state.
func refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	var shown := 0
	if factions:
		for id in factions.ids():
			if !factions.is_known(id):
				continue
			_list.add_child(_row(id))
			shown += 1
	if shown == 0:
		var l := Label.new()
		l.text = "No one knows you yet."
		l.theme_type_variation = &"Muted"
		_list.add_child(l)
	var ls := Skills.lines()
	skills_label.text = "   ".join(ls.slice(0, 3)) + "\n" + "   ".join(ls.slice(3, 6))
	for c in _skills.get_children():
		_skills.remove_child(c)
		c.queue_free()
	for line : String in ls:
		_skills.add_child(_skill(line))


## "Melee 2 (13/40)" as a small card: the name, the level, how far to the next.
func _skill(line: String) -> Control:
	var words := line.split(" (")
	var name_ := words[0].get_slice(" ", 0) if words[0].count(" ") == 1 else words[0].substr(0, words[0].rfind(" "))
	var level := words[0].substr(words[0].rfind(" ") + 1)
	var part := words[1].trim_suffix(")").split("/") if words.size() > 1 else PackedStringArray(["1", "1"])
	var card := UILook.card()
	(card[0] as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 5)
	(card[1] as Control).add_child(v)
	var n := Label.new()
	n.text = name_
	v.add_child(n)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 6
	bar.max_value = maxf(float(part[1]) if part.size() > 1 else 1.0, 1.0)
	bar.value = float(part[0]) if part.size() > 1 else bar.max_value
	v.add_child(bar)
	var l := UILook.heading(level, 26)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	(card[1] as Control).add_child(l)
	return card[0]


## How many factions the screen lists (tests).
func rows() -> int:
	var n := 0
	for c in _list.get_children():
		if !c.is_queued_for_deletion() and c.has_meta(&"faction"):
			n += 1
	return n


func _row(id: StringName) -> Control:
	var def : FactionDefinition = factions.definition(id)
	var card := UILook.card()
	(card[0] as Control).set_meta(&"faction", id)
	(card[0] as Control).custom_minimum_size = Vector2(420, 0)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(card[1] as Control).add_child(v)
	var name := Label.new()
	name.text = def.display_name
	name.theme_type_variation = &"HUDLabel"
	name.add_theme_font_size_override("font_size", 20)
	v.add_child(name)
	var h := HBoxContainer.new()   # the bar, then the tier: the name alone fits the column
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var t : int = factions.tier(id)
	var bar := ProgressBar.new()
	bar.min_value = factions.MIN
	bar.max_value = factions.MAX
	bar.value = factions.standing(id)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(120, 8)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fill := StyleBoxFlat.new()
	fill.bg_color = TIER_COLORS[t]
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	h.add_child(bar)
	var tl := Label.new()
	tl.text = "%s (%+d)" % [factions.tier_name(t), factions.standing(id)]
	tl.theme_type_variation = &"HUDLabel"
	tl.add_theme_font_size_override("font_size", 17)
	tl.add_theme_color_override("font_color", TIER_COLORS[t])
	h.add_child(tl)
	var note := UILook.muted("Led by %s. %s" % [def.leader, def.note], true)
	note.custom_minimum_size = Vector2(380, 0)
	v.add_child(note)
	return card[0]


## WP-157 (KI-037): the journal's way in for a gamepad: a Journal button in the pause menu, under Resume. It
## closes the menu and turns the page as J does (Standing, Routes, the Journal, closed).
func _add_pause_button() -> void:
	var p := get_parent()
	var path = p.get("pause_menu") if p else null
	var pm := p.get_node_or_null(path) if path else null
	var resume := pm.find_child("ResumeGameButton", true, false) as Button if pm else null
	if resume == null or resume.get_parent().has_node(^"JournalButton"):
		return
	var b := Button.new()
	b.name = "JournalButton"
	b.text = "Journal"
	b.theme_type_variation = &"MenuEntry"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	resume.get_parent().add_child(b)
	resume.get_parent().move_child(b, resume.get_index() + 1)
	b.pressed.connect(func():
		pm.close_pause_menu()
		turn_page())


## Turns the journal's page: closed -> Standing -> Routes -> Journal -> closed (J, and the pause menu's button).
func turn_page() -> void:
	var routes := get_parent().get_node_or_null(^"RoutesPanel") if get_parent() else null
	var journal := get_parent().get_node_or_null(^"JournalPanel") if get_parent() else null   # WP-070
	if _panel.visible:
		_show(false)
		if routes:
			routes.open()
	elif routes and routes.is_open():
		routes.close()
		if journal:
			journal.open()
	elif journal and journal.is_open():
		journal.close()
	else:
		toggle()


## J cycles the journal's pages (WP-088, WP-070): closed -> Standing -> Routes (RoutesPanel, a sibling) -> Journal (JournalPanel, a sibling) -> closed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"journal"):
		turn_page()
		get_viewport().set_input_as_handled()
	elif _panel.visible and event.is_action_pressed(&"ui_cancel"):
		_panel.visible = false
		get_viewport().set_input_as_handled()
