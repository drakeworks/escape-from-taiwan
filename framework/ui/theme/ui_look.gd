class_name UILook
## WP-230: what the menus and panels have in common, over the theme (tools/ui/make_theme.py): rows of a setting with its control at the right, headings, thin lines
## between rows, pages with a head and a foot, small tags. Everything here only arranges and names looks; the panels keep their own nodes.

const GREEN := Color("008a57")
const LIT := Color("3ddb9a")
const NIGHT := Color("0a1317")
const MUTED := Color("a9b9b6")
const WARN := Color("ffb45c")
const BAD := Color("ff8064")
const CONTROL_W := 310.0
const ROW_H := 44.0


static func heading(text: String, size := 22) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = &"Heading"
	if size != 22:
		l.add_theme_font_size_override(&"font_size", size)
	return l


static func muted(text: String, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = &"Muted"
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## A setting's row: its name fills the left, what sets it stands at the right, all in one line.
static func row(h: BoxContainer, control_w := CONTROL_W) -> void:
	h.custom_minimum_size = Vector2(0, ROW_H)
	h.add_theme_constant_override(&"separation", 14)
	var first := true
	for c in h.get_children():
		if !(c is Control):
			continue
		var k := c as Control
		k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if k is Label and first:
			(k as Label).theme_type_variation = &"RowLabel"
			k.custom_minimum_size.x = 0.0
			k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			k.remove_theme_font_size_override(&"font_size")
		elif k is Label:                              # a slider's value
			k.custom_minimum_size.x = 62.0
			k.size_flags_horizontal = Control.SIZE_FILL
			(k as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			k.remove_theme_font_size_override(&"font_size")
		elif k is Range:
			k.custom_minimum_size.x = control_w - 76.0 if _has_value(h) else control_w
			k.size_flags_horizontal = Control.SIZE_FILL
		elif k is OptionButton:
			k.custom_minimum_size.x = control_w
			k.size_flags_horizontal = Control.SIZE_FILL
		first = false
	if !h.has_node(^"Edge"):
		var e := Control.new()
		e.name = "Edge"
		h.add_child(e)


static func _has_value(h: Node) -> bool:
	return h.get_children().filter(func(c: Node) -> bool: return c is Label).size() > 1


## A page of settings: its rows in one manner, a thin line under each, room before a heading.
static func settings(box: VBoxContainer) -> void:
	box.add_theme_constant_override(&"separation", 2)
	for c in box.get_children():
		if c is HBoxContainer:
			row(c)
		elif c is CheckButton:
			c.custom_minimum_size.y = ROW_H
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c.remove_theme_font_size_override(&"font_size")
		elif c is Button:
			c.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			c.remove_theme_font_size_override(&"font_size")
	var all := box.get_children()
	for i in range(1, all.size()):   # room between the settings and what resets them
		if all[i] is Button and !(all[i] is CheckButton) and (!(all[i - 1] is Button) or all[i - 1] is CheckButton) and !all[i - 1].has_meta(&"gap"):
			var g := gap(1, 12)
			g.set_meta(&"gap", true)
			box.add_child(g)
			box.move_child(g, i)
			break
	if !box.has_meta(&"ruled"):
		box.set_meta(&"ruled", true)
		box.draw.connect(func() -> void:
			var rows := box.get_children().filter(func(c: Node) -> bool: return c is Control and c.visible)
			for i in rows.size() - 1:
				if (rows[i] is HBoxContainer or rows[i] is CheckButton) and (rows[i + 1] is HBoxContainer or rows[i + 1] is CheckButton):
					var y : float = rows[i].position.y + rows[i].size.y + 1.0
					box.draw_line(Vector2(10, y), Vector2(box.size.x - 8, y), Color(1, 1, 1, 0.07), 1.0))
		box.sort_children.connect(box.queue_redraw)


## A page in the middle of the screen: [the panel, the box its content goes into]. [param about]: a line in the head, at the right.
static func page(title: String, width: float, about := "") -> Array:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	panel.add_to_group(&"hud_page")      # the HUD steps aside for it (PlayerHudManager, WP-248)
	var v := VBoxContainer.new()
	v.add_theme_constant_override(&"separation", 10)
	panel.add_child(v)
	v.add_child(head(title, about))
	return [panel, v]


## A page's head: its title, something about it at the right, a green line under both.
static func head(title: String, about := "") -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "Head"
	v.add_theme_constant_override(&"separation", 6)
	var h := HBoxContainer.new()
	var t := heading(title, 26)
	t.name = "Title"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	var a := muted(about)
	a.name = "About"
	a.size_flags_vertical = Control.SIZE_SHRINK_END
	h.add_child(a)
	v.add_child(h)
	var line := ColorRect.new()
	line.color = GREEN
	line.custom_minimum_size.y = 3
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(line)
	return v


## A small tag: something needed or had. [param ok]: true, false or null (neither).
static func tag(text: String, ok = null, icon: Texture2D = null) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1, 1, 1, 0.07) if ok == null else Color(LIT, 0.16) if ok else Color(BAD, 0.16)
	s.set_corner_radius_all(3)
	s.content_margin_left = 5 if icon else 9
	s.content_margin_right = 9
	s.content_margin_top = 3
	s.content_margin_bottom = 2
	p.add_theme_stylebox_override(&"panel", s)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	if icon:
		h.add_child(picture(icon, 26))
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", 16)
	if ok != null:
		l.add_theme_color_override(&"font_color", LIT if ok else BAD)
	h.add_child(l)
	return p


static func picture(tex: Texture2D, size: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## A card of a list: a flat, slightly lighter ground. Returns [the card, the row inside it].
static func card() -> Array:
	var p := PanelContainer.new()
	p.theme_type_variation = &"Card"
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 14)
	p.add_child(h)
	return [p, h]


## Something to press at the end of a card.
static func act(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.x = 96
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b


## A list that scrolls when it is longer than [param high].
static func scroll(high: float) -> Array:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.follow_focus = true
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override(&"separation", 6)
	s.add_child(v)
	v.minimum_size_changed.connect(func() -> void: s.custom_minimum_size.y = minf(v.get_combined_minimum_size().y, high))
	return [s, v]


## A row that is a card of its own (its ground drawn under it), for lists whose rows are found by name.
static func carded(h: BoxContainer, high := 58.0) -> void:
	h.custom_minimum_size.y = high
	h.add_theme_constant_override(&"separation", 14)
	h.draw.connect(func() -> void: h.draw_style_box(h.get_theme_stylebox(&"panel", &"Card"), Rect2(Vector2.ZERO, h.size)))


static func gap(w := 1.0, h := 0.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## The world behind an open page, dimmed. [param stop]: it takes the clicks.
static func dim(parent: Node, amount := 0.5, stop := false) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0.02, 0.04, 0.05, amount)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_STOP if stop else Control.MOUSE_FILTER_IGNORE
	parent.add_child(d)
	return d


## A page in the very middle of [param layer], kept there whatever its size.
static func centred(layer: Node, panel: Control) -> CenterContainer:
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(c)
	c.add_child(panel)
	UIFit.keep(c, true)
	return c


## A button that cuts its words where they do not fit, and only there: with clip_text on, Godot 4.2 rounds the words' width down and drops the last letter of some that have
## room enough ("exit 2" was "exit" in a large window: WP-233).
static func clipped(b: Button) -> Button:
	b.clip_text = true
	b.draw.connect(func() -> void:
		var room := b.size.x - b.get_theme_stylebox(&"normal").get_minimum_size().x
		if b.icon:
			var most := b.get_theme_constant(&"icon_max_width")
			room -= (float(mini(b.icon.get_width(), most)) if most > 0 else float(b.icon.get_width())) + b.get_theme_constant(&"h_separation")
		var over := b.get_theme_font(&"font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size(&"font_size")).x > room
		if b.clip_text != over:
			b.set_deferred(&"clip_text", over))
	return b


## The foot of a page: what closes it (and what else there is to do) at the right.
static func foot(buttons: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = "Foot"
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_theme_constant_override(&"separation", 10)
	for b : Button in buttons:
		b.custom_minimum_size.x = maxf(b.custom_minimum_size.x, 140)
		h.add_child(b)
	return h


static func item_icon(id: StringName) -> Texture2D:
	var it = ItemDatabase.get_item(id)
	return it.icon if it else null


## The journal's head: its pages side by side, the open one underlined; how to turn them, at the right.
static func pages(names: Array, now: int, turn: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = "Head"
	v.add_theme_constant_override(&"separation", 0)
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 26)
	v.add_child(h)
	for i in names.size():
		var c := VBoxContainer.new()
		c.add_theme_constant_override(&"separation", 5)
		var l := heading(names[i], 24)
		if i != now:
			l.add_theme_color_override(&"font_color", MUTED)
		c.add_child(l)
		var line := ColorRect.new()
		line.custom_minimum_size.y = 3
		line.color = LIT if i == now else Color(1, 1, 1, 0.0)
		c.add_child(line)
		h.add_child(c)
	var t := muted(turn)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(t)
	var rule := ColorRect.new()
	rule.color = Color(1, 1, 1, 0.14)
	rule.custom_minimum_size.y = 1
	v.add_child(rule)
	return v


## One of the journal's pages, at the top middle: [its margin, the panel, the box for its content]. All three are of one width, so nothing jumps as they turn.
static func journal_page(layer: CanvasLayer, now: int) -> Array:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_CENTER_TOP)
	margin.grow_horizontal = Control.GROW_DIRECTION_BOTH
	margin.add_theme_constant_override(&"margin_top", 56)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(margin)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 0)
	margin.add_child(panel)
	panel.add_to_group(&"hud_page")      # the prompts and older messages step aside for it (PlayerHudManager, WP-240)
	var v := VBoxContainer.new()
	v.add_theme_constant_override(&"separation", 14)
	panel.add_child(v)
	v.add_child(pages(["Standing", "Ways out", "Journal"], now, "%s: %s" % [InputLabels.label(&"journal"), "close" if now == 2 else "next page"]))
	# Labels that wrap ask for a line a letter until they have their width, and a box stays as large as it has once been: laid out afresh each time (the page was drawn
	# tiny to fit a height it no longer had).
	var refit := func() -> void:
		if is_instance_valid(margin) and margin.is_visible_in_tree() and panel.visible:
			margin.scale = Vector2.ONE
			margin.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
			var s := UIFit.fit_box(margin)
			margin.global_position.x = (margin.get_viewport().get_visible_rect().size.x - margin.size.x * s) * 0.5
	margin.minimum_size_changed.connect(func() -> void: refit.call_deferred())
	panel.visibility_changed.connect(func() -> void: refit.call_deferred())
	layer.get_viewport().size_changed.connect(func() -> void: refit.call_deferred())
	return [margin, panel, v]
