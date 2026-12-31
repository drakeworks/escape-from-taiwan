extends "res://tools/qa/test_case.gd"
## WP-033a: the store kit. Builds the kit test layout for both brands; checks areas, modules (sizes from
## the WP table), containers (ids, area weights, food focus), appliances, power, doors, draw calls,
## determinism; then walks into a store in the game through its door and searches a fridge.
## WP-033b: store items and tables, the outbreak state, and the FamiWay store in Xinyi South (walk in
## through the stuck doors, navmesh inside, store loot, full save/load of a placed container).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const LAYOUT := "res://game/world/stores/layouts/kit_test.tres"
const B7 := "res://game/world/stores/brands/7go.tres"
const BF := "res://game/world/stores/brands/famiway.tres"
## Where the test store floats over the region (away from buildings and cars).
const SPOT := Vector3(-60, 60, 75)
const STORE_ITEMS := [&"green_tea", &"bento", &"onigiri", &"tea_egg", &"pudding", &"plasters", &"batteries", &"butane_canister"]
const STORE_TABLES := ["store_drinks", "store_fresh", "store_snacks_household", "store_counter", "store_back_room", "store_parcel_shelf"]
const SAVE_SLOT := "qa_eft_store"


const OUTSIDE := 12   # draws more for a store that stands by itself: its sides, back and roof (StoreOutside, WP-221), seldom seen together with the inside

func _module_sizes(s: StoreInstance, type: String) -> Array:
	return s.modules.filter(func(m): return m.type == type).map(func(m): return m.size)


func _stock_count(s: StoreInstance) -> int:
	return int(s.get_node("Stock").get_meta(&"goods", 0))


