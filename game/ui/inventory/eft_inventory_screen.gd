class_name EFTInventoryScreen
extends Control
## Escape from Taiwan inventory screen (WP-014, decision D-033). Child of COGITO's InventoryInterface
## in game/ui/eft_player_hud.tscn. It keeps COGITO's slot grids, held-item ("grabbed slot") logic,
## container panel and "Take all", and adds around them:
## - a weight bar (EFTCarry), an equipment panel and a quick-slot panel (EFTEquipment);
## - an item detail panel (replaces COGITO's floating info panel): what the chosen thing does, its condition and weight ([ItemFacts], WP-248);
## - how he is: health, hunger, thirst, rest and the rest of it, which the HUD shows only when they change or run low (WP-248);
## - mouse drag and drop between slots (COGITO only has click to pick up / click to place);
## - quick-slot bindings shown on the HUD hotbar.
## Equip/assign: pick an item up, then press an equipment slot or a quick slot (mouse or gamepad).
## Keyboard: hover an item and press 1-4 to assign it. An equipped slot pressed empty-handed unequips.
## The game keeps running while the screen is open (D-033).

const THEME := preload("res://framework/ui/theme/Cogito_Theme_A.tres")
const STATE_COLORS := [Color(0.55, 0.82, 0.45), Color(0.96, 0.72, 0.25), Color(0.95, 0.35, 0.3)]
const STATE_NAMES := ["", "Burdened", "Over-encumbered"]
const SLOT_LABELS := {&"melee": "Melee", &"long_gun": "Long gun", &"sidearm": "Sidearm",
	&"backpack": "Backpack", &"body_armour": "Body armour", &"light": "Light", &"top": "Top", &"gloves": "Gloves"}
const QUICK_ACTIONS : Array[StringName] = [&"quickslot_1", &"quickslot_2", &"quickslot_3", &"quickslot_4"]
const PLAYER_COLUMNS := 6
## The box is as high as most things need, so that nothing below it moves as the mouse goes over the bag.
const DETAIL_HIGH := 230.0
const WIDE := 1100.0        # a window of this width has room for the columns as they are
const BAR := preload("res://framework/ui/hud/components/UI_AttributeComponent.tscn")
const NEEDS_ORDER := ["health", "hunger", "thirst", "fatigue", "serum"]
## Height kept free at the top of the right column for COGITO's quest panel.
const QUEST_PANEL_SPACE := 0            # (the game has its own missions: COGITO's empty quest panel is not shown, WP-230)

var hud : Node
var interface : Control
var player : EFTPlayer
var weight_bar : ProgressBar
var weight_label : Label
var equip_buttons := {}
var quick_buttons : Array[Button] = []
var detail_name : Label
var detail_meta : Label
var detail_desc : Label
var detail_facts : HFlowContainer
var needs : GridContainer
var ailments : HFlowContainer
var hint_label : Label
var col_mid : VBoxContainer
var col_right : VBoxContainer
var _press_slot : Control
var _mouse_pos := Vector2.ZERO


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	interface = get_parent()
	hud = interface.get_parent()
	_build()
	_setup.call_deferred()


#region Layout
func _panel(parent: Control, title: String) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.theme = THEME
	pc.theme_type_variation = &"HUDPanel"
	parent.add_child(pc)
	var m := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 12)
	pc.add_child(m)
	var v := VBoxContainer.new()
	m.add_child(v)
	var l := Label.new()
	l.text = title
	l.theme_type_variation = &"HUDLabel"
	l.add_theme_font_size_override("font_size", 20)
	v.add_child(l)
	if parent.name == "Left":
		_left_panels.append([m, v, l])
	return v


