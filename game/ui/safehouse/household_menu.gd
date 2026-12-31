extends CanvasLayer
class_name HouseholdMenu
## WP-054 (D-196): the household board (the flat's whiteboard). A row per resident: their name, their role (a list to
## choose from) and what it does, and whether they have eaten; the food left in the flat. The mouse is freed while
## it is open; Escape or Close shuts it.

var household : Household
var _panel : PanelContainer
var _rows : VBoxContainer
var _food : Label
var _mouse_before := Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	layer = 7
	add_to_group(&"eft_overlay_page")   # the menu key closes it; the view does not turn behind it (WP-195)
	var pg := UILook.page("Household", 800.0, "Who does what")
	_panel = pg[0]
	UILook.centred(self, _panel)
	var v : VBoxContainer = pg[1]
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override(&"separation", 5)
	v.add_child(_rows)
	_food = UILook.muted("")
	v.add_child(_food)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(close_menu)
	v.add_child(UILook.foot([close]))
	_panel.visible = false


func is_open() -> bool:
	return _panel.visible


func open() -> void:
	refresh()
	_panel.visible = true
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var first := _rows.find_children("*", "OptionButton", true, false)
	if first.size() > 0:
		(first[0] as Control).grab_focus()


## For the player's menu key (eft_overlay_page).
func close() -> void:
	close_menu()


func close_menu() -> void:
	if !_panel.visible:
		return
	_panel.visible = false
	Input.mouse_mode = _mouse_before


func refresh() -> void:
	for ch in _rows.get_children():
		_rows.remove_child(ch)
		ch.queue_free()
	var people := Household.residents()
	if people.is_empty():
		var l := Label.new()
		l.text = "No one lives here but you. Not yet."
		_rows.add_child(l)
	for id in people:
		_rows.add_child(_row(id))
	var food := household.food_left() if household else 0
	_food.text = "Food in the flat: %d (each person eats one thing a day)." % food


func _row(id: StringName) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Row_" + String(id)
	UILook.carded(h)
	var n := Label.new()
	n.theme_type_variation = &"RowLabel"
	n.add_theme_font_override(&"font", n.get_theme_font(&"font", &"HUDLabel"))
	n.text = String(Household.PEOPLE[id][0])
	n.custom_minimum_size = Vector2(140, 0)
	h.add_child(n)
	var ob := OptionButton.new()
	ob.name = "Role"
	for r in Household.ROLES:
		ob.add_item(Household.ROLE_NAMES[r])
	ob.select(Household.ROLES.find(Household.role_of(id)))
	ob.custom_minimum_size = Vector2(170, 0)
	ob.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ob.item_selected.connect(func(i): choose(id, Household.ROLES[i]))
	h.add_child(ob)
	var what := Label.new()
	what.name = "What"
	var hungry := int(Household.state().hungry.get(String(id), 0))
	what.text = Household.ROLE_TEXT[Household.role_of(id)] + ("  Too hungry to work." if Household.too_hungry(id) else ("  Hungry." if hungry > 0 else ""))
	what.add_theme_color_override(&"font_color", UILook.BAD if hungry > 0 else UILook.MUTED)
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	what.custom_minimum_size = Vector2(380, 0)
	what.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(what)
	return h


## Gives [param id] the role [param role].
func choose(id: StringName, role: StringName) -> void:
	Household.set_role(id, role)
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed(&"ui_cancel"):
		close_menu()
		get_viewport().set_input_as_handled()
