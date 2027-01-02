extends "res://tools/qa/test_case.gd"
## WP-015: loot tables (validity, determinism, empty chance, guaranteed and nested entries), lootable
## containers (search on first open, cancel, HUD bar, noise, roll on first open), item transfer,
## persistence of searched state, debug reroll, prefabs.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const TABLES := ["snacks", "kitchen", "convenience_shelf", "office_desk", "medicine_cabinet", "car_boot"]
const PREFABS := ["cabinet", "drawer_unit", "shelf", "fridge", "locker", "bag", "car_boot"]

var heard := []


func _table(name: String) -> LootTable:
	return load("res://game/items/loot_tables/%s.tres" % name) as LootTable


func _roll(t: LootTable, s: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	return t.roll(rng)


func _totals(pairs: Array) -> Dictionary:
	var d := {}
	for p in pairs:
		d[p[0]] = d.get(p[0], 0) + p[1]
	return d


func _inv_totals(inv: InventoryPD) -> Dictionary:
	var d := {}
	for s in inv.inventory_slots:
		if s:
			var id := EFTItemData.of(s.inventory_item).id
			d[id] = d.get(id, 0) + s.quantity
	return d


func _spawn(p: Node3D, prefab: String, offset: Vector3, id: String) -> LootContainer:
	var c := (load("res://game/world/objects/containers/%s.tscn" % prefab) as PackedScene).instantiate() as LootContainer
	c.container_id = id
	p.get_parent().add_child(c)
	c.global_position = p.global_position + offset
	return c


func run() -> void:
	# Tables.
	var bad := PackedStringArray()
	for n in TABLES:
		var t := _table(n)
		if t == null:
			bad.append(n + ": missing")
		else:
			bad.append_array(t.validate())
	check(bad.is_empty(), "all %d loot tables load and validate %s" % [TABLES.size(), bad])
	var kitchen := _table("kitchen")
	check(_roll(kitchen, 7) == _roll(kitchen, 7) and _roll(kitchen, 8) == _roll(kitchen, 8), "same seed, same roll (%s)" % [_roll(kitchen, 7)])
	var distinct := {}
	for s in 30:
		distinct[str(_roll(kitchen, s))] = true
	check(distinct.size() > 5, "different seeds give different rolls (%d distinct of 30)" % distinct.size())
	var med := _table("medicine_cabinet")
	var always_bandage := true
	for s in 60:
		always_bandage = always_bandage and _totals(_roll(med, s)).get(&"bandage", 0) >= 1
	check(always_bandage, "guaranteed entry: the medicine cabinet always has a bandage (60 seeds)")
	var snack_ids := [&"instant_noodles", &"canned_food", &"bottled_water"]
	var nested_hit := false
	for s in 40:
		for id in _totals(_roll(kitchen, s)):
			nested_hit = nested_hit or id in snack_ids
	check(nested_hit, "nested table: kitchen rolls include items from the snacks table")
	# Empty chance and entry chance, on tables made here.
	var e := LootEntry.new()
	e.item_id = &"duct_tape"
	var always_empty := LootTable.new()
	always_empty.entries = [e]
	always_empty.empty_chance = 1.0
	var never := LootTable.new()
	var e0 := LootEntry.new()
	e0.item_id = &"duct_tape"
	e0.chance = 0.0
	never.entries = [e0]
	var empties := 0
	for s in 50:
		if _roll(always_empty, s).is_empty() and _roll(never, s).is_empty():
			empties += 1
	check(empties == 50, "empty_chance 1 and entry chance 0 never yield items")
	var some_empty := 0
	var office := _table("office_desk")
	for s in 200:
		if _roll(office, s).is_empty():
			some_empty += 1
	check(some_empty > 40 and some_empty < 160, "office desk (empty chance 0.35) is empty in %d of 200 rolls" % some_empty)

	# Prefabs.
	var prefab_ok := true
	for n in PREFABS:
		var inst = (load("res://game/world/objects/containers/%s.tscn" % n) as PackedScene).instantiate()
		prefab_ok = prefab_ok and inst is LootContainer and inst.loot_table != null and inst.get_node_or_null("BasicInteraction") != null
		HeadlessMeshKeeper.free_offtree(inst)
	check(prefab_ok, "all 7 prefabs (cabinet, drawer unit, shelf, fridge, locker, bag, car boot) are loot containers with a table")

	# In the game.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var pic := p.player_interaction_component
	var hud := p.get_node(p.player_hud)
	var iface = hud.inventory_interface
	var bar := hud.get_node("SearchProgress") as EFTSearchProgress
	CogitoSceneManager.set_global(LootContainer.SALT_KEY, 12345)
	var fridge := _spawn(p, "fridge", Vector3(0, 0, -1.5), "qa_fridge")
	hud.connect_to_external_inventories()
	await frames(2)
	check(fridge.interaction_text == "Search" and !fridge.searched and _inv_totals(fridge.inventory_data).is_empty(),
		"new container: prompt 'Search', nothing rolled before it is opened")
	# A NoiseSystem listener next to the fridge (WP-017).
	var listener := NoiseListener.new()
	p.get_parent().add_child(listener)
	listener.global_position = fridge.global_position + Vector3(0, 1.0, 1.0)
	listener.heard.connect(func(e: NoiseEvent): if e.type == NoiseEvent.Type.SEARCH: heard.append([e.position, e.radius, e.source]))

	var expected := _totals(_roll(fridge.loot_table, fridge.loot_seed()))
	fridge.interact(pic)
	await seconds(fridge.search_time * 0.5)
	check(fridge.is_searching and bar.visible and bar.fraction() > 0.2 and bar.fraction() < 0.8 and !iface.is_inventory_open,
		"searching: HUD bar at %.0f %%, inventory not open yet" % (bar.fraction() * 100.0))
	var room := hud.get_viewport().get_visible_rect().size as Vector2
	check(absf(bar.shown_at().get_center().x - room.x * 0.5) < 3.0 and bar.shown_at().position.y > room.y * 0.5 and bar.shown_at().end.y < room.y * 0.72,
		"the bar stands under the crosshair, not in a corner (KI-139: %s in %s)" % [bar.shown_at(), room])
	check(heard.size() == 1 and is_equal_approx(heard[0][1], fridge.noise_radius), "the fridge's search makes noise (radius %.0f m) heard by noise listeners" % fridge.noise_radius)
	await wait_until(func(): return fridge.searched, fridge.search_time + 2.0)
	await frames(3)
	check(fridge.searched and !bar.visible and iface.is_inventory_open and iface.external_inventory_owner == fridge,
		"search completes: container opens in the inventory screen")
	check(_inv_totals(fridge.inventory_data) == expected, "contents match the deterministic roll %s" % [expected])

	# Transfer: Take all.
	var before := _inv_totals(p.inventory_data)
	iface.external_inventory_ui.button_take_all.pressed.emit()
	await frames(3)
	var after := _inv_totals(p.inventory_data)
	var moved := true
	for id in expected:
		moved = moved and after.get(id, 0) == before.get(id, 0) + expected[id]
	check(moved and _inv_totals(fridge.inventory_data).is_empty(), "Take all moves the loot to the player")
	hud.toggle_inventory_interface(fridge)
	await frames(3)
	check(fridge.interaction_text == "Open", "a searched container's prompt is 'Open'")
	fridge.interact(pic)
	await frames(3)
	check(iface.is_inventory_open and !fridge.is_searching, "opening it again needs no search")
	hud.toggle_inventory_interface(fridge)
	await frames(2)

	# Cancel by walking away.
	var bag := _spawn(p, "bag", Vector3(1.2, 0, 0), "qa_bag")
	hud.connect_to_external_inventories()
	await frames(2)
	bag.interact(pic)
	await frames(5)
	place_player(p, p.global_position + Vector3(0, 0, 6), p.global_position + Vector3(0, 0, 12))
	await frames(5)
	check(!bag.is_searching and !bag.searched and !bar.visible and _inv_totals(bag.inventory_data).is_empty(), "walking away cancels the search (nothing rolled)")
	place_player(p, p.global_position - Vector3(0, 0, 6), fridge.global_position)
	await frames(5)

	# Persistence: capture, change, restore.
	fridge.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 2))
	var state := CogitoSceneState.new()
	state.capture(get_tree())
	# Written to a file straight away, as a real save does (the in-memory state shares the live inventory).
	state.write_state("qa_loot", "qa_scene")
	var saved_fridge : Dictionary
	var saved_bag : Dictionary
	for s in state.saved_states:
		if String(s["node_path"]) == String(fridge.get_path()):
			saved_fridge = s
		if String(s["node_path"]) == String(bag.get_path()):
			saved_bag = s
	check(saved_fridge.get("searched") == true and saved_fridge.has("inventory_data") and saved_bag.get("searched") == false and !saved_bag.has("inventory_data"),
		"save: searched containers store contents, unsearched ones only flags (%d vs %d keys)" % [saved_fridge.size(), saved_bag.size()])
	fridge.searched = false
	for i in fridge.inventory_data.inventory_slots.size():
		fridge.inventory_data.inventory_slots[i] = null
	var loaded := CogitoSceneState.load_from_slot("qa_loot", "qa_scene")
	check(loaded != null, "scene state written and read back")
	loaded.apply(get_tree())
	await frames(2)
	check(fridge.searched and _inv_totals(fridge.inventory_data).get(&"duct_tape", 0) == 2 and fridge.interaction_text == "Open",
		"load: searched state and contents restored (searched=%s, %s, '%s')" % [fridge.searched, _inv_totals(fridge.inventory_data), fridge.interaction_text])
	var again := _totals(_roll(fridge.loot_table, fridge.loot_seed()))
	check(again == expected, "same save salt and container id give the same roll after loading")

	# Debug reroll.
	var seed0 := fridge.loot_seed()
	var n := LootContainer.reroll_all(get_tree())
	check(n >= 2 and !fridge.searched and fridge.reroll_count == 1 and fridge.loot_seed() != seed0 and _inv_totals(fridge.inventory_data).is_empty() and fridge.interaction_text == "Search",
		"debug reroll: %d containers emptied, unsearched, new seed" % n)
	fridge.search_time = 0.2
	fridge.interact(pic)
	await wait_until(func(): return fridge.searched, 3.0)
	check(_inv_totals(fridge.inventory_data) == _totals(_roll(fridge.loot_table, fridge.loot_seed())), "after a reroll the next search fills from the new seed")
	hud.toggle_inventory_interface(fridge)
	await frames(2)
	listener.queue_free()
	fridge.queue_free()
	bag.queue_free()
	DirAccess.remove_absolute(CogitoSceneState.get_file_path("qa_loot", "qa_scene"))