func _build() -> void:
	theme = THEME
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.02, 0.04, 0.05, 0.62)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(dim)
	var margin := MarginContainer.new()
	_margin = margin
	margin.set_anchors_preset(PRESET_FULL_RECT)
	margin.mouse_filter = MOUSE_FILTER_IGNORE
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	var row := HBoxContainer.new()
	row.name = "Columns"
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	margin.add_child(row)

	# Left: weight, equipment, quick slots.
	var left := VBoxContainer.new()
	left.name = "Left"
	left.custom_minimum_size.x = 270
	left.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(left)
	var carry := _panel(left, "Carrying")
	carry.get_parent().get_parent().name = "CarryPanel"
	weight_bar = ProgressBar.new()
	weight_bar.show_percentage = false
	weight_bar.custom_minimum_size = Vector2(250, 14)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.12)
	bg.set_corner_radius_all(3)
	weight_bar.add_theme_stylebox_override("background", bg)
	carry.add_child(weight_bar)
	weight_label = Label.new()
	carry.add_child(weight_label)
	var eq := _panel(left, "Equipment")
	eq.get_parent().get_parent().name = "EquipmentPanel"
	for slot_name in EquipmentPD.slot_names():
		var b := _slot_button()
		b.name = "Equip_" + String(slot_name)
		b.set_meta(&"equip_slot", slot_name)
		b.pressed.connect(_on_equip_pressed.bind(slot_name))
		eq.add_child(b)
		equip_buttons[slot_name] = b
		var which := UILook.muted("")
		which.name = "Which"
		which.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		which.offset_right = -12
		which.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		which.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		which.add_theme_font_size_override("font_size", 15)
		b.add_child(which)
	var qp := _panel(left, "Quick slots")
	qp.get_parent().get_parent().name = "QuickPanel"
	var grid := VBoxContainer.new()
	qp.add_child(grid)
	for k in EquipmentPD.QUICK_SLOTS:
		var b := _slot_button()
		b.name = "Quick_%d" % (k + 1)
		b.set_meta(&"quick_index", k)
		b.pressed.connect(_on_quick_pressed.bind(k))
		grid.add_child(b)
		quick_buttons.append(b)

	# Middle: the player's inventory grid (moved here) and the item detail panel.
	col_mid = VBoxContainer.new()
	col_mid.name = "Middle"
	col_mid.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(col_mid)
	var det := _panel(col_mid, "")
	det.get_parent().get_parent().name = "DetailPanel"
	det.get_parent().get_parent().custom_minimum_size = Vector2(420, DETAIL_HIGH)
	detail_name = det.get_child(0)
	detail_meta = Label.new()
	detail_meta.theme_type_variation = &"Muted"
	det.add_child(detail_meta)
	detail_desc = Label.new()
	detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_desc.custom_minimum_size.x = 400
	det.add_child(detail_desc)
	detail_facts = HFlowContainer.new()
	detail_facts.name = "Facts"
	detail_facts.add_theme_constant_override("h_separation", 6)
	detail_facts.add_theme_constant_override("v_separation", 5)
	detail_facts.mouse_filter = MOUSE_FILTER_IGNORE
	det.add_child(detail_facts)
	var how := _panel(col_mid, "Zhen")
	how.get_parent().get_parent().name = "NeedsPanel"
	_mid_panels.append([how.get_parent(), how, how.get_child(0)])
	needs = GridContainer.new()
	needs.columns = 2
	needs.add_theme_constant_override("h_separation", 20)
	needs.add_theme_constant_override("v_separation", 2)
	how.add_child(needs)
	ailments = HFlowContainer.new()
	ailments.add_theme_constant_override("h_separation", 6)
	ailments.add_theme_constant_override("v_separation", 5)
	how.add_child(ailments)
	var hints := _panel(col_mid, "Controls")
	hints.get_parent().get_parent().name = "HintPanel"
	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.custom_minimum_size.x = 400
	hint_label.theme_type_variation = &"Muted"
	hints.add_child(hint_label)

	# Right: the container panel (moved here).
	col_right = VBoxContainer.new()
	col_right.name = "Right"
	col_right.custom_minimum_size.x = 300
	col_right.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(col_right)
	# COGITO's quest panel shows at the top right while the inventory is open; the container goes below it.
	var spacer := Control.new()
	spacer.name = "QuestSpace"
	spacer.custom_minimum_size.y = QUEST_PANEL_SPACE
	spacer.mouse_filter = MOUSE_FILTER_IGNORE
	col_right.add_child(spacer)


func _slot_button() -> Button:
	var b := Button.new()
	b.theme_type_variation = &"SlimButton"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = FOCUS_ALL
	b.custom_minimum_size = Vector2(250, 33)
	b.add_theme_constant_override("icon_max_width", 26)
	UILook.clipped(b)
	return b
#endregion