func run() -> void:
	var layout := load(LAYOUT) as StoreLayout
	var b7 := load(B7) as StoreBrand
	var bf := load(BF) as StoreBrand

	# Kit, both brands (7GO as a smoke build).
	for b in [b7, bf]:
		var s := StoreBuilder.build(layout, b)
		get_tree().root.add_child(s)
		await frames(1)
		check(s is StoreInstance and s.brand == b and s.layout == layout, "%s: kit builds a StoreInstance with brand and layout" % b.display_name)
		var missing := StoreBrand.AREAS.filter(func(a): return !s.areas.has(a))
		check(missing.is_empty(), "%s: all areas defined %s" % [b.display_name, missing])
		var per_area := {}
		var ids := {}
		var weights_ok := true
		for c in s.containers():
			var a : StringName = c.get_meta(&"store_area")
			per_area[a] = per_area.get(a, 0) + 1
			ids[c.container_id] = true
			weights_ok = weights_ok and is_equal_approx(c.roll_scale, float(b.area_loot_weights.get(a, 1.0))) and c.tag_weights == b.food_focus and c.container_id.begins_with("kit_test/")
		check(StoreBrand.AREAS.all(func(a): return per_area.get(a, 0) >= 1), "%s: every area has loot containers %s" % [b.display_name, per_area])
		check(ids.size() == s.containers().size() and weights_ok, "%s: %d containers, unique stable ids, brand area weights and food focus applied" % [b.display_name, ids.size()])
		var kinds := s.appliances().map(func(a): return a.kind)
		check(&"microwave" in kinds and &"coffee" in kinds and &"kiosk" in kinds and &"atm" in kinds, "%s: microwave, coffee machine, kiosk and ATM present" % b.display_name)
		var shelves := _module_sizes(s, "shelf")
		var fridges := _module_sizes(s, "fridge")
		var sizes_ok : bool = shelves.size() >= 8 and shelves.all(func(v): return v.is_equal_approx(Vector3(1.0, 1.8, 0.4))) and fridges.size() >= 3 and fridges.all(func(v): return v.is_equal_approx(Vector3(1.2, 2.0, 0.75))) \
			and _module_sizes(s, "counter").size() == 1 and _module_sizes(s, "counter")[0].is_equal_approx(Vector3(2.5, 1.0, 0.8)) and is_equal_approx(_module_sizes(s, "door")[0].x, 2.0)
		check(sizes_ok, "%s: module sizes match the WP table (%d shelves, %d fridges, counter 2.5 x 0.8 x 1, door 2 m)" % [b.display_name, shelves.size(), fridges.size()])
		var dc := s.draw_call_estimate()
		var most := 60 + (0 if s.layout.in_building else OUTSIDE)
		check(dc < most, "%s: %d draw calls (< %d)" % [b.display_name, dc, most])
		check(_stock_count(s) > 300 and s.get_node("Stock").get_child_count() == 4, "%s: %d goods on the shelves, drawn as one mesh in full and one simply" % [b.display_name, _stock_count(s)])
		check((s.get_node_or_null("Awning") != null) == (b.sign_style == StoreBrand.SignStyle.AWNING), "%s: awning only for the awning brand" % b.display_name)
		s.queue_free()
		await frames(1)

	# Determinism: same layout, same build.
	var s1 := StoreBuilder.build(layout, bf)
	var s2 := StoreBuilder.build(layout, bf)
	check(_stock_count(s1) == _stock_count(s2) and s1.containers().map(func(c): return c.container_id) == s2.containers().map(func(c): return c.container_id),
		"same layout builds the same store (stock and container ids)")
	HeadlessMeshKeeper.free_offtree(s1)
	HeadlessMeshKeeper.free_offtree(s2)
	# Food focus: tag weights shift what a table rolls.
	var snacks := load("res://game/items/loot_tables/snacks.tres") as LootTable
	var plain := 0
	var focused := 0
	for sd in 200:
		var r := RandomNumberGenerator.new()
		r.seed = sd
		for p in snacks.roll(r):
			if p[0] == &"bottled_water": plain += 1
		r.seed = sd
		for p in snacks.roll(r, 0, 1.0, {&"drink": 6.0}):
			if p[0] == &"bottled_water": focused += 1
	check(focused > plain * 1.5, "food focus weights tagged items (water picks %d -> %d with drink x6)" % [plain, focused])

	# WP-033b: store items and tables.
	var item_ok := STORE_ITEMS.all(func(id): return ItemDatabase.has_item(id) and EFTItemData.of(ItemDatabase.get_item(id)).tags.has(&"convenience_store"))
	check(item_ok and EFTItemData.of(ItemDatabase.get_item(&"instant_noodles")).tags.has(&"noodles"), "8 store items in the database (water, noodles and painkillers already existed); noodles tagged for food focus")
	var table_errors := PackedStringArray()
	for n in STORE_TABLES:
		table_errors.append_array((load("res://game/items/loot_tables/%s.tres" % n) as LootTable).validate())
	check(table_errors.is_empty(), "6 store loot tables (one per area) validate %s" % [table_errors])
	var bento_hits := 0
	var fresh := load("res://game/items/loot_tables/store_fresh.tres") as LootTable
	var fw_hits := 0
	for sd in 300:
		var r := RandomNumberGenerator.new()
		r.seed = sd
		for pr in fresh.roll(r, 0, 1.0, b7.food_focus):
			if pr[0] == &"bento": bento_hits += 1
		r.seed = sd
		for pr in fresh.roll(r, 0, 1.0, bf.food_focus):
			if pr[0] == &"bento": fw_hits += 1
	check(bento_hits > fw_hits, "brand food focus: 7GO fresh shelves give more bento (hot meal) than FamiWay's (%d vs %d)" % [bento_hits, fw_hits])

	# Outbreak state of the kit.
	var calm := StoreBuilder.build(layout, bf)
	var hit := StoreBuilder.build(layout, bf, true)
	var looted := hit.containers().filter(func(c): return c.has_meta(&"looted"))
	check(hit.outbreak and !hit.power_on and is_equal_approx(hit.door_open, layout.stuck_door_open) and _module_sizes(hit, "fallen_shelf").size() == layout.fallen_shelves,
		"outbreak build: no power, doors stuck at %.1f, %d shelves knocked over" % [hit.door_open, _module_sizes(hit, "fallen_shelf").size()])
	check(_stock_count(hit) < _stock_count(calm) * 0.6 and looted.size() > 0 and looted.all(func(c): return c.searched), "outbreak build: stock %d of %d (with litter), %d containers already looted" % [_stock_count(hit), _stock_count(calm), looted.size()])
	check(hit.draw_call_estimate() < 60 + (0 if layout.in_building else OUTSIDE), "outbreak build: %d draw calls" % hit.draw_call_estimate())
	HeadlessMeshKeeper.free_offtree(calm)
	HeadlessMeshKeeper.free_offtree(hit)

	# In the game: a store floating over the region, entered through its door.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var pic := p.player_interaction_component
	var store := StoreBuilder.build(layout, bf)
	store.position = SPOT
	p.get_parent().add_child(store)
	await frames(5)
	var door_out := store.to_world_floor(Vector2(store.layout.door_x, 2.6), 0.1)
	# The aisle between the shelves and the counter (the counter faces the door 1.9 m inside), taken from
	# the built areas (WP-137 widened the aisles, so fixed offsets no longer land in it).
	var inside := store.to_world_floor(Vector2(_aisle_x(store), -3.5), 0.1)
	# Closed doors block.
	place_player(p, door_out + Vector3(0, 1.0, 0), inside + Vector3(0, 1.0, 0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	press("forward")
	await seconds(2.0)
	release("forward")
	var lz := store.to_local(p.global_position).z
	check(lz > -0.2, "closed sliding doors block the way (player stopped at local z %.2f)" % lz)
	# Open doors: walk in through the door, then turn into the aisle beside the counter.
	store.set_door_open(1.0)
	await frames(3)
	var just_in := store.to_world_floor(Vector2(store.layout.door_x, -1.0), 0.1)
	place_player(p, door_out + Vector3(0, 1.0, 0), just_in + Vector3(0, 1.0, 0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	press("forward")
	await wait_until(func(): return store.to_local(p.global_position).z < -0.9, 6.0)
	release("forward")
	await frames(5)
	# Along the front aisle to the counter aisle, then down it (a straight diagonal clips the counter).
	var ax := _aisle_x(store)
	var turn := store.to_world_floor(Vector2(ax, -1.35), 0.1)
	place_player(p, p.global_position, turn + Vector3(0, 1.0, 0))
	press("forward")
	await wait_until(func(): return absf(store.to_local(p.global_position).x - ax) < 0.25, 6.0)
	release("forward")
	await frames(3)
	place_player(p, p.global_position, inside + Vector3(0, 1.0, 0))
	press("forward")
	await wait_until(func(): return store.to_local(p.global_position).z < -2.5, 6.0)
	release("forward")
	lz = store.to_local(p.global_position).z
	check(lz < -2.5 and p.global_position.y > SPOT.y - 0.2, "with the doors open the player walks into the store (local z %.2f, on the floor)" % lz)

	# Search a drinks fridge.
	CogitoSceneManager.set_global(LootContainer.SALT_KEY, 777)
	var fridge : LootContainer = store.containers(&"drinks")[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = fridge.loot_seed()
	var expected := fridge.loot_table.roll(rng, 0, fridge.roll_scale, fridge.tag_weights)
	place_player(p, fridge.global_position + Vector3(0, 0, 1.6), fridge.global_position)
	await frames(3)
	fridge.search_time = 0.3
	fridge.interact(pic)
	await wait_until(func(): return fridge.searched, 3.0)
	var got := 0
	for sl in fridge.inventory_data.inventory_slots:
		if sl:
			got += sl.quantity
	var want := 0
	for pr in expected:
		want += pr[1]
	check(fridge.searched and got == want, "searching a drinks fridge fills it once from its table (%d items)" % got)
	# Containers spawned after the HUD started are not connected to it, so the search did not open the
	# inventory; close it only if it is open (toggling would open it with this soon-freed container).
	var hud := p.get_node(p.player_hud)
	if hud.inventory_interface.is_inventory_open:
		hud.toggle_inventory_interface(fridge)
		await frames(2)

	# Power and appliances.
	var hints := []
	pic.hint_prompt.connect(func(_i, t): hints.append(String(t)))
	var micro : StoreAppliance = store.appliances().filter(func(a): return a.kind == &"microwave")[0]
	micro.interact(pic)
	check(hints.size() > 0 and hints.back() == "Nothing to heat.", "powered microwave with nothing to heat (WP-115): '%s'" % [hints.back() if hints.size() else ""])
	store.set_power(false)
	micro.interact(pic)
	var sign_off : bool = (store.get_node("SignFace") as MeshInstance3D).material_override != bf.sign_material
	check(store.lights.all(func(l): return !l.visible) and store.emergency_lights.all(func(l): return l.visible) and sign_off and hints.back().ends_with("no power."),
		"power off: lights out, emergency light on, sign unlit, appliance says '%s'" % hints.back())
	store.set_power(true)
	check(store.lights.all(func(l): return l.visible) and (store.get_node("SignFace") as MeshInstance3D).material_override == bf.sign_material, "power back on restores lights and sign")
	store.queue_free()

	# WP-033b: the FamiWay store in Xinyi South (story mode: outbreak).
	var region := get_tree().current_scene
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var fw : StoreInstance = xs.store if xs else null
	check(fw != null and fw.brand == bf and fw.layout.store_id == "famiway_xinyi_south" and fw.outbreak and !fw.power_on and fw.door_open > 0.5,
		"FamiWay store placed in Xinyi South in the outbreak state (no power, doors stuck open %.2f)" % (fw.door_open if fw else 0.0))
	var tables_ok := fw.containers().all(func(c): return c.loot_table.resource_path.get_file().begins_with("store_"))
	check(fw.containers().size() == 15 and tables_ok and fw.draw_call_estimate() < 60, "15 containers on store loot tables, %d draw calls" % fw.draw_call_estimate())
	# Walk in from Lane A through the gap between the stuck doors.
	place_player(p, fw.to_world_floor(Vector2(0.0, 3.0), 1.2), fw.to_world_floor(Vector2(0.0, -1.6), 1.2))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	press("forward")
	await wait_until(func(): return fw.to_local(p.global_position).z < -1.2, 6.0)
	release("forward")
	check(fw.to_local(p.global_position).z < -1.2, "player squeezes through the stuck doors into the store (local z %.2f)" % fw.to_local(p.global_position).z)
	# Navigation reaches inside.
	await wait_until(func(): return xs.navigation.is_baked, 60.0)
	await frames(5)
	var map := xs.get_world_3d().navigation_map
	var lane := fw.to_world_floor(Vector2(0.0, 4.0), 0.0)
	var aisle := fw.to_world_floor(Vector2(_aisle_x(fw), -3.5), 0.0)
	var path := NavigationServer3D.map_get_path(map, lane, aisle, true)
	var end_gap := path[path.size() - 1].distance_to(aisle) if path.size() > 0 else 99.0
	check(path.size() > 1 and end_gap < 0.6, "navmesh path from Lane A into the store aisle (%d points, ends %.2f m from the target)" % [path.size(), end_gap])
	# Search an unsearched container: store loot.
	CogitoSceneManager.set_global(LootContainer.SALT_KEY, 4242)
	var fresh_c : LootContainer = null
	for c in fw.containers():
		if !c.searched and c.get_meta(&"store_area") in [&"drinks", &"fresh", &"snacks_household"]:
			fresh_c = c
			break
	var looted_c : LootContainer = fw.containers().filter(func(c): return c.has_meta(&"looted"))[0]
	var untouched : LootContainer = null
	for c in fw.containers():
		if !c.searched and c != fresh_c:
			untouched = c
			break
	place_player(p, fresh_c.global_position + (fresh_c.global_position - fw.to_world_floor(Vector2(1.45, -3.5), fresh_c.global_position.y)).normalized() * -1.4, fresh_c.global_position)
	fresh_c.search_time = 0.3
	fresh_c.interact(pic)
	await wait_until(func(): return fresh_c.searched, 4.0)
	var hud2 := p.get_node(p.player_hud)
	if hud2.inventory_interface.is_inventory_open:
		hud2.toggle_inventory_interface(fresh_c)
		await frames(2)
	var contents := {}
	for sl in fresh_c.inventory_data.inventory_slots:
		if sl:
			var id := EFTItemData.of(sl.inventory_item).id
			contents[id] = contents.get(id, 0) + sl.quantity
	check(fresh_c.searched, "searched '%s' (%s): %s" % [fresh_c.inventory_name, fresh_c.container_id, contents])
	check(looted_c.searched and looted_c.inventory_data.inventory_slots.all(func(sl): return sl == null) and looted_c.interaction_text == "Open", "an already-looted container opens empty (%s)" % looted_c.container_id)
	# Full save / load: the region is reloaded and the store rebuilt; containers restore by node path.
	CogitoSceneManager.delete_save_slot(SAVE_SLOT)
	CogitoSceneManager.save_game(SAVE_SLOT)
	var fresh_id := fresh_c.container_id
	var untouched_id := untouched.container_id
	var looted_id := looted_c.container_id
	CogitoSceneManager.load_game(SAVE_SLOT)
	await wait_until(func(): return !is_instance_valid(xs), 30.0)
	var region2 = await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var fw2 : StoreInstance = (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).store
	var by_id := {}
	for c in fw2.containers():
		by_id[c.container_id] = c
	var f2 : LootContainer = by_id.get(fresh_id)
	var contents2 := {}
	if f2:
		for sl in f2.inventory_data.inventory_slots:
			if sl:
				var id := EFTItemData.of(sl.inventory_item).id
				contents2[id] = contents2.get(id, 0) + sl.quantity
	check(f2 != null and f2.searched and contents2 == contents, "after save/load: the searched container keeps its contents %s" % [contents2])
	check(by_id[looted_id].searched and !by_id[untouched_id].searched and by_id[untouched_id].interaction_text == "Search", "after save/load: looted stays looted, untouched stays unsearched")
	CogitoSceneManager.delete_save_slot(SAVE_SLOT)


## Local x of the aisle between the last gondola row and the counter.
func _aisle_x(st: StoreInstance) -> float:
	var shelves : Rect2 = st.areas[&"snacks_household"]
	var counter : Rect2 = st.areas[&"counter"]
	return (shelves.end.x + counter.position.x) * 0.5
