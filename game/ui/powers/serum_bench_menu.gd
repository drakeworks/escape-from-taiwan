extends CanvasLayer
class_name SerumBenchMenu
## WP-109 (D-206): the serum bench's screen. On opening, the research notes carried are filed (a line each).
## Then a row per power Zhen has: its name and tier, what the tier does, and a button to refine it one tier
## (disabled with the reason when it cannot be done: no research note, too few samples, fully refined). The
## samples carried are shown. The mouse is freed while it is open; Escape or Close shuts it.

var caster : PowerCaster
var inventory : InventoryPD
var _panel : PanelContainer
var _rows : VBoxContainer
var _note : Label
var _samples : Label
var _mouse_before := Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	layer = 7
	add_to_group(&"eft_overlay_page")   # the menu key closes it; the view does not turn behind it (WP-195)
	var pg := UILook.page("Serum bench", 860.0)
	_panel = pg[0]
	UILook.centred(self, _panel)
	var v : VBoxContainer = pg[1]
	_note = Label.new()
	_note.name = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size.x = 780
	_note.add_theme_color_override(&"font_color", UILook.WARN)
	v.add_child(_note)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override(&"separation", 5)
	v.add_child(_rows)
	_samples = UILook.muted("")
	v.add_child(_samples)
	var close := Button.new()
	close.name = "Close"
	close.text = "Close"
	close.pressed.connect(close_menu)
	v.add_child(UILook.foot([close]))
	_panel.visible = false


func is_open() -> bool:
	return _panel.visible


func open() -> void:
	var lines := PowerUpgrades.file_formulas(inventory, caster.power_ids() if caster else [])
	_note.text = "\n".join(lines)
	_note.visible = lines.size() > 0
	refresh()
	_panel.visible = true
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var first := _rows.find_children("*", "Button", true, false).filter(func(b): return !(b as Button).disabled)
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
	var have : Array[StringName] = caster.unlocked if caster else []
	if have.is_empty():
		var l := Label.new()
		l.text = "No serum in your blood to refine yet."
		_rows.add_child(l)
	for id in have:
		_rows.add_child(_row(id))
	_samples.text = "Serum samples carried: %d.  Research notes filed: %d." % [Money.count(inventory, PowerUpgrades.SAMPLE), _filed()]


func _filed() -> int:
	var n := 0
	for id in (caster.power_ids() if caster else []):
		if PowerUpgrades.known(id):
			n += 1
	return n


func _row(id: StringName) -> HBoxContainer:
	var d := caster.definition(id)
	var t := PowerUpgrades.tier(id)
	var h := HBoxContainer.new()
	h.name = "Row_" + String(id)
	UILook.carded(h, 62.0)
	var n := Label.new()
	n.theme_type_variation = &"RowLabel"
	n.add_theme_font_override(&"font", n.get_theme_font(&"font", &"HUDLabel"))
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	n.text = PowerUpgrades.title(id, d.display_name)
	n.custom_minimum_size = Vector2(210, 0)
	h.add_child(n)
	var what := Label.new()
	what.name = "What"
	var why := PowerUpgrades.blocker(inventory, id)
	what.text = PowerUpgrades.describe(t) + ("  " + why if why != "" and t < PowerUpgrades.MAX_TIER else "")
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	what.custom_minimum_size = Vector2(340, 0)
	what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	what.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	what.theme_type_variation = &"Muted"
	h.add_child(what)
	var b := Button.new()
	b.name = "Refine"
	if t >= PowerUpgrades.MAX_TIER:
		b.text = "Fully refined"
	else:
		var need : int = PowerUpgrades.SAMPLES[t + 1]
		b.text = "Refine to %s (%d sample%s)" % [PowerUpgrades.TIER_NAMES[t + 1], need, "" if need == 1 else "s"]
	b.disabled = why != ""
	b.pressed.connect(refine.bind(id))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(b)
	h.add_child(UILook.gap(0))
	return h


## Refines [param id] one tier (the button does this); returns "" or the reason.
func refine(id: StringName) -> String:
	var why := PowerUpgrades.upgrade(inventory, id)
	if why == "":
		var d := caster.definition(id)
		_note.text = "Refined: %s. %s" % [PowerUpgrades.title(id, d.display_name), PowerUpgrades.describe(PowerUpgrades.tier(id))]
		_note.visible = true
		if caster:
			caster._update_hud()
	refresh()
	return why


## The rows' state, for the tests: power id -> [title, button text, disabled].
func rows() -> Dictionary:
	var out := {}
	for r in _rows.get_children():
		if r is HBoxContainer:
			var b := r.get_node("Refine") as Button
			out[StringName(String(r.name).trim_prefix("Row_"))] = [(r.get_child(0) as Label).text, b.text, b.disabled]
	return out


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed(&"ui_cancel"):
		close_menu()
		get_viewport().set_input_as_handled()