func _setup() -> void:
	player = hud.get("player") as EFTPlayer
	if player == null or player.carry == null or player.equipment == null:
		return
	interface.use_info_panel = false
	var quests := hud.get_node_or_null(^"QuestHUD/QuestDisplay") as Control
	if quests:
		quests.modulate.a = 0.0
		quests.mouse_filter = MOUSE_FILTER_IGNORE
		quests.get_node(^"VBoxContainer").hide()
	var inv_ui : Control = interface.inventory_ui
	inv_ui.reparent(col_mid, false)
	col_mid.move_child(inv_ui, 0)
	inv_ui.grid_container.columns = PLAYER_COLUMNS
	inv_ui.inventory_name = "Bag"
	inv_ui.label.text = "Bag"
	inv_ui.label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	interface.external_inventory_ui.reparent(col_right, false)
	player.carry.weight_changed.connect(func(_c, _l): _refresh_weight())
	player.equipment.equipment_changed.connect(func(_s, _i): _refresh_equipment())
	player.equipment.quick_slots_changed.connect(_refresh_quick)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	if Engine.has_singleton("InputHelper") or get_node_or_null("/root/InputHelper"):
		InputHelper.device_changed.connect(func(_d, _i): _refresh_hints())
	_build_needs()
	_bind_inventory()
	_refresh_all()


## The same bars as on the HUD, all of them, always.
func _build_needs() -> void:
	for name_ : String in NEEDS_ORDER:
		for a : CogitoAttribute in player.player_attributes:
			if a.attribute_name != name_:
				continue
			var bar := BAR.instantiate()
			needs.add_child(bar)
			bar.always = true
			bar.initiate_attribute_ui(a)
			bar.custom_minimum_size.x = 188      # its name between the picture and the bar
			bar.attribute_bar.custom_minimum_size.x = 66
			bar.attribute_bar.get_parent().custom_minimum_size.x = 188
			var word := UILook.muted(ItemFacts.NEEDS.get(name_, a.attribute_display_name))
			word.add_theme_font_size_override("font_size", 16)
			word.custom_minimum_size.x = 50
			bar.attribute_bar.add_sibling(word)
			word.get_parent().move_child(word, 1)


## What ails him, or helps him, in words.
func _refresh_ailments() -> void:
	for c in ailments.get_children():
		ailments.remove_child(c)
		c.queue_free()
	var se := player.get_node_or_null(^"StatusEffects") as StatusEffects
	if se:
		for id : StringName in se.active:
			var e := StatusEffects.definition(id)
			if e:
				ailments.add_child(UILook.tag(e.display_name, e.health_per_minute >= 0.0 and e.speed_multiplier >= 1.0 and !e.blocks_sprint, e.icon))
		for k : StringName in se.extras:
			ailments.add_child(UILook.tag(String(se.extras[k][1]), false, se.extras[k][0]))
	ailments.visible = ailments.get_child_count() > 0


## The player's inventory resource is replaced when a save is loaded.
func _bind_inventory() -> void:
	var inv := player.inventory_data
	if !inv.inventory_updated.is_connected(_on_inventory_updated):
		inv.inventory_updated.connect(_on_inventory_updated)


func _on_inventory_updated(_inv) -> void:
	# A region change takes the old scene out of the tree before it is freed, and the save's player state is loaded
	# in between: the old screen hears that update too (found by test_eft_leak_watch_taipei).
	if !is_inside_tree():
		return
	_refresh_quick()


var _margin : MarginContainer
var _fit_key := []
var _compact := false
var _left_panels := []                 # [its margins, its list, its title] of the left column's panels
var _mid_panels := []


func _process(_delta: float) -> void:
	if player == null:
		return
	var open : bool = interface.is_inventory_open
	if open != visible:
		visible = open
		if open:
			_bind_inventory()
			_refresh_all()
			_refresh_ailments()
			_focus_first_slot.call_deferred()
	if open:
		# WP-173: at a large GUI scale the screen is laid out larger and scaled to fit (the container column
		# changes its size as containers open, so this follows it).
		var key := [get_viewport().get_visible_rect().size, _margin.get_combined_minimum_size()]
		if key != _fit_key:
			_fit_key = key
			_fit()
	if open and is_instance_valid(interface.grabbed_slot) and interface.grabbed_slot.visible:
		# Held stack follows the mouse when the mouse is in use (COGITO only places it by the focused slot).
		if _using_mouse():
			interface.grabbed_slot.global_position = _mouse_pos + Vector2(8, 8)


