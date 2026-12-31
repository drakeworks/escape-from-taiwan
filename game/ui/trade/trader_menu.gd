class_name TraderMenu
extends CanvasLayer
## The trade menu (WP-078 stage 2, D-133): the trader's goods on the left, the player's on the right, each
## row with its price and a count to take or give (- / +). The totals under them; Trade when what the player
## gives is worth at least what they take (no change is given); Close (or Escape). Movement pauses and the
## mouse shows while it is open, as the sleep menu.

var trader : Trader
var pic
var player : Node
var is_open := false
## Chosen counts: item id -> n.
var take := {}
var give := {}
var _panel : PanelContainer
var _title : Label
var _note : Label
var _theirs : VBoxContainer
var _mine : VBoxContainer
var _totals : Label
var _message : Label
var _trade_button : Button

signal traded(give: Dictionary, take: Dictionary)


func _init() -> void:
	layer = 8
	visible = false


func _ready() -> void:
	UILook.dim(self, 0.55, true)
	var pg := UILook.page("", 1080.0)
	_panel = pg[0]
	UILook.centred(self, _panel)
	var box : VBoxContainer = pg[1]
	_title = box.get_node(^"Head").find_child("Title", true, false)
	_note = UILook.muted("", true)
	_note.custom_minimum_size.x = 1000   # without a width it asked for a line a letter, and the page was drawn tiny to fit that (WP-230)
	box.add_child(_note)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override(&"separation", 22)
	box.add_child(cols)
	_theirs = _column(cols, "Their goods")
	_mine = _column(cols, "Your goods")
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 10)
	box.add_child(foot)
	var sums := VBoxContainer.new()
	sums.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(sums)
	_totals = Label.new()
	_totals.theme_type_variation = &"HUDLabel"
	_totals.add_theme_font_size_override(&"font_size", 20)
	sums.add_child(_totals)
	_message = Label.new()
	_message.add_theme_color_override(&"font_color", UILook.WARN)
	sums.add_child(_message)
	_trade_button = Button.new()
	_trade_button.name = "Trade"
	_trade_button.text = "Trade"
	var close_button := Button.new()
	close_button.name = "Close"
	close_button.text = "Close"
	close_button.pressed.connect(close)
	_trade_button.pressed.connect(confirm)
	for b in [_trade_button, close_button]:
		b.custom_minimum_size = Vector2(150, 44)
		b.size_flags_vertical = Control.SIZE_SHRINK_END
		foot.add_child(b)


func _column(parent: Control, heading: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(v)
	v.add_child(UILook.heading(heading, 20))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 382)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override(&"separation", 3)
	scroll.follow_focus = true
	scroll.add_child(rows)
	return rows


func open(p_trader: Trader, p_pic = null) -> void:
	trader = p_trader
	pic = p_pic
	player = pic.get_parent() if pic else StoryKit.player(get_tree())
	take.clear()
	give.clear()
	_message.text = ""
	is_open = true
	visible = true
	if player:
		player.set("is_showing_ui", true)
		if player.has_method("_on_pause_movement"):
			player._on_pause_movement()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	refresh()
	_trade_button.grab_focus.call_deferred()


func close() -> void:
	if !is_open:
		return
	is_open = false
	visible = false
	if player:
		player.set("is_showing_ui", false)
		if player.has_method("_on_resume_movement"):
			player._on_resume_movement()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Sets how many of [param id] to take (clamped to the stock).
func set_take(id: StringName, n: int) -> void:
	take[id] = clampi(n, 0, trader.has_in_stock(id))
	if take[id] == 0:
		take.erase(id)
	refresh()


## Sets how many of [param id] to give (clamped to what the player has).
func set_give(id: StringName, n: int) -> void:
	give[id] = clampi(n, 0, int(Trader.player_goods(get_tree()).get(id, 0)))
	if give[id] == 0:
		give.erase(id)
	refresh()


