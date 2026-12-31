extends "res://tools/qa/test_case.gd"
## WP-013: equipment slots (rules, swap, backpack bonus and slots, weight counted once), quick slots
## (consumable, wieldable, equipment, unbound COGITO fallback) and save/load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "qa_eft_equipment"
const FLASHLIGHT := "res://modules/wieldables/items/Cogito_Flashlight.tres"


func _index_of(inv: InventoryPD, key: String) -> int:
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EquipmentPD.key_of(s.inventory_item) == key:
			return i
	return -1


func _qty(inv: InventoryPD, key: String) -> int:
	var i := _index_of(inv, key)
	return inv.inventory_slots[i].quantity if i >= 0 else 0


func _clear(inv: InventoryPD) -> void:
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	inv.force_inventory_update()


## The item's id (a weapon is its own copy since WP-160, so it is compared by id, not with the database's).
func _id(item: Resource) -> StringName:
	return EFTItemData.of(item).id if item and EFTItemData.of(item) else &""


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var eq := p.equipment
	var inv := p.inventory_data
	var pic := p.player_interaction_component
	check(eq != null and eq.data.slots.size() == 8 and EquipmentPD.slot_names() == [&"melee", &"long_gun", &"sidearm", &"backpack", &"body_armour", &"light", &"top", &"gloves"],
		"EFT player has equipment slots melee, long gun, sidearm, backpack, body armour, light, top and gloves (WP-091)")
	var changes := []
	eq.equipment_changed.connect(func(sl, it): changes.append([sl, it]))
	var hints := []
	pic.hint_prompt.connect(func(_i, t): hints.append(String(t)))

	for id in [&"backpack", &"kitchen_knife", &"metal_pipe", &"canned_food", &"bandage"]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, 3))
	var w0 := p.carry.current_weight

	# Rules: food is not equipment.
	check(!eq.equip_from_inventory(_index_of(inv, "canned_food")) and _index_of(inv, "canned_food") >= 0, "non-equipment (canned food) cannot be equipped")

	# Backpack through the inventory's "use": +6 slots, +10 kg, weight counted once.
	inv.use_slot_data(_index_of(inv, "backpack"))
	check(eq.data.get_item(&"backpack") == ItemDatabase.get_item(&"backpack") and _index_of(inv, "backpack") == -1, "using the backpack in the inventory equips it")
	check(inv.inventory_slots.size() == 18 and p.carry.limit_kg() == 30.0, "backpack adds 6 slots (%d) and 10 kg capacity (limit %.0f)" % [inv.inventory_slots.size(), p.carry.limit_kg()])
	check(is_equal_approx(p.carry.current_weight, w0), "equipped items are counted once in the weight (%.2f = %.2f)" % [p.carry.current_weight, w0])
	check(!changes.is_empty() and changes.back()[0] == &"backpack", "equipment_changed(backpack, item) emitted")

	# Melee: knife, then pipe swaps the knife back into the inventory.
	check(eq.equip_from_inventory(_index_of(inv, "kitchen_knife")) and _id(eq.data.get_item(&"melee")) == &"kitchen_knife", "knife equipped in the melee slot")
	var pipe_index := _index_of(inv, "metal_pipe")
	check(eq.equip_from_inventory(pipe_index) and _id(eq.data.get_item(&"melee")) == &"metal_pipe" and _index_of(inv, "kitchen_knife") == pipe_index,
		"equipping the pipe swaps the knife back into the pipe's inventory slot")
	check(is_equal_approx(p.carry.current_weight, w0), "weight unchanged by equipping and swapping (%.2f)" % p.carry.current_weight)

	# Unequip the backpack: items in the extra slots move into free slots.
	var tape := ItemDatabase.make_slot(&"duct_tape", 1)
	inv.inventory_slots[15] = tape
	inv.force_inventory_update()
	check(eq.unequip(&"backpack") and inv.inventory_slots.size() == 12 and inv.inventory_slots.has(tape) and _index_of(inv, "backpack") >= 0 and p.carry.limit_kg() == 20.0,
		"unequipping the backpack returns it, keeps items from the extra slots, back to 12 slots and 20 kg")
	# ...but not when the items would not fit.
	inv.use_slot_data(_index_of(inv, "backpack"))
	for i in inv.inventory_slots.size():
		if inv.inventory_slots[i] == null:
			inv.inventory_slots[i] = ItemDatabase.make_slot(&"duct_tape", 1)
	inv.force_inventory_update()
	check(!eq.unequip(&"backpack") and eq.data.get_item(&"backpack") != null and inv.inventory_slots.size() == 18 and hints.back().begins_with("No room"),
		"unequipping is refused with a hint when the extra slots' items would not fit")
	for i in inv.inventory_slots.size():
		if inv.inventory_slots[i] and EquipmentPD.key_of(inv.inventory_slots[i].inventory_item) == "duct_tape":
			inv.inventory_slots[i] = null
	inv.force_inventory_update()

	# Quick slot 1 bound to bandages: the real key uses one.
	var health := p.get_attribute("health") as CogitoAttribute
	health.subtract(40)
	eq.bind_quick(0, ItemDatabase.get_item(&"bandage"))
	var b0 := _qty(inv, "bandage")
	# Inventory slot 1 holds something else, which COGITO's hotbar would use if it also saw the key.
	inv.inventory_slots[0] = ItemDatabase.make_slot(&"painkillers", 2)
	inv.force_inventory_update()
	await tap("quickslot_1")
	await frames(3)
	check(_qty(inv, "bandage") == b0 - 1, "quick slot 1 (bound to bandages) uses one (%d -> %d)" % [b0, _qty(inv, "bandage")])
	check(inv.inventory_slots[0] != null and inv.inventory_slots[0].quantity == 2, "a bound quick slot consumes the key: COGITO's hotbar does not also use inventory slot 1")
	inv.inventory_slots[0] = null
	inv.force_inventory_update()

	# Quick slot 2 bound to the flashlight (COGITO wieldable): wields it, again puts it away.
	var fl := load(FLASHLIGHT) as WieldableItemPD
	var fs := InventorySlotPD.new()
	fs.inventory_item = fl
	fs.quantity = 1
	inv.pick_up_slot_data(fs)
	eq.bind_quick(1, fl)
	await tap("quickslot_2")
	await seconds(1.5)
	check(pic.is_wielding and pic.equipped_wieldable_item == fl, "quick slot 2 wields the flashlight")
	await tap("quickslot_2")
	await seconds(1.5)
	check(!pic.is_wielding, "pressing it again puts the flashlight away")

	# Quick slot 3 bound to the equipped pipe: the pipe is a melee weapon since WP-018, so it is wielded
	# (equipped non-wieldable equipment reports "already equipped": the stab vest below).
	eq.bind_quick(2, ItemDatabase.get_item(&"metal_pipe"))
	var wielded_pipe := eq.use_quick(2)
	await seconds(1.0)
	check(wielded_pipe and pic.is_wielding and pic.equipped_wieldable_item == eq.data.get_item(&"melee") and _id(pic.equipped_wieldable_item) == &"metal_pipe", "a quick slot bound to the equipped melee weapon wields it")
	eq.use_quick(2)
	await seconds(1.0)
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"stab_vest", 1))
	eq.equip_from_inventory(_index_of(inv, "stab_vest"))
	eq.bind_quick(2, ItemDatabase.get_item(&"stab_vest"))
	check(!eq.use_quick(2) and hints.back().ends_with("already equipped."), "a quick slot bound to equipped non-wieldable equipment reports it")
	eq.unequip(&"body_armour")
	# Quick slot 3 is still the vest's, which is in the inventory now: pressing puts it on.
	await tap("quickslot_3")
	await frames(3)
	check(_id(eq.data.get_item(&"body_armour")) == &"stab_vest" and _index_of(inv, "stab_vest") < 0, "a quick slot bound to equipment in the inventory equips it")
	eq.unequip(&"body_armour")
	eq.equip_from_inventory(_index_of(inv, "kitchen_knife"))
	eq.bind_quick(2, ItemDatabase.get_item(&"kitchen_knife"))
	# Binding moves: the same item bound to another slot clears the old binding.
	eq.bind_quick(3, ItemDatabase.get_item(&"kitchen_knife"))
	check(eq.quick_key(2) == "" and eq.quick_key(3) == "kitchen_knife", "an item is bound to one quick slot only")

	# Unbound quick slot keeps COGITO's hotbar behaviour (inventory slot 3).
	eq.bind_quick(2, null)
	inv.inventory_slots[2] = ItemDatabase.make_slot(&"painkillers", 3)
	inv.force_inventory_update()
	health.subtract(20)
	await tap("quickslot_3")
	await frames(3)
	check(inv.inventory_slots[2] != null and inv.inventory_slots[2].quantity == 2, "an unbound quick slot uses inventory slot 3 as in COGITO (painkillers 3 -> %d)" % (inv.inventory_slots[2].quantity if inv.inventory_slots[2] else 0))

	# Save / load.
	var wsave := p.carry.current_weight
	CogitoSceneManager.save_game(SLOT)
	eq.unequip(&"melee")
	eq.bind_quick(0, null)
	CogitoSceneManager.load_game(SLOT)
	await frames(20)
	p = find_player() as EFTPlayer
	eq = p.equipment
	check(eq.data.get_item(&"backpack") == ItemDatabase.get_item(&"backpack") and _id(eq.data.get_item(&"melee")) == &"kitchen_knife",
		"after loading: backpack and knife equipped")
	check(p.inventory_data.inventory_slots.size() == 18 and p.carry.limit_kg() == 30.0 and is_equal_approx(p.carry.current_weight, wsave),
		"after loading: 18 slots, 30 kg limit, weight %.2f (%.2f)" % [p.carry.current_weight, wsave])
	check(eq.quick_key(0) == "bandage" and eq.quick_key(1) == FLASHLIGHT and eq.quick_key(3) == "kitchen_knife", "after loading: quick-slot bindings restored")
	check((p.inventory_data as EFTInventoryPD).equipment == eq, "after loading: the loaded inventory is bound to the equipment")
	CogitoSceneManager.delete_save_slot(SLOT)