## Fits the screen to the window. WP-186: where that would take back more than half of what a large GUI scale gave its text, it is laid out
## closer first (narrower columns, lower buttons, no list of keys), and only what is still too much is scaled.
func _fit() -> void:
	if _compact:
		_set_compact(false)
	var s := UIFit.fit_full(self, _margin)
	if UIFit.text_scale(self, s) < UIFit.wanted_text(self):
		_set_compact(true)
		UIFit.fit_full(self, _margin)
	_fit_key = [get_viewport().get_visible_rect().size, _margin.get_combined_minimum_size()]


func _set_compact(on: bool) -> void:
	_compact = on
	for side in ["left", "right", "top", "bottom"]:
		_margin.add_theme_constant_override("margin_" + side, 10 if on else 28 if side in ["left", "right"] else 16)
	var row := _margin.get_child(0) as HBoxContainer
	row.add_theme_constant_override("separation", 8 if on else 14)
	var thin := on and get_viewport().get_visible_rect().size.x < WIDE      # (1280x720 wants for height, not for width)
	(row.get_node(^"Left") as Control).custom_minimum_size.x = 226 if thin else 270
	weight_bar.custom_minimum_size.x = 206 if thin else 250
	for b : Button in equip_buttons.values() + quick_buttons:
		b.custom_minimum_size = Vector2(206 if thin else 250, 28 if on else 33)
		b.add_theme_constant_override("icon_max_width", 20 if on else 26)
		for box in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.remove_theme_stylebox_override(box)
			if on:
				var close := b.get_theme_stylebox(box).duplicate() as StyleBox
				close.content_margin_top = 0.0
				close.content_margin_bottom = 0.0
				b.add_theme_stylebox_override(box, close)
	for q : Array in _left_panels:
		(q[0] as MarginContainer).add_theme_constant_override("margin_top", 5 if on else 12)
		(q[0] as MarginContainer).add_theme_constant_override("margin_bottom", 6 if on else 12)
		(q[2] as Label).add_theme_font_size_override("font_size", 17 if on else 20)
		if on:
			(q[1] as VBoxContainer).add_theme_constant_override("separation", 1)
		else:
			(q[1] as VBoxContainer).remove_theme_constant_override("separation")
		(q[0].get_parent() as Container).queue_sort()       # (its size may end as it began: what is in it must be laid out again all the same)
		(q[1] as Container).queue_sort()
	var quick_list := quick_buttons[0].get_parent() as VBoxContainer
	if on:
		quick_list.add_theme_constant_override("separation", 1)
	else:
		quick_list.remove_theme_constant_override("separation")
	(col_mid.get_node(^"DetailPanel") as Control).custom_minimum_size = Vector2(330 if thin else 420, DETAIL_HIGH - 12 if on else DETAIL_HIGH)
	detail_desc.custom_minimum_size.x = 310 if thin else 400
	hint_label.custom_minimum_size.x = 310 if thin else 400
	for q : Array in _mid_panels:
		(q[0] as MarginContainer).add_theme_constant_override("margin_top", 5 if on else 12)
		(q[0] as MarginContainer).add_theme_constant_override("margin_bottom", 6 if on else 12)
		(q[2] as Label).add_theme_font_size_override("font_size", 17 if on else 20)
		(q[0].get_parent() as Container).queue_sort()
		(q[0] as Container).queue_sort()
	(col_mid.get_node(^"HintPanel") as Control).visible = !thin
	col_right.custom_minimum_size.x = 250 if thin else 300
	(col_right.get_node(^"QuestSpace") as Control).custom_minimum_size.y = 0 if on else QUEST_PANEL_SPACE


## WP-098 stage 3: COGITO focuses the first slot while this screen is still hidden (it shows a frame later), so the
## focus was lost and the d-pad had nothing to move. Focus the first slot once shown, unless focus is already here.
func _focus_first_slot() -> void:
	if !visible:
		return
	var slots : Array = interface.inventory_ui.slot_array if interface.inventory_ui else []
	var f := get_viewport().gui_get_focus_owner()
	var here := f and f.is_visible_in_tree() and is_ancestor_of(f)
	if slots.is_empty() or (here and f != slots[0]):
		_on_focus_changed(f)
		return
	var first := 0      # of the things, not of the places (WP-248)
	for i in mini(slots.size(), player.inventory_data.inventory_slots.size()):
		if player.inventory_data.inventory_slots[i]:
			first = i
			break
	if here and first == 0:
		_on_focus_changed(f)      # (chosen while the screen was still hidden: until 0277 the box then said only "Inventory")
	elif (slots[first] as Control).is_visible_in_tree():
		(slots[first] as Control).grab_focus()


