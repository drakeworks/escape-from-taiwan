extends CanvasLayer
class_name MissionTracker
## Mission HUD (WP-039): the tracked mission's title and objectives with progress at the right edge, and
## a world marker for the current objective (toggle with the "objective_marker" action, K). Updates from
## MissionManager signals; only the marker moves every frame.

const COLOR_DONE := Color(0.6, 0.85, 0.6, 0.8)
const COLOR_OPEN := Color(1, 1, 1, 1)
const COLOR_CURRENT := Color(1.0, 0.85, 0.35, 1)

@export var markers_enabled := true

## WP-213: a line under the objectives that counts something down (the hospital's power); "" shows none. In the last hour it is red.
static var clock_text := ""
static var clock_urgent := false
var _clock : Label

var mm : Node
var _panel : PanelContainer
var _title : Label
var _list : VBoxContainer
var _marker : Control
var _marker_label : Label
var _marker_target : Node3D


func _ready() -> void:
	layer = 4
	add_to_group(PlayerHudManager.LAYERS)
	mm = get_node_or_null(^"/root/MissionManager")
	_build()
	if mm:
		mm.missions_changed.connect(refresh)
		mm.player_changed.connect(func(_p): refresh())
	Accessibility.changed.connect(refresh)   # WP-098: the colour-vision palette
	# WP-157 (KI-037): the marker's on/off is the player's option (saved; Options > Controls has it too).
	var ib := get_node_or_null(^"/root/InputBindings")
	if ib:
		markers_enabled = ib.objective_marker
		ib.options_changed.connect(func(): markers_enabled = ib.objective_marker)
	refresh()


func _build() -> void:
	var margin := MarginContainer.new()
	_margin = margin
	margin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	margin.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UILook.NIGHT, 0.62)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 9
	sb.content_margin_bottom = 8
	sb.border_width_right = 4
	sb.border_color = UILook.LIT
	sb.set_corner_radius_all(2)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.custom_minimum_size = Vector2(300, 0)
	margin.add_child(_panel)
	var v := VBoxContainer.new()
	_panel.add_child(v)
	_title = Label.new()
	_title.theme_type_variation = &"HUDLabel"
	_title.add_theme_font_size_override("font_size", 21)
	_title.add_theme_color_override("font_color", _c(&"current", COLOR_CURRENT))
	v.add_child(_title)
	_list = VBoxContainer.new()
	v.add_child(_list)
	_clock = Label.new()
	_clock.add_theme_font_size_override("font_size", 18)
	_clock.visible = false
	v.add_child(_clock)
	_more = Label.new()   # WP-197: the others under way, chosen from in the journal
	_more.theme_type_variation = &"Muted"
	v.add_child(_more)
	_marker = Control.new()
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marker.draw.connect(_draw_marker)
	add_child(_marker)
	_marker_label = Label.new()
	_marker_label.add_theme_font_size_override("font_size", 18)
	_marker_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_marker_label.add_theme_constant_override("outline_size", 4)
	_marker.add_child(_marker_label)


## Rebuilds the panel from the MissionManager state.
## A colour from the player's colour-vision palette (WP-098, D-166), with this tracker's own alpha.
func _c(key: StringName, base: Color) -> Color:
	var c : Color = Accessibility.colour(key, base)
	c.a = base.a
	return c


func refresh() -> void:
	# A HUD taken out of the tree with its scene (a save loaded from inside a region) still hears the
	# MissionManager while the loaded state is applied (found at 0145).
	if _list == null or !is_inside_tree():
		return
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var id : StringName = mm.tracked if mm else &""
	_panel.visible = id != &""
	_marker_target = null
	if id == &"":
		return
	var def : MissionDefinition = mm.definition(id)
	_title.text = def.title
	var others : int = mm.active_missions().size() - 1
	_more.visible = others > 0
	_more.text = "+%d more in the journal" % others
	var cur : MissionObjective = mm.current_objective(id)
	var last : MissionObjective = null   # WP-210: of the steps behind him only the last one is shown (the journal has them all)
	if def.sequential:
		for o in def.objectives:
			if !o.optional and mm.is_objective_done(id, o.id):
				last = o
	for o in def.objectives:
		if def.sequential and !o.optional and o != cur and o != last:
			continue   # later steps stay hidden
		if def.sequential and o.optional and !mm.is_listed(id, o):
			continue
		var job : bool = def.sequential and o.optional and o.from_step != &""      # part of the step over it (WP-258)
		var done : bool = mm.is_objective_done(id, o.id)
		var goal := maxi(o.goal, 1) if o.kind == MissionObjective.Kind.MANUAL else 1
		var text := ("    " if job else "") + ("✓ " if done else "• ") + o.text
		if goal > 1:
			text += "  %d/%d" % [mm.progress(id, o.id), goal]
		if o.optional and !job:
			text += "  (optional)"
		var l := Label.new()
		l.text = text
		l.add_theme_font_size_override("font_size", 16)
		if text.length() > 58:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = 440.0
		l.add_theme_color_override("font_color", _c(&"done", COLOR_DONE) if done else (_c(&"current", COLOR_CURRENT) if o == cur else COLOR_OPEN))
		_list.add_child(l)
	var shown_ : MissionObjective = mm.marked_objective(id)
	if shown_:
		_marker_target = find_marker(shown_)


