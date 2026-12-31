extends "res://tools/qa/test_case.gd"
## WP-014: EFT inventory screen. Open/close, weight bar, detail panel, equip/unequip and quick-slot
## assignment from the UI (gamepad buttons and keyboard), gamepad focus navigation, container
## transfer (gamepad, mouse drag, single item, take all), hotbar showing bound quick slots.
## With QA_SHOT_DIR set (and a renderer), saves a screenshot of the screen with a container open.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const CONTAINER := "res://modules/inventory/prefabs/container.tscn"

var p : EFTPlayer
var hud : Node
var iface : Control
var screen : EFTInventoryScreen


func _joy(button: int) -> void:
	for pressed in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = pressed
		send(e)
		await frames(2)


func _mouse(pos: Vector2, button: int, pressed: bool) -> void:
	var m := InputEventMouseMotion.new()
	m.position = pos
	m.global_position = pos
	send(m)
	await frames(1)
	if button >= 0:
		var b := InputEventMouseButton.new()
		b.position = pos
		b.global_position = pos
		b.button_index = button
		b.pressed = pressed
		send(b)
		await frames(2)


func _focus(c: Control) -> void:
	c.grab_focus()
	await frames(2)


func _index(inv: InventoryPD, id: StringName) -> int:
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _qty(inv: InventoryPD, id: StringName) -> int:
	var n := 0
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _slot(i: int) -> Control:
	return iface.inventory_ui.slot_array[i]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	hud = p.get_node(p.player_hud)
	iface = hud.inventory_interface
	screen = iface.get_node("EFTInventoryScreen") as EFTInventoryScreen
	var inv := p.inventory_data
	for id in [&"bandage", &"canned_food", &"backpack", &"kitchen_knife"]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, 3 if id == &"bandage" else 2))

	# Open.
	await tap("inventory")
	await frames(5)
	check(screen.visible and iface.is_inventory_open, "inventory key opens the EFT screen")
	check(iface.inventory_ui.get_parent() == screen.col_mid and iface.inventory_ui.grid_container.columns == 6 and iface.external_inventory_ui.get_parent() == screen.col_right,
		"COGITO's grids are laid out in the EFT screen (6 columns)")
	check(screen.weight_label.text.begins_with("%.1f / 20.0 kg" % p.carry.current_weight) and screen.weight_bar.value == p.carry.current_weight,
		"weight bar shows %s" % screen.weight_label.text)
	check(screen.equip_buttons.size() == 8 and screen.quick_buttons.size() == 4, "equipment panel (8 slots) and quick-slot panel (4)")

	# Detail panel.
	var bi := _index(inv, &"bandage")
	await _focus(_slot(bi))
	var bandage := ItemDatabase.get_item(&"bandage")
	check(screen.detail_name.text == bandage.name and "Medical" in screen.detail_meta.text and "kg" in screen.detail_meta.text and "x3" in screen.detail_meta.text,
		"detail panel: %s | %s" % [screen.detail_name.text, screen.detail_meta.text])
	check(!iface.info_panel.visible, "COGITO's floating info panel is replaced")

	# Gamepad: pick up the bandages (B), assign to quick slot 1 (A on the quick-slot button), put them back.
	await _joy(JOY_BUTTON_B)
	check(iface.grabbed_slot_data != null and iface.grabbed_slot_data.inventory_item == bandage, "gamepad B picks up the focused stack")
	await _focus(screen.quick_buttons[0])
	await _joy(JOY_BUTTON_A)
	check(p.equipment.quick_key(0) == "bandage" and iface.grabbed_slot_data != null, "gamepad A on quick slot 1 assigns the held item (still held)")
	check(screen.quick_buttons[0].text.begins_with("1  " + bandage.name), "quick-slot panel shows %s" % screen.quick_buttons[0].text)
	await _focus(_slot(bi))
	await _joy(JOY_BUTTON_B)
	check(iface.grabbed_slot_data == null and _qty(inv, &"bandage") == 3, "gamepad B puts the stack back")
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 1))   # 0249: a thing without a use of its own was a script error
	var tape := _index(inv, &"duct_tape")
	inv.use_slot_data(tape)
	check(_qty(inv, &"duct_tape") == 1, "using a roll of tape by itself does nothing but say so")
	inv.inventory_slots[tape] = null
	inv.inventory_updated.emit(inv)

	# Gamepad: equip the backpack from the UI, then unequip it empty-handed.
	await _focus(_slot(_index(inv, &"backpack")))
	await _joy(JOY_BUTTON_B)
	await _focus(screen.equip_buttons[&"backpack"])
	await _joy(JOY_BUTTON_A)
	await frames(3)
	check(p.equipment.data.get_item(&"backpack") != null and iface.grabbed_slot_data == null and inv.inventory_slots.size() == 18 and iface.inventory_ui.slot_array.size() == 18,
		"holding the backpack and pressing the backpack slot equips it (grid now %d slots)" % iface.inventory_ui.slot_array.size())
	check("Day Backpack" in screen.equip_buttons[&"backpack"].text and screen.weight_label.text.contains("/ 30.0 kg"), "equipment panel and weight bar update (%s)" % screen.weight_label.text)
	await _focus(screen.equip_buttons[&"backpack"])
	await _joy(JOY_BUTTON_A)
	await frames(3)
	check(p.equipment.data.get_item(&"backpack") == null and _index(inv, &"backpack") >= 0 and iface.inventory_ui.slot_array.size() == 12, "pressing an equipped slot empty-handed unequips it")

	# Wrong slot is refused; the right one equips.
	await _focus(_slot(_index(inv, &"kitchen_knife")))
	await _joy(JOY_BUTTON_B)
	await _focus(screen.equip_buttons[&"backpack"])
	await _joy(JOY_BUTTON_A)
	check(iface.grabbed_slot_data != null and p.equipment.data.get_item(&"backpack") == null, "the knife is refused by the backpack slot and stays held")
	await _focus(screen.equip_buttons[&"melee"])
	await _joy(JOY_BUTTON_A)
	check(iface.grabbed_slot_data == null and EFTItemData.of(p.equipment.data.get_item(&"melee")).id == &"kitchen_knife", "...and equipped in the melee slot")

	# Keyboard: hover an item and press 2.
	await _focus(_slot(_index(inv, &"canned_food")))
	var k2 := InputEventKey.new()
	k2.physical_keycode = KEY_2
	k2.keycode = KEY_2
	k2.pressed = true
	send(k2)
	await frames(2)
	k2 = k2.duplicate()
	k2.pressed = false
	send(k2)
	await frames(3)
	check(p.equipment.quick_key(1) == "canned_food", "keyboard: hovered item + 2 assigns quick slot 2")

	# Gamepad focus navigation reaches the side panels.
	await _focus(_slot(0))
	var left := InputEventAction.new()
	left.action = &"ui_left"
	left.pressed = true
	send(left)
	await frames(2)
	var fo := get_viewport().gui_get_focus_owner()
	check(fo != null and (fo.has_meta(&"equip_slot") or fo.has_meta(&"quick_index")), "ui_left from the first slot moves focus to the side panels (%s)" % [fo.name if fo else "none"])

	# Weight bar follows burden.
	for i in 6:
		inv.pick_up_slot_data(ItemDatabase.make_slot(&"metal_pipe", 1))
	await frames(2)
	check(screen.weight_label.text.contains("Burdened"), "weight bar shows the burdened state (%s)" % screen.weight_label.text)
	for i in inv.inventory_slots.size():
		if inv.inventory_slots[i] and EFTItemData.of(inv.inventory_slots[i].inventory_item).id == &"metal_pipe":
			inv.inventory_slots[i] = null
	inv.force_inventory_update()

	# Close.
	await tap("inventory")
	await frames(3)
	check(!screen.visible and !iface.is_inventory_open, "inventory key closes the screen")
	var bar_slots : Array = iface.hot_bar_inventory.h_box_container.get_children().filter(func(c): return !c.is_queued_for_deletion())
	check(bar_slots.size() == 4 and bar_slots[0].item_data == bandage and bar_slots[1].item_data == ItemDatabase.get_item(&"canned_food"),
		"the HUD hotbar shows the bound quick-slot items")

	# Container: open it with the player inventory.
	var box := (load(CONTAINER) as PackedScene).instantiate()
	var box_inv := InventoryPD.new()
	box_inv.inventory_slots.resize(8)
	box.inventory_data = box_inv
	box.inventory_name = "Crate"
	p.get_parent().add_child(box)
	box.global_position = p.global_position + Vector3(0, 0, -2)
	await frames(2)
	hud.toggle_inventory_interface(box)
	await frames(5)
	check(screen.visible and iface.external_inventory_ui.visible and iface.external_inventory_ui.slot_array.size() == 8, "container opens in the right-hand panel")

	# Gamepad transfer to the container.
	var ci := _index(inv, &"canned_food")
	await _focus(_slot(ci))
	await _joy(JOY_BUTTON_B)
	await _focus(iface.external_inventory_ui.slot_array[0])
	await _joy(JOY_BUTTON_B)
	check(_qty(box_inv, &"canned_food") == 2 and _qty(inv, &"canned_food") == 0, "gamepad: canned food moved into the container")
	check(get_viewport().gui_get_focus_owner() == iface.external_inventory_ui.slot_array[0], "focus stays in the container panel after placing")

	# Mouse drag back to an empty player slot.
	var free := inv.inventory_slots.find(null)
	var from_pos : Vector2 = iface.external_inventory_ui.slot_array[0].get_global_rect().get_center()
	var to_pos : Vector2 = _slot(free).get_global_rect().get_center()
	await _mouse(from_pos, MOUSE_BUTTON_LEFT, true)
	await _mouse((from_pos + to_pos) * 0.5, -1, false)
	await _mouse(to_pos, MOUSE_BUTTON_LEFT, false)
	await frames(3)
	check(iface.grabbed_slot_data == null and inv.inventory_slots[free] != null and EFTItemData.of(inv.inventory_slots[free].inventory_item).id == &"canned_food" and _qty(box_inv, &"canned_food") == 0,
		"mouse: dragging from the container to slot %d moves the stack back" % (free + 1))

	# Single item: pick up the bandages, place one in the container (A = place one), put the rest back.
	bi = _index(inv, &"bandage")
	await _focus(_slot(bi))
	await _joy(JOY_BUTTON_B)
	await _focus(iface.external_inventory_ui.slot_array[1])
	await _joy(JOY_BUTTON_A)
	check(_qty(box_inv, &"bandage") == 1 and iface.grabbed_slot_data != null and iface.grabbed_slot_data.quantity == 2, "placing a single item into the container (1 placed, 2 held)")
	await _focus(_slot(bi))
	await _joy(JOY_BUTTON_B)
	check(_qty(inv, &"bandage") == 2 and iface.grabbed_slot_data == null, "the rest goes back")

	# Take all.
	iface.external_inventory_ui.button_take_all.pressed.emit()
	await frames(3)
	check(_qty(inv, &"bandage") == 3 and _qty(box_inv, &"bandage") == 0, "Take all moves the container's items to the player")

	# Screenshot (only with a renderer).
	var shot_dir := OS.get_environment("QA_SHOT_DIR")
	if shot_dir != "" and DisplayServer.get_name() != "headless":
		box_inv.pick_up_slot_data(ItemDatabase.make_slot(&"instant_noodles", 4))
		box_inv.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 2))
		p.equipment.bind_quick(2, ItemDatabase.get_item(&"kitchen_knife"))
		await _focus(_slot(_index(inv, &"bandage")))
		await seconds(0.5)
		var img := get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(shot_dir)
		img.save_png(shot_dir.path_join("inventory_ui.png"))
		print("screenshot saved")

	hud.toggle_inventory_interface(box)
	await frames(3)
	check(!screen.visible and !box.is_open, "closing with a container open closes both")
	box.queue_free()