func _using_mouse() -> bool:
	return get_node_or_null("/root/InputHelper") == null or InputHelper.device == InputHelper.DEVICE_KEYBOARD


#region Refresh
func _refresh_all() -> void:
	_refresh_weight()
	_refresh_equipment()
	_refresh_quick()
	_refresh_hints()


func _refresh_weight() -> void:
	var c := player.carry
	var limit := c.limit_kg()
	weight_bar.max_value = c.hard_limit_kg()
	weight_bar.value = c.current_weight
	var col : Color = STATE_COLORS[c.state]
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	fill.set_corner_radius_all(3)
	weight_bar.add_theme_stylebox_override("fill", fill)
	var text := "%.1f / %.1f kg" % [c.current_weight, limit]
	weight_bar.tooltip_text = "Pickups are refused above %.1f kg." % c.hard_limit_kg()
	if STATE_NAMES[c.state] != "":
		text += ", " + STATE_NAMES[c.state]
	weight_label.text = text
	weight_label.add_theme_color_override("font_color", col if c.state != EFTCarry.State.NORMAL else Color(0.9, 0.9, 0.9))


func _refresh_equipment() -> void:
	for slot_name in equip_buttons:
		var b : Button = equip_buttons[slot_name]
		var item := player.equipment.data.get_item(slot_name)
		b.text = item.name if item else SLOT_LABELS[slot_name]
		b.icon = item.icon if item else null
		b.modulate = Color.WHITE if item else Color(1, 1, 1, 0.62)
		(b.get_node(^"Which") as Label).text = SLOT_LABELS[slot_name] if item and item.name.length() < 15 else "" if item else "empty"


static func item_for_key(key: String) -> InventoryItemPD:
	if key == "":
		return null
	if ItemDatabase.has_item(StringName(key)):
		return ItemDatabase.get_item(StringName(key))
	return load(key) as InventoryItemPD if ResourceLoader.exists(key) else null


func _count(key: String) -> int:
	var n := 0
	for s in player.inventory_data.inventory_slots:
		if s and EquipmentPD.key_of(s.inventory_item) == key:
			n += s.quantity
	for s in player.equipment.data.slots:
		if s and EquipmentPD.key_of(s.inventory_item) == key:
			n += s.quantity
	return n


func _refresh_quick() -> void:
	if player == null:
		return
	for k in quick_buttons.size():
		var b := quick_buttons[k]
		var item := _on_key(k)
		var n := _count(EquipmentPD.key_of(item)) if item else 0
		b.icon = item.icon if item else null
		b.text = "%d  %s" % [k + 1, (item.name + (" x%d" % n if n > 1 else "")) if item else "empty"]
		b.modulate = Color.WHITE if n > 0 and player.equipment.quick_key(k) != "" else Color(1, 1, 1, 0.55)
	_refresh_hotbar.call_deferred()


## What key [param k] + 1 uses: the thing assigned to it, or else whatever lies in that place of the bag. (Until 0277 the list said "empty" for the
## second, while the strip on the HUD showed it and the key used it.)
func _on_key(k: int) -> InventoryItemPD:
	var key := player.equipment.quick_key(k)
	if key != "":
		return item_for_key(key)
	var s : InventorySlotPD = player.inventory_data.inventory_slots[k] if k < player.inventory_data.inventory_slots.size() else null
	return s.inventory_item if s else null


## Bound quick slots show their item on COGITO's hotbar (which otherwise shows inventory slots 1-4).
func _refresh_hotbar() -> void:
	var bar = interface.hot_bar_inventory
	if bar == null or player == null:
		return
	var slots : Array = bar.h_box_container.get_children().filter(func(c): return !c.is_queued_for_deletion())
	for k in mini(slots.size(), EquipmentPD.QUICK_SLOTS):
		var key := player.equipment.quick_key(k)
		var item := item_for_key(key)
		if item == null:
			slots[k].modulate = Color.WHITE
			continue
		var n := _count(key)
		var fake := InventorySlotPD.new()
		fake.inventory_item = item
		fake.quantity = maxi(n, 1)
		slots[k].set_slot_data(fake)
		slots[k].modulate = Color.WHITE if n > 0 else Color(1, 1, 1, 0.4)


