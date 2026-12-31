extends CanvasLayer
class_name JournalPanel
## The journal's third page (WP-070, D-189), after Standing and Routes (J: Standing, J: Routes, J: this page, J:
## closed): what Zhen has read and heard. On the left, by kind: the radio now (and what was heard before), notes
## and documents, phones, voice messages, the evidence (with how many of the four); on the right, the chosen
## entry in full. Opening it listens to the radio (RadioSchedule.listen) and adds what the story made known. The
## mouse is freed while it is open (the list works with the mouse, the arrow keys and the d-pad) and given back
## as it was. It does not pause the game.

var _panel : PanelContainer
var _list : ItemList
var _title : Label
var _text : Label
var _ids : Array = []          # per list row: [kind, id] ([&"", &""] for a heading)
var _mouse_before := Input.MOUSE_MODE_CAPTURED
var _tracker_was := true
var audio : RadioPlayback      # WP-094: the chosen entry, heard
var _fresh : Array = []        # segments heard for the first time on this opening
var _on_air : Array = []       # ids on air now
var _now : Array = []          # the segments on air when it opened


func _ready() -> void:
	add_to_group(&"eft_overlay_page")   # the menu key closes an open page before it pauses (player_controller)
	layer = 6
	audio = RadioPlayback.new()
	audio.name = "RadioAudio"
	add_child(audio)
	_build()
	_panel.visible = false


func _build() -> void:
	var pg := UILook.journal_page(self, 2)
	_margin = pg[0]
	_panel = pg[1]
	var v : VBoxContainer = pg[2]
	# A page's text changes its size after open (a note chosen): refit then too (WP-193: 113 px past the bottom).
	_margin.minimum_size_changed.connect(func() -> void: if _panel.visible: _fit.call_deferred())
	get_viewport().size_changed.connect(func() -> void: if _panel.visible: _fit.call_deferred())
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 18)
	v.add_child(h)
	_list = ItemList.new()
	_list.custom_minimum_size = Vector2(346, 440)
	_list.allow_search = false
	_list.item_selected.connect(_show)
	h.add_child(_list)
	var r := VBoxContainer.new()
	r.custom_minimum_size = Vector2(480, 0)
	r.add_theme_constant_override(&"separation", 8)
	h.add_child(r)
	_title = Label.new()
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.custom_minimum_size = Vector2(480, 0)
	_title.theme_type_variation = &"Heading"
	r.add_child(_title)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(480, 0)
	r.add_child(_text)


func is_open() -> bool:
	return _panel.visible


var _margin : MarginContainer


func _fit() -> void:
	# WP-186: at a large GUI scale it is laid out closer before anything is scaled down (a page longer than its list still is).
	for closer in [false, true]:
		_margin.scale = Vector2.ONE
		_margin.add_theme_constant_override(&"margin_top", 6 if closer else 56)
		_list.custom_minimum_size = Vector2(290, 330) if closer else Vector2(346, 440)
		_margin.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
		if UIFit.text_scale(_margin, UIFit.fit_box(_margin)) >= UIFit.wanted_text(_margin):
			break


func open() -> void:
	var tree := get_tree()
	Discoveries.refresh(tree)
	_now = RadioSchedule.on_air(tree, RadioSchedule.hour(tree))   # what is on air as it opens: heard, shown, played
	_fresh = RadioSchedule.listen(tree)
	refresh()
	_panel.visible = true
	_fit.call_deferred()   # WP-173: at a large GUI scale the journal is scaled to fit the screen
	var t := _tracker()
	if t:   # the mission panel steps aside, as for the Routes page
		_tracker_was = t.visible
		t.visible = false
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_list.grab_focus()


func close() -> void:
	if !_panel.visible:
		return
	_panel.visible = false
	_list.release_focus()
	audio.stop()
	var t := _tracker()
	if t:
		t.visible = _tracker_was
	Input.mouse_mode = _mouse_before


func _tracker() -> CanvasLayer:
	return get_parent().get_node_or_null(^"MissionTracker") as CanvasLayer if get_parent() else null