func confirm() -> void:
	var why := trader.trade(get_tree(), give, take)
	if why != "":
		_message.text = why
		return
	traded.emit(give.duplicate(), take.duplicate())
	_message.text = "Done."
	take.clear()
	give.clear()
	refresh()


func refresh() -> void:
	if trader == null:
		return
	_title.text = trader.definition.display_name
	_note.text = trader.definition.note + standing_line(trader)
	_fill(_theirs, trader.stock(), take, true)
	_fill(_mine, Trader.player_goods(get_tree()), give, false)
	var gv := trader.give_value(give)
	var tv := trader.take_value(take)
	_totals.text = "You give: NT$%d        You take: NT$%d" % [gv, tv]
	var why := trader.refusal(get_tree(), give, take)
	_trade_button.disabled = why != ""
	if why != "" and (give.size() > 0 or take.size() > 0):
		_message.text = why
	elif why == "" and gv > tv:
		_message.text = "They will not give change: NT$%d is a gift." % (gv - tv)
	elif _message.text != "Done.":
		_message.text = ""


## WP-056 (D-187): the standing the prices follow, and what it does to them ("" without a faction).
static func standing_line(t: Trader) -> String:
	if t.definition.faction == &"":
		return ""
	var f := (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"Factions")
	if f == null:
		return ""
	var word : String = f.tier_name(t.tier())
	var pf : Array = t.price_factors()
	if is_equal_approx(float(pf[0]), 1.0):
		return "\nStanding: %s. Ordinary prices." % word
	return "\nStanding: %s. Prices %d%% lower, and %d%% more for what you bring." % [word, roundi((1.0 - float(pf[0])) * 100.0), roundi((float(pf[1]) - 1.0) * 100.0)]


func _fill(rows: VBoxContainer, goods: Dictionary, chosen: Dictionary, theirs: bool) -> void:
	for c in rows.get_children():
		rows.remove_child(c)
		c.queue_free()
	var ids := goods.keys()
	ids.sort_custom(func(a, b): return TraderMenu._name(a) < TraderMenu._name(b))
	for id in ids:
		var have := int(goods[id])
		if have <= 0:
			continue
		var r := HBoxContainer.new()
		r.name = String(id)
		UILook.carded(r, 44.0)
		r.add_theme_constant_override(&"separation", 9)
		r.add_child(UILook.gap(0))
		r.add_child(UILook.picture(UILook.item_icon(id), 36))
		var n := Label.new()
		n.text = _name(id)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		n.tooltip_text = n.text
		n.mouse_filter = Control.MOUSE_FILTER_PASS
		r.add_child(n)
		if !theirs and trader.wants(id):
			r.add_child(UILook.tag("wanted", true))
		var price := Label.new()
		var p := trader.sell_price(id) if theirs else trader.buy_price(id)
		price.text = "NT$%d" % p
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.custom_minimum_size = Vector2(72, 0)
		r.add_child(price)
		var minus := _step(r, "-")
		var q := Label.new()
		q.text = "%d of %d" % [int(chosen.get(id, 0)), have]
		q.custom_minimum_size = Vector2(66, 0)
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if int(chosen.get(id, 0)) > 0:
			q.add_theme_color_override(&"font_color", UILook.LIT)
		r.add_child(q)
		var plus := _step(r, "+")
		r.add_child(UILook.gap(0))
		if theirs:
			minus.pressed.connect(func(): set_take(id, int(take.get(id, 0)) - 1))
			plus.pressed.connect(func(): set_take(id, int(take.get(id, 0)) + 1))
		else:
			minus.pressed.connect(func(): set_give(id, int(give.get(id, 0)) - 1))
			plus.pressed.connect(func(): set_give(id, int(give.get(id, 0)) + 1))
		rows.add_child(r)


static func _step(r: Control, sign_: String) -> Button:
	var b := Button.new()
	b.text = sign_
	b.theme_type_variation = &"KeyButton"
	b.custom_minimum_size = Vector2(34, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(b)
	return b


static func _name(id: StringName) -> String:
	var item := ItemDatabase.get_item(id)
	return item.name if item else String(id)


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
