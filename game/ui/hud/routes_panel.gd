extends CanvasLayer
class_name RoutesPanel
## The Routes page of the journal (WP-088, D-144): every way off the island the player knows, in three columns
## at the top centre (the mission panel steps aside while it is open: five routes would not fit beside it), beside the Standing page (StandingPanel: J opens Standing, J again Routes, J again closes).
## For each: the name, where it leaves from, what it needs (met or not; "at the departure" for the checks made
## when leaving), whether it is ready, chosen or taken, and for the route chosen what makes it hard.

const OK := UILook.LIT
const TODO := Color(0.88, 0.92, 0.90)
const LATER := UILook.MUTED

var _panel : PanelContainer
var _list : GridContainer
var routes : Node
var _tracker_was := true


func _ready() -> void:
	add_to_group(&"eft_overlay_page")   # the menu key closes an open page before it pauses (player_controller)
	layer = 6
	routes = get_node_or_null(^"/root/Routes")
	var pg := UILook.journal_page(self, 1)
	_panel = pg[1]
	var v : VBoxContainer = pg[2]
	_list = GridContainer.new()
	_list.columns = 3
	_list.add_theme_constant_override("h_separation", 10)
	_list.add_theme_constant_override("v_separation", 10)
	v.add_child(_list)
	_panel.visible = false


func is_open() -> bool:
	return _panel.visible


func open() -> void:
	_panel.visible = true
	var t := _tracker()
	if t:
		_tracker_was = t.visible
		t.visible = false
	refresh()


func close() -> void:
	if !_panel.visible:
		return
	_panel.visible = false
	var t := _tracker()
	if t:
		t.visible = _tracker_was


func _tracker() -> CanvasLayer:
	return get_parent().get_node_or_null(^"MissionTracker") as CanvasLayer if get_parent() else null


func refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	var shown := 0
	if routes:
		for id in routes.ids():
			if routes.is_known(id):
				_list.add_child(_row(id))
				shown += 1
	if shown == 0:
		var l := Label.new()
		l.text = "No way out yet."
		l.theme_type_variation = &"Muted"
		_list.add_child(l)


## How many routes the page lists (tests).
func rows() -> int:
	var n := 0
	for c in _list.get_children():
		if !c.is_queued_for_deletion() and c.has_meta(&"route"):
			n += 1
	return n


func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(252, 0)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _row(id: StringName) -> Control:
	var def : RouteDefinition = routes.definition(id)
	var card := UILook.card()
	(card[0] as Control).set_meta(&"route", id)
	(card[0] as Control).size_flags_vertical = Control.SIZE_FILL
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(252, 0)
	v.add_theme_constant_override("separation", 3)
	(card[1] as Control).add_child(v)
	var state := "Taken" if routes.departed == id else ("Chosen" if routes.committed == id else ("Ready" if routes.is_ready(id) else ""))
	var t := _label(def.title, 19, Color(1, 1, 1))
	t.theme_type_variation = &"HUDLabel"
	v.add_child(t)
	if state != "":
		var tag := UILook.tag(state, true)
		tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(tag)
	v.add_child(_label(def.from_text + (", %d seats" % def.seats if def.seats > 0 else ""), 15, LATER))
	for st in routes.status(id):
		var mark := "✓ " if st[1] else "• "
		v.add_child(_label(mark + st[0] + (" (at the departure)" if st[2] else ""), 16, OK if st[1] else TODO))
	if routes.committed == id:   # what makes it hard: only for the route chosen (five notes would not fit above the stats)
		v.add_child(_label(def.note, 15, LATER))
	return card[0]


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