## Rebuilds the list; selects the radio now if something is on air, else the first entry.
func refresh() -> void:
	var tree := get_tree()
	_list.clear()
	_ids.clear()
	var now := _now
	_on_air = now.map(func(x): return x.id)
	var mm := get_node_or_null(^"/root/MissionManager")
	var active : Array = mm.active_missions() if mm else []
	if !active.is_empty():   # WP-197: what Zhen is about; choosing one puts it on the screen and the map
		_heading("Missions")
		for id in active:
			_row(("  ◆ " if id == mm.tracked else "  ◇ ") + String(mm.definition(id).title), &"mission", id)
	_heading("Radio, %s" % TimeSkip.clock_text(RadioSchedule.hour(tree)))
	if now.is_empty():
		_row("  Static on every frequency", &"radio_none", &"")
	for s in now:
		_row("  ▶ " + String(s.name), &"radio", s.id)
	for id in RadioSchedule.heard(tree):
		if !now.any(func(s): return s.id == id):
			_row("  " + String(RadioSchedule.segment(id).title), &"radio", id)
	for kind in Discoveries.KINDS:
		var ids := Discoveries.found(tree, kind)
		var name : String = Discoveries.KIND_NAMES[kind]
		if kind == &"evidence":
			name += " (%d of %d)" % [ids.size(), Broadcast.EVIDENCE.size()]
		_heading(name)
		if ids.is_empty():
			_row("  Nothing yet", &"none", &"")
		for id in ids:
			_row("  " + String(Discoveries.entry(id).title), kind, id)
	for i in _ids.size():
		if _ids[i][1] != &"" and _ids[i][0] != &"mission":
			_list.select(i)
			_show(i, true)
			return
	_title.text = ""
	_text.text = "Notes, phones and the radio Zhen finds are kept here."


func _heading(t: String) -> void:
	var i := _list.add_item(t)
	_list.set_item_selectable(i, false)
	_list.set_item_custom_fg_color(i, UILook.LIT)
	_ids.append([&"", &""])


func _row(t: String, kind: StringName, id: StringName) -> void:
	var i := _list.add_item(t)
	if id == &"":
		_list.set_item_selectable(i, false)
		_list.set_item_custom_fg_color(i, Color(0.50, 0.58, 0.57))
	_ids.append([kind, id])


## A mission: what it is about and its steps so far; from now on it is the one on the screen.
func _show_mission(row: int, id: StringName) -> void:
	var mm := get_node(^"/root/MissionManager")
	if mm.tracked != id:
		mm.track(id)
	for i in _ids.size():
		if _ids[i][0] == &"mission":
			_list.set_item_text(i, ("  ◆ " if i == row else "  ◇ ") + String(mm.definition(_ids[i][1]).title))
	var def : MissionDefinition = mm.definition(id)
	_title.text = def.title
	var lines := [def.description, ""]
	for o in def.objectives:
		var done : bool = mm.is_objective_done(id, o.id)
		if done or !def.sequential or o.optional or o == mm.current_objective(id):   # later steps stay hidden, as on the screen
			lines.append(("✓ " if done else "• ") + o.text)
	lines.append("")
	lines.append("Shown on the screen and the map.")
	_text.text = "\n".join(lines)


## Shows row [param i]; chosen by Zhen it is heard (a voiced entry, a radio segment); chosen on opening, only what
## is on air now plays (turning the radio on).
func _show(i: int, opening := false) -> void:
	if i < 0 or i >= _ids.size():
		return
	var kind : StringName = _ids[i][0]
	var id : StringName = _ids[i][1]
	if id == &"":
		return
	if kind == &"mission":
		_show_mission(i, id)
	elif kind == &"radio":
		var s := RadioSchedule.segment(id)
		_title.text = "%s: %s" % [s.name, s.title]
		_text.text = s.text
		if !opening or id in _on_air:
			audio.play_segment(s)
	else:
		var e := Discoveries.entry(id)
		_title.text = e.title
		_text.text = e.text
		if !opening:
			audio.play(String(e.get("voice", "")))


## The rows (tests): [[kind, id]] without the headings.
func entries() -> Array:
	return _ids.filter(func(x): return x[1] != &"")


func shown_title() -> String:
	return _title.text


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
