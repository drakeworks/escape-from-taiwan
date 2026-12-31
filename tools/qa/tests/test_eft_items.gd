extends "res://tools/qa/test_case.gd"
## WP-011: item schema (EFTItemData as item metadata), ItemDatabase, seed items in the EFT player's
## inventory, pickups and drops, and saving/loading.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SEED := [&"canned_food", &"bottled_water", &"instant_noodles", &"bandage", &"painkillers",
	&"kitchen_knife", &"metal_pipe", &"ammo_9mm", &"duct_tape", &"backpack"]
const SLOT := "qa_eft_items"


func _count(inv: InventoryPD, id: StringName) -> int:
	var n := 0
	for s in inv.inventory_slots:
		if s and s.inventory_item and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func run() -> void:
	# ---------------------------------------------------------------- database
	ItemDatabase.reload()
	check(ItemDatabase.errors.is_empty(), "item database loads without errors %s" % [ItemDatabase.errors])
	var missing := SEED.filter(func(id): return !ItemDatabase.has_item(id))
	check(missing.is_empty() and ItemDatabase.ids().size() >= SEED.size(), "all 10 seed items present (missing %s)" % [missing])
	var bad := []
	for id in ItemDatabase.ids():
		var item := ItemDatabase.get_item(id)
		var d := EFTItemData.of(item)
		var file_ok := item.resource_path.get_file().get_basename() == String(id)
		if !(EFTItemData.is_valid_id(d.id) and file_ok and EFTItemData.CATEGORIES.has(d.category) and d.weight_kg > 0.0
				and d.value >= 0 and item.icon != null and item.name != "" and ResourceLoader.exists(item.drop_scene)
				and item.resource_path.get_base_dir().get_file() == String(d.category)):
			bad.append(id)
	check(bad.is_empty(), "every item: snake_case id = file name, valid category = folder, weight, value, icon, name, pickup scene (bad %s)" % [bad])
	check(ItemDatabase.all_in_category(&"medical").size() >= 2 and ItemDatabase.all_in_category(&"food").size() >= 2, "lookup by category")
	check(ItemDatabase.get_item(&"bandage") is ConsumableItemPD and ItemDatabase.get_item(&"ammo_9mm") is AmmoItemPD, "items keep their COGITO classes")
	check(EFTItemData.of(load("res://modules/inventory/Items/Cogito_HealthPotion.tres")) == null, "COGITO demo items stay untouched (no EFT data)")

	# Validation: a duplicate id and an invalid id are rejected.
	var dup := InventoryItemPD.new()
	var dd := EFTItemData.new()
	dd.id = &"canned_food"
	dup.set_meta(&"eft", dd)
	ResourceSaver.save(dup, "user://qa_dup_item.tres")
	var badid := InventoryItemPD.new()
	var bd := EFTItemData.new()
	bd.id = &"Bad Id"
	badid.set_meta(&"eft", bd)
	ResourceSaver.save(badid, "user://qa_bad_item.tres")
	ItemDatabase._add("user://qa_dup_item.tres")
	ItemDatabase._add("user://qa_bad_item.tres")
	var errs := "\n".join(ItemDatabase.errors)
	check(errs.contains("duplicate id 'canned_food'") and errs.contains("invalid id 'Bad Id'"), "duplicate and invalid ids are rejected")
	ItemDatabase.reload()
	DirAccess.remove_absolute("user://qa_dup_item.tres")
	DirAccess.remove_absolute("user://qa_bad_item.tres")

	# ---------------------------------------------------------------- in the game
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var inv := p.inventory_data
	var added := 0
	for id in SEED:
		if inv.pick_up_slot_data(ItemDatabase.make_slot(id, 2)):
			added += 1
	check(added == SEED.size(), "every seed item fits in the EFT inventory (%d)" % added)
	check(_count(inv, &"bandage") == 2 and _count(inv, &"kitchen_knife") == 1, "stackable items stack, non-stackable are clamped to 1")
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"ammo_9mm", 99))
	check(_count(inv, &"ammo_9mm") == 32, "ammo stacks up to its stack size (%d)" % _count(inv, &"ammo_9mm"))

	# Using a consumable.
	var health := p.get_attribute("health") as CogitoAttribute
	health.subtract(30)
	var h0 := health.value_current
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"bandage":
			inv.use_slot_data(i)
			break
	check(health.value_current > h0 and _count(inv, &"bandage") == 1, "using a bandage heals and consumes one (%.0f -> %.0f)" % [h0, health.value_current])

	# Pickup spawned from the database, picked up through the interaction.
	var spot := Vector3(-40, XinyiSouthBuilder.GROUND + 0.3, 140)
	var pick := ItemDatabase.spawn_pickup(&"painkillers", 3, region, spot)
	check(pick != null, "database spawns a pickup")
	await seconds(0.8)
	var before := _count(inv, &"painkillers")
	place_player(p, pick.global_position + Vector3(0, 0.9, 0.5), pick.global_position)
	await frames(10)
	place_player(p, p.global_position, pick.global_position)
	await frames(6)
	tap("interact")
	await frames(5)
	check(_count(inv, &"painkillers") == before + 3 and !is_instance_valid(pick), "picking it up adds 3 painkillers (%d -> %d)" % [before, _count(inv, &"painkillers")])

	# Dropping from the inventory spawns the generic pickup with the same item.
	var hud := region.get_node("Player_HUD")
	var drop_slot := ItemDatabase.make_slot(&"duct_tape", 1)
	var drop_parent : Node = hud.get_parent()
	var n_before := drop_parent.get_child_count()
	hud._on_inventory_interface_drop_slot_data(drop_slot)
	await frames(3)
	var dropped := drop_parent.get_child(drop_parent.get_child_count() - 1)
	var pc := dropped.find_children("*", "PickupComponent", true, false)
	check(drop_parent.get_child_count() > n_before and dropped.name.begins_with("GenericItemPickup") and pc.size() == 1 and (pc[0] as PickupComponent).slot_data.inventory_item == ItemDatabase.get_item(&"duct_tape"),
		"dropping an item spawns the generic pickup carrying it")

	# Save and load keep the items and their EFT data.
	var snapshot := {}
	for id in SEED:
		snapshot[id] = _count(inv, id)
	CogitoSceneManager.save_game(SLOT)
	for i in inv.inventory_slots.size():
		inv.inventory_slots[i] = null
	CogitoSceneManager.load_game(SLOT)
	await frames(20)
	p = find_player() as EFTPlayer
	var diff := []
	for id in SEED:
		if _count(p.inventory_data, id) != snapshot[id]:
			diff.append("%s %d!=%d" % [id, _count(p.inventory_data, id), snapshot[id]])
	check(diff.is_empty(), "inventory restored from the save with EFT data intact %s" % [diff])
	CogitoSceneManager.delete_save_slot(SLOT)