func _refresh_hints() -> void:
	if hint_label == null:
		return
	if _using_mouse():
		hint_label.text = "Left click: take, put down.   Right click: use.\n1 to 4: put it on that key.   Click outside: drop it."
	else:
		hint_label.text = "(%s) pick up, put down   (%s) use, put down one\n(%s) drop one   (%s) close" % [
			InputLabels.pad(&"inventory_move_item"), InputLabels.pad(&"inventory_use_item"), InputLabels.pad(&"inventory_drop_item"), InputLabels.pad(&"inventory")]


## [param instead]: words in place of its description (what pressing here does). [param title]: what is written over them when there is no thing.
func _show_detail(item: InventoryItemPD, quantity: int, instead := "", title := "Empty") -> void:
	for c in detail_facts.get_children():
		detail_facts.remove_child(c)
		c.queue_free()
	detail_facts.visible = item != null
	detail_desc.visible = item != null or instead != ""
	if item == null:
		detail_name.text = title
		detail_meta.text = ""
		detail_meta.visible = false
		detail_desc.text = instead
		return
	detail_name.text = item.name
	detail_meta.visible = true
	var d := EFTItemData.of(item)
	var parts : PackedStringArray = []
	if d:
		parts.append(String(d.category).capitalize())
		if quantity > 1:
			parts.append("x%d" % quantity)
		parts.append("%.2f kg" % (d.weight_kg * maxi(quantity, 1)) + (" (%.2f each)" % d.weight_kg if quantity > 1 else ""))
		if d.value > 0:
			parts.append("NT$ %d" % d.value)
	else:
		parts.append("%.2f kg" % player.carry.settings.default_item_weight_kg)
	var fits := EquipmentPD.slot_for_item(item)
	if fits != &"" and SLOT_LABELS[fits].to_lower() != parts[0].to_lower() and item != player.equipment.data.get_item(fits):
		parts.append("goes to: " + SLOT_LABELS[fits].to_lower())
	var key := EquipmentPD.key_of(item)
	for k in EquipmentPD.QUICK_SLOTS:
		if player.equipment.quick_key(k) == key:
			parts.append("on key %d" % (k + 1))
	detail_meta.text = ",  ".join(parts)
	detail_desc.text = instead if instead != "" else item.descpription
	for f : Array in ItemFacts.of(item, get_tree()):
		var t := UILook.tag(f[0], null if f[1] == &"" else f[1] == &"good")
		(t.find_children("*", "Label", true, false)[0] as Label).add_theme_font_size_override("font_size", 15)
		detail_facts.add_child(t)
#endregion


#region Focus, slots and buttons
## Returns [inventory, index] for a COGITO slot control, or [] if it is not one of ours.
func slot_info(c: Control) -> Array:
	if c == null:
		return []
	var i : int = interface.inventory_ui.slot_array.find(c)
	if i >= 0:
		return [player.inventory_data, i]
	if interface.external_inventory_owner:
		i = interface.external_inventory_ui.slot_array.find(c)
		if i >= 0:
			return [interface.external_inventory_owner.inventory_data, i]
	return []


func _on_focus_changed(c: Control) -> void:
	if !visible or c == null:
		return
	var info := slot_info(c)
	if !info.is_empty():
		var s : InventorySlotPD = info[0].inventory_slots[info[1]] if info[1] < info[0].inventory_slots.size() else null
		_show_detail(s.inventory_item if s else null, s.quantity if s else 0)
	elif c.has_meta(&"equip_slot"):
		var sn : StringName = c.get_meta(&"equip_slot")
		var s := player.equipment.data.get_slot(sn)
		if s:
			_show_detail(s.inventory_item, s.quantity)
		else:
			_show_detail(null, 0, "Nothing here. Pick a thing up in the bag and press here to equip it.", SLOT_LABELS[sn])
	elif c.has_meta(&"quick_index"):
		var k : int = c.get_meta(&"quick_index")
		var item := item_for_key(player.equipment.quick_key(k))
		if item:
			_show_detail(item, _count(player.equipment.quick_key(k)), "On key %d. Press here to take it off the key, or with another thing in hand to put that on it." % (k + 1))
		elif _on_key(k):
			_show_detail(_on_key(k), _count(EquipmentPD.key_of(_on_key(k))), "Key %d uses what lies in place %d of the bag. Press here with a thing in hand to put that on the key." % [k + 1, k + 1])
		else:
			_show_detail(null, 0, "Pick a thing up in the bag and press here to put it on key %d." % (k + 1), "Quick slot %d" % (k + 1))


