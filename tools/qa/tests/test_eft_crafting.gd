extends "res://tools/qa/test_case.gd"
## WP-045: crafting. Recipes are resources; the safehouse workbench crafts from the inventory and the
## flat's storage (player first); tools are kept; missing inputs are refused (and listed); the weapon mods
## are real weapons (nailed bat: sharp, harder hitting); crafting makes noise; the menu shows every recipe
## with its needs, works for the recipe's time and pauses the player; materials are found in loot.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var pic


func _count(inv: InventoryPD, id: StringName) -> int:
	return Crafting.count(id, [inv])


func _give(inv: InventoryPD, id: StringName, n := 1) -> void:
	inv.pick_up_slot_data(ItemDatabase.make_slot(id, n))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var wb := xs.safehouse.workbench
	var ids := Crafting.recipes().map(func(r): return r.id)
	check(wb != null and wb.storages.size() == 2 and ids.size() == 6 and [&"bandage", &"wood_planks", &"nailed_bat", &"taped_cleaver", &"electrified_pipe"].all(func(i): return ids.has(i))
		and Crafting.recipes().all(func(r): return ItemDatabase.has_item(r.output) and r.inputs.keys().all(func(i): return ItemDatabase.has_item(i))),
		"6 seed recipes (bandage, planks, nailed bat, taped cleaver, electrified pipe, Kaoliang cocktail), every item known; the workbench uses the flat's 2 storages")

	var inv := p.inventory_data
	var chest := (wb.storages[0] as LootContainer).inventory_data
	# Missing inputs: refused, listed.
	var bandage := Crafting.recipe(&"bandage")
	_give(inv, &"cloth_rags", 1)
	var miss := Crafting.missing(bandage, [inv] + wb.storage_inventories())
	var refused := !wb.craft(bandage, inv)
	check(miss == {&"cloth_rags": 1} and refused and _count(inv, &"cloth_rags") == 1, "one rag short: the bandage is refused and the shortfall listed %s" % [miss])

	# Inventory + storage, player first.
	_give(chest, &"cloth_rags", 3)
	var ok := wb.craft(bandage, inv)
	check(ok and _count(inv, &"bandage") == 1 and _count(inv, &"cloth_rags") == 0 and _count(chest, &"cloth_rags") == 2,
		"with one rag in the bag and three in the chest: the bag's rag is used first, then one from the chest")

	# Planks with nails (noise), mods.
	_give(chest, &"scrap_wood", 2)
	_give(inv, &"nails", 20)
	var noises := []
	var on_noise := func(e: NoiseEvent): if e.source == wb: noises.append(e)
	NoiseSystem.noise_emitted.connect(on_noise)
	var planks := wb.craft(Crafting.recipe(&"wood_planks"), inv)
	_give(inv, &"baseball_bat", 1)
	var bat := wb.craft(Crafting.recipe(&"nailed_bat"), inv)
	NoiseSystem.noise_emitted.disconnect(on_noise)
	var nb := ItemDatabase.get_item(&"nailed_bat") as MeleeWeaponItemPD
	var base := ItemDatabase.get_item(&"baseball_bat") as MeleeWeaponItemPD
	check(planks and bat and _count(inv, &"wood_planks") == 1 and _count(inv, &"nailed_bat") == 1 and _count(inv, &"baseball_bat") == 0 and _count(inv, &"nails") == 2
		and noises.size() == 2 and nb.weapon.damage_type == DamageInfo.Type.SHARP and nb.weapon.heavy_damage > base.weapon.heavy_damage,
		"planks (2 scrap wood, 6 nails) and the nailed bat (bat + 12 nails) are made with hammering noise; the nailed bat is a sharp, harder-hitting weapon")
	_give(inv, &"chef_cleaver", 1)
	_give(inv, &"duct_tape", 2)
	_give(inv, &"metal_pipe", 1)
	_give(inv, &"batteries", 2)
	var tc := wb.craft(Crafting.recipe(&"taped_cleaver"), inv)
	var ep := wb.craft(Crafting.recipe(&"electrified_pipe"), inv)
	var tci := ItemDatabase.get_item(&"taped_cleaver") as MeleeWeaponItemPD
	var cl := ItemDatabase.get_item(&"chef_cleaver") as MeleeWeaponItemPD
	var epi := ItemDatabase.get_item(&"electrified_pipe") as MeleeWeaponItemPD
	check(tc and ep and tci.weapon.durability > cl.weapon.durability and epi.weapon.light_stagger and _count(inv, &"duct_tape") == 0,
		"taped cleaver (more durable) and electrified pipe (every hit staggers) are crafted")

	# A crafted weapon wields and hits like any weapon.
	var slot := -1
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"nailed_bat":
			slot = i
	inv.use_slot_data(slot)
	await seconds(0.8)
	var melee := p.get_node("Neck/Head/Wieldables/Melee")
	check(melee.visible and melee.get("def") == nb.weapon, "the nailed bat is wielded with its own weapon data")

	# Tools are kept: a fixture recipe needing a crowbar.
	var r := RecipeDefinition.new()
	r.id = &"qa_tool"
	r.inputs = {&"scrap_wood": 1}
	r.tools = [&"crowbar"]
	r.output = &"cloth_rags"
	_give(inv, &"scrap_wood", 1)
	var no_tool := Crafting.missing(r, [inv])
	_give(inv, &"crowbar", 1)
	var with_tool := wb.craft(r, inv)
	check(no_tool.has(&"crowbar") and with_tool and _count(inv, &"crowbar") == 1, "a tool is required but kept")

	# The menu.
	wb.interact(pic)
	await frames(3)
	var m := wb.menu
	var rows := m._list.get_children()
	var open_ok := m.is_open and p.is_showing_ui and rows.size() == 6
	_give(chest, &"cloth_rags", 2)
	m.refresh()
	var brow : Node
	for row in m._list.get_children():
		if row.name == "Recipe_bandage":
			brow = row
	var enabled := brow != null and !(brow.get_node("Craft") as Button).disabled
	var before := _count(inv, &"bandage")
	m.start(Crafting.recipe(&"bandage"))
	var mid := _count(inv, &"bandage")
	await seconds(2.6)
	check(open_ok and enabled and mid == before and _count(inv, &"bandage") == before + 1,
		"the menu lists all 6 recipes; Craft works for the recipe's 2 s, then the bandage is made")
	m.close()
	await frames(2)
	check(!m.is_open and !p.is_showing_ui, "Close leaves the workbench")

	# Materials in loot.
	var tables := {"apartment_bedroom": &"cloth_rags", "store_back_room": &"scrap_wood", "car_boot": &"scrap_wood"}
	var found := tables.keys().all(func(t): return (load("res://game/items/loot_tables/%s.tres" % t) as LootTable).entries.any(func(e): return e.item_id == tables[t]))
	check(found, "rags are found in bedrooms, scrap wood in store back rooms and car boots")
