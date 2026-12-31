class_name CraftingMenu
extends CanvasLayer
## The workbench's crafting screen (WP-045): every recipe with what it needs and what is missing
## (inventory + safehouse storage); Craft works for the recipe's time (progress bar), then the item is
## made. Movement is paused while it is open; Escape or Close leaves (and cancels work in progress).

var bench : Workbench
var pic
var player : Node
var is_open := false
var working : RecipeDefinition
var _total := 1.0              # this craft's working time (the recipe's, shortened by the crafting skill)
var _left := 0.0
var _list : VBoxContainer
var _info : Label
var _bar : ProgressBar


func _init() -> void:
	layer = 8
	visible = false


var _close_b : Button


func _ready() -> void:
	UILook.dim(self)
	var pg := UILook.page("Workbench", 760.0, "What you carry and what is stored here")
	var panel : PanelContainer = pg[0]
	UILook.centred(self, panel)
	var col : VBoxContainer = pg[1]
	var sc := UILook.scroll(470.0)
	col.add_child(sc[0])
	_list = sc[1]
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size.x = 700
	col.add_child(_info)
	_bar = ProgressBar.new()
	_bar.visible = false
	_bar.custom_minimum_size.y = 18
	col.add_child(_bar)
	var close_b := Button.new()
	close_b.text = "Close"
	close_b.name = "Close"
	close_b.pressed.connect(close)
	col.add_child(UILook.foot([close_b]))
	_close_b = close_b


## Gamepad (WP-098 stage 3): focus on the first recipe that can be made, else Close, so the d-pad and A work.
func focus_first() -> void:
	if !is_open:
		return
	for row in _list.get_children():
		var b := row.get_node_or_null(^"Craft") as Button
		if b and !b.disabled and !b.is_queued_for_deletion():
			b.grab_focus()
			return
	_close_b.grab_focus()


func _player_inv() -> InventoryPD:
	return player.get("inventory_data") as InventoryPD if player else null


func open(p_pic) -> void:
	pic = p_pic
	player = pic.get_parent() if pic else null
	is_open = true
	visible = true
	refresh()
	if player:
		player.set("is_showing_ui", true)
		if player.has_method("_on_pause_movement"):
			player._on_pause_movement()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	focus_first.call_deferred()


func close() -> void:
	if !is_open:
		return
	working = null
	_bar.visible = false
	is_open = false
	visible = false
	if player:
		player.set("is_showing_ui", false)
		if player.has_method("_on_resume_movement"):
			player._on_resume_movement()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## One row per recipe: "Craft <title>" (disabled when something is missing) and its needs.
func refresh() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var sources : Array = [_player_inv()] + bench.storage_inventories()
	for r in Crafting.recipes():
		var row := HBoxContainer.new()
		row.name = "Recipe_" + String(r.id)
		UILook.carded(row, 74.0)
		var miss := Crafting.missing(r, sources)
		row.add_child(UILook.gap(2))
		var pic_ := UILook.picture(UILook.item_icon(r.output), 48)
		pic_.modulate.a = 1.0 if miss.is_empty() else 0.55
		row.add_child(pic_)
		var what := VBoxContainer.new()
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		what.alignment = BoxContainer.ALIGNMENT_CENTER
		what.add_theme_constant_override("separation", 4)
		var title := Label.new()
		title.theme_type_variation = &"HUDLabel"
		title.text = r.title + (" x%d" % r.output_count if r.output_count > 1 else "")
		title.add_theme_font_size_override("font_size", 20)
		what.add_child(title)
		var need := HFlowContainer.new()
		need.name = "Needs"
		need.tooltip_text = needs_text(r, miss)
		need.add_theme_constant_override("h_separation", 6)
		for id in r.inputs:
			var n := int(r.inputs[id])
			need.add_child(UILook.tag("%d/%d %s" % [n - int(miss.get(id, 0)), n, _name(id)], !miss.has(id), UILook.item_icon(id)))
		for t in r.tools:
			need.add_child(UILook.tag("%s (kept)" % _name(t), !miss.has(t), UILook.item_icon(t)))
		what.add_child(need)
		row.add_child(what)
		var b := UILook.act("Craft")
		b.name = "Craft"
		b.disabled = !miss.is_empty() or working != null
		b.pressed.connect(start.bind(r))
		row.add_child(b)
		row.add_child(UILook.gap(2))
		_list.add_child(row)
	var owner_now := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if is_open and (owner_now == null or owner_now.is_queued_for_deletion() or !is_ancestor_of(owner_now)):
		focus_first.call_deferred()


static func needs_text(r: RecipeDefinition, miss: Dictionary) -> String:
	var parts := []
	for id in r.inputs:
		parts.append("%d %s%s" % [int(r.inputs[id]), _name(id), "" if !miss.has(id) else " (missing %d)" % int(miss[id])])
	for t in r.tools:
		parts.append("tool: %s%s" % [_name(t), " (missing)" if miss.has(t) else ""])
	return ", ".join(parts)


static func _name(id: StringName) -> String:
	var it := ItemDatabase.get_item(id)
	return it.name if it else String(id)


func start(r: RecipeDefinition) -> void:
	working = r
	_left = r.seconds * Skills.time_factor(&"crafting") * Household.craft_factor()   # WP-090; WP-054: a crafter
	_total = _left
	_bar.visible = true
	_bar.value = 0.0
	_info.text = "Working on %s…" % r.title
	refresh()


func _process(delta: float) -> void:
	if working == null:
		return
	_left -= delta
	_bar.value = 100.0 * (1.0 - _left / maxf(_total, 0.01))
	if _left <= 0.0:
		var r := working
		working = null
		_bar.visible = false
		var ok := bench.craft(r, _player_inv())
		_info.text = ("Made: %s." % r.title) if ok else "Could not finish: something is missing."
		refresh()


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