func _held() -> InventorySlotPD:
	return interface.grabbed_slot_data


func _set_held(s: InventorySlotPD) -> void:
	interface.grabbed_slot_data = s
	interface.update_grabbed_slot()


## Equipment slot pressed (click, gamepad accept, or a drag released on it).
func _on_equip_pressed(slot_name: StringName) -> void:
	var held := _held()
	if held:
		var fits := EquipmentPD.slot_for_item(held.inventory_item)
		if fits != slot_name:
			player.equipment._hint("%s doesn't go in the %s slot." % [held.inventory_item.name, SLOT_LABELS[slot_name].to_lower()])
			return
		_set_held(player.equipment.equip_held(held))
	elif player.equipment.data.get_slot(slot_name):
		player.equipment.unequip(slot_name)
	_refresh_all()
	equip_buttons[slot_name].grab_focus()


## Quick slot pressed: assigns the held item (it stays held), or clears the slot empty-handed.
func _on_quick_pressed(k: int) -> void:
	var held := _held()
	if held:
		player.equipment.bind_quick(k, held.inventory_item)
	else:
		player.equipment.bind_quick(k, null)
	quick_buttons[k].grab_focus()
	_on_focus_changed(quick_buttons[k])


## Canvas position of a mouse event (from the event itself, so it also works with injected input).
func _event_pos(event: InputEventMouse) -> Vector2:
	return get_global_transform() * (make_input_local(event) as InputEventMouse).position


func _control_under_mouse() -> Control:
	var pos := _mouse_pos
	var candidates : Array = interface.inventory_ui.slot_array.duplicate()
	if interface.external_inventory_owner:
		candidates.append_array(interface.external_inventory_ui.slot_array)
	candidates.append_array(equip_buttons.values())
	candidates.append_array(quick_buttons)
	for c in candidates:
		if is_instance_valid(c) and c.is_visible_in_tree() and c.get_global_rect().has_point(pos):
			return c
	return null


func _input(event: InputEvent) -> void:
	if !visible or player == null:
		return
	if event is InputEventMouse:
		_mouse_pos = _event_pos(event)
	# Mouse drag and drop: press on a slot picks up (COGITO), release over another slot or panel places.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var c := _control_under_mouse()
			_press_slot = c if !slot_info(c).is_empty() else null
		else:
			var from := _press_slot
			_press_slot = null
			if from and _held():
				var target := _control_under_mouse()
				if target and target != from:
					_drop_on(target)
					get_viewport().set_input_as_handled()
		return
	# Keyboard: number keys assign the focused (hovered) item to a quick slot. (On a gamepad the quick-slot
	# buttons are the D-pad, which navigates here; gamepad players use the quick-slot panel.)
	if event is InputEventKey and event.pressed and !event.echo:
		for k in QUICK_ACTIONS.size():
			if event.is_action_pressed(QUICK_ACTIONS[k]):
				var info := slot_info(get_viewport().gui_get_focus_owner())
				if !info.is_empty() and info[0] == player.inventory_data:
					var s : InventorySlotPD = info[0].inventory_slots[info[1]]
					if s:
						player.equipment.bind_quick(k, s.inventory_item)
						_on_focus_changed(get_viewport().gui_get_focus_owner())
				get_viewport().set_input_as_handled()
				return


## Places the held stack on [param target] (a slot, an equipment slot or a quick slot).
func _drop_on(target: Control) -> void:
	var info := slot_info(target)
	if !info.is_empty():
		interface.on_inventory_button_press(info[0], info[1], "inventory_move_item")
	elif target.has_meta(&"equip_slot"):
		_on_equip_pressed(target.get_meta(&"equip_slot"))
	elif target.has_meta(&"quick_index"):
		_on_quick_pressed(target.get_meta(&"quick_index"))
#endregion
