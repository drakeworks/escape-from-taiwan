class_name Vitals
extends Node
## WP-248 (D-315, KI-123): what stands at the lower left, and nothing in the middle: the four quick slots at the bottom, over them the power (when he has
## one), his breath and health, and upwards from there hunger, thirst, rest and serum, each only when it has changed or runs low
## ([member CogitoAttribute.hud_when]). Until 0277 six bars stood in the lower middle, over the lower half of whoever he fought.
## A child of the player's HUD. [method corner]: the place it takes, for whoever has to keep clear of it (subtitles, the objective's marker).

const GROUP := &"vitals"
const EDGE := 5.0
const GAP := 6.0
## From the top; what comes and goes stands highest. Breath keeps its place ([constant CogitoAttribute.HudWhen.NOT_FULL]).
const ORDER := ["serum", "fatigue", "thirst", "hunger", "stamina", "health"]
## The most messages at a time, at the upper left; they never reach down to the bars: the oldest makes room.
const MESSAGES := 4

var hud : InventoryPlayerHud
var panel : PanelContainer
var power : Control


func _ready() -> void:
	add_to_group(GROUP)
	process_priority = 10
	hud = get_parent() as InventoryPlayerHud
	if hud == null:
		return
	if !hud.is_node_ready():
		await hud.ready
	panel = hud.ui_attribute_panel as PanelContainer
	panel.reparent(hud, false)
	hud.move_child(panel, hud.get_node(^"InventoryInterface").get_index())
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.clip_contents = false
	panel.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	hud.ui_attribute_area.add_theme_constant_override(&"separation", 2)
	var rows := hud.ui_attribute_area.get_children()
	for name_ : String in ORDER:
		for r in rows:
			if r.assigned_player_attribute and r.assigned_player_attribute.attribute_name == name_:
				r.move_to_front()
				_dress(r)
	_arrange()


## Each bar on a ground of its own: one that is not there leaves no empty box.
func _dress(row: Control) -> void:
	var ground := Panel.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(UILook.NIGHT, 0.5)
	box.set_corner_radius_all(3)
	ground.add_theme_stylebox_override(&"panel", box)
	ground.show_behind_parent = true
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.add_child(ground)
	row.move_child(ground, 0)


func _process(_delta: float) -> void:
	if panel and is_instance_valid(panel) and panel.is_inside_tree():
		_arrange()
		if panel.visible:
			_hold_messages()


func _arrange() -> void:
	if is_instance_valid(hud.wieldable_hud):      # he drives: what he holds is put away (KI-137)
		hud.wieldable_hud.modulate.a = 0.0 if hud.player and hud.player.has_meta(&"in_vehicle") else 1.0
	var whole := hud.get_viewport_rect().size
	var low := whole.y - EDGE
	var strip := hud.inventory_interface.hot_bar_inventory as Control
	if strip:
		low = strip.get_global_rect().position.y - GAP
	if power == null and hud.player:
		power = hud.player.find_child("PowerPanel", true, false) as Control
	if power and power.visible:
		power.position = Vector2(EDGE + 3.0, low - power.size.y)
		low -= power.size.y + GAP
	var size := panel.get_combined_minimum_size()
	if panel.size != size:
		panel.size = size
	panel.position = Vector2(EDGE, low - size.y)


func _hold_messages() -> void:
	var there := hud.hint_area.get_children().filter(func(h): return !h.is_queued_for_deletion() and !h.leaving)
	var gap := hud.hint_area.get_theme_constant(&"separation")
	var top := panel.position.y
	for r in hud.ui_attribute_area.get_children():
		if r.visible and r.modulate.a > 0.0:
			top = panel.position.y + r.position.y
			break
	var high := hud.hint_area.position.y
	for h in there:
		high += h.get_combined_minimum_size().y + gap
	while there.size() > MESSAGES or (there.size() > 1 and high > top):
		var first = there.pop_front()
		high -= first.get_combined_minimum_size().y + gap
		first.leave(0.2)


## The rows that are to be seen now.
func shown() -> Array[String]:
	var out : Array[String] = []
	for r in hud.ui_attribute_area.get_children():
		if r.is_visible_in_tree() and r.modulate.a > 0.01:
			out.append(r.assigned_player_attribute.attribute_name)
	return out


## The place taken at the lower left, on the screen. Empty while a screen covers the view.
static func corner(tree: SceneTree) -> Rect2:
	var v := tree.get_first_node_in_group(GROUP) as Vitals
	if v == null or v.panel == null or !is_instance_valid(v.panel) or !v.panel.is_visible_in_tree():
		return Rect2()
	var r := (v.hud.inventory_interface.hot_bar_inventory as Control).get_global_rect()
	for row in v.hud.ui_attribute_area.get_children():
		if row.is_visible_in_tree() and row.modulate.a > 0.01:
			r = r.merge((row as Control).get_global_rect())
	if v.power and v.power.is_visible_in_tree():
		r = r.merge(Rect2(v.power.global_position, Vector2(PowerPanel.RING * 2.0, v.power.size.y)))
	return r


## The place what he holds takes at the lower right; with empty hands nothing, at the window's corner.
static func hand(tree: SceneTree) -> Rect2:
	var v := tree.get_first_node_in_group(GROUP) as Vitals
	var none := Rect2(tree.root.get_visible_rect().size, Vector2.ZERO)
	if v == null or v.hud == null or !is_instance_valid(v.hud.wieldable_hud):
		return none
	var h := v.hud.wieldable_hud as Control
	return h.get_global_rect() if h.is_visible_in_tree() and h.modulate.a > 0.0 else none


## [param at], moved off everything that stands along the edges: the messages and the corner at the left, what he holds, a line being spoken, and
## [param also]. [param room]: what is drawn there, round it.
static func clear_of(tree: SceneTree, at: Vector2, room: Rect2, also := Rect2()) -> Vector2:
	var whole := tree.root.get_visible_rect().size
	var subs := Subtitles.find(tree)
	for r : Rect2 in [messages(tree), also, corner(tree), hand(tree), subs.panel.get_global_rect() if subs and subs.panel.is_visible_in_tree() else Rect2()]:
		if !r.has_area():
			continue
		var full := Rect2(r.position - room.end, r.size + room.size)
		if !full.has_point(at):
			continue
		var high := r.end.y < whole.y * 0.5
		var past := full.end.y - at.y if high else at.y - full.position.y
		if full.position.x < 0.0 and full.end.x - at.x < past:      # at the left edge, and the nearer way out is past it
			at.x = full.end.x
		else:
			at.y = full.end.y if high else full.position.y
	return at


## The place the messages take at the upper left.
static func messages(tree: SceneTree) -> Rect2:
	var v := tree.get_first_node_in_group(GROUP) as Vitals
	var r := Rect2()
	if v and v.hud and v.panel and v.panel.is_visible_in_tree():
		for m in v.hud.hint_area.get_children():
			if m.visible and !m.leaving:
				var box := (m.get_node(^"HBoxContainer") as Control).get_global_rect()
				r = r.merge(box) if r.has_area() else box
	return r