## The world node marking [param o] (ObjectiveArea / ObjectiveTarget by key, or the nearest safe zone).
func find_marker(o: MissionObjective) -> Node3D:
	var at := ObjectivePlaces.find(get_tree(), o.marker_key())
	if at:
		return at
	if o is ReturnToSafehouseObjective:
		var p : Node3D = mm.player() as Node3D
		var best : Node3D = null
		for z in get_tree().get_nodes_in_group(SafeZone.GROUP):
			if (o.zone_name == "" or z.zone_name == o.zone_name) and (best == null or (p and z.global_position.distance_to(p.global_position) < best.global_position.distance_to(p.global_position))):
				best = z
		return best
	return null


## Rows currently listed (tests).
func objective_lines() -> PackedStringArray:
	var out := PackedStringArray()
	for l in _list.get_children():
		out.append((l as Label).text)
	return out


func marker_visible() -> bool:
	return _marker.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"objective_marker"):
		markers_enabled = !markers_enabled
		var ib := get_node_or_null(^"/root/InputBindings")
		if ib:
			ib.objective_marker = markers_enabled
			ib.save()
			ib.options_changed.emit()
		get_viewport().set_input_as_handled()


var _since_look := 0.0
var _more : Label


## A story scene that wants the screen to itself puts a node in this group (WP-210: the burial at Tamsui).
const QUIET := &"quiet_scene"
var _margin : MarginContainer
var _top := 0.0
## The marker with its metres, round its middle.
const MARKER_ROOM := Rect2(-24, -12, 48, 50)


func _process(_delta: float) -> void:
	var quiet := get_tree().get_first_node_in_group(QUIET) != null
	if quiet == (_panel.modulate.a > 0.5):
		_panel.modulate.a = 0.0 if quiet else 1.0
	if _clock.text != clock_text or _clock.visible != (clock_text != ""):
		_clock.text = clock_text
		_clock.visible = clock_text != ""
		_clock.add_theme_color_override("font_color", _c(&"danger", Color(1.0, 0.42, 0.32)) if clock_urgent else Color(1.0, 0.80, 0.45))
	if quiet:
		_marker.hide()
		return
	# In the corner, or right under what ails him (WP-248: it always stood 140 px down, in the picture).
	var ail := get_tree().get_first_node_in_group(StatusEffectsHUD.GROUP) as StatusEffectsHUD
	var top := maxf(16.0, (ail.ends() if ail and ail.visible else 0.0) + 12.0)
	if !is_equal_approx(_top, top):
		_top = move_toward(_top, top, _delta * 500.0) if _top > 0.0 else top
		_margin.add_theme_constant_override("margin_top", roundi(_top))
	# Looked up again every second: what it marks can appear after the objective does (the story places people and
	# areas a moment later, after a load too), or go.
	_since_look += _delta
	if _since_look > 1.0 and mm and mm.tracked != &"":
		_since_look = 0.0
		var shown_ : MissionObjective = mm.marked_objective(mm.tracked)
		_marker_target = find_marker(shown_) if shown_ else null
	var cam := get_viewport().get_camera_3d()
	var show := markers_enabled and _panel.visible and is_instance_valid(_marker_target) and cam != null
	if show:
		var pos : Vector3 = _marker_target.marker_position() if _marker_target.has_method("marker_position") else _marker_target.global_position
		var vp := get_viewport().get_visible_rect().size
		var behind := cam.is_position_behind(pos)
		var sp := cam.unproject_position(pos)
		if behind:
			sp = vp - sp
			sp.y = vp.y - 40.0
		sp = sp.clamp(Vector2(24, 24), vp - Vector2(24, 38))
		sp = Vitals.clear_of(get_tree(), sp, MARKER_ROOM, _panel.get_global_rect())      # (WP-248: behind him it lay over the quick slots, or over what was being said)
		_marker.position = sp
		_marker_label.text = "%d m" % int(cam.global_position.distance_to(pos))
		_marker_label.position = Vector2(-_marker_label.size.x * 0.5, 14)
	_marker.visible = show
	_marker.queue_redraw()


func _draw_marker() -> void:
	var pts := PackedVector2Array([Vector2(0, -10), Vector2(8, 0), Vector2(0, 10), Vector2(-8, 0)])
	_marker.draw_colored_polygon(pts, _c(&"current", COLOR_CURRENT))
	_marker.draw_polyline(pts + PackedVector2Array([pts[0]]), Color.BLACK, 2.0)
