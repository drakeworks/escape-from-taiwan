extends "res://tools/qa/test_case.gd"
## WP-035: the starting safehouse in Xinyi South (4F flat of the walk-up east of Lane A).
## New Game starts inside; fittings (bolt, bed, storage, map board, lanterns); safe zone (points and the
## player flag); the bolt locks the door from inside; storage opens without a search and survives rerolls;
## walk from Lane A up to the flat; navmesh; the bed saves (not in free roam) and storage, bolt and
## position survive save/load.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
## Per process: parallel stress runs share user:// and would see each other's saves.
var SAVE_SLOT := "qa_eft_safehouse_%d" % OS.get_process_id()

var p : EFTPlayer
var sh : SafehouseInterior


func _walk_to(target: Vector3, timeout := 5.0, tol := 0.35) -> bool:
	place_player(p, p.global_position, Vector3(target.x, p.global_position.y + 0.2, target.z))
	await frames(2)
	press("forward")
	var ok : bool = await wait_until(func(): return Vector2(p.global_position.x - target.x, p.global_position.z - target.z).length() < tol, timeout)
	release("forward")
	await frames(4)
	return ok


func _contents(c: LootContainer) -> Dictionary:
	var out := {}
	for sl in c.inventory_data.inventory_slots:
		if sl:
			var id := EFTItemData.of(sl.inventory_item).id
			out[id] = out.get(id, 0) + sl.quantity
	return out


func _storage(s: SafehouseInterior, id: String) -> LootContainer:
	for c in s.storage:
		if c.container_id == id:
			return c
	return null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SAVE_SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var pic := p.player_interaction_component
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	sh = xs.safehouse
	var y4 := sh.level(SafehouseInterior.STOREY)

	# New Game starts inside the flat, on the balcony.
	var pos := p.global_position
	check(sh.flat_rect().has_point(Vector2(pos.x, pos.z)) and absf(pos.y - 1.0 - y4) < 0.3 and p.is_on_floor(),
		"New Game starts inside the safehouse flat on 4F (%s)" % pos)
	check(SafeZone.player_is_safe(p), "the player is marked safe at the start")

	# Fittings.
	var chest := _storage(sh, "safehouse/storage")
	var fridge := _storage(sh, "safehouse/fridge")
	var board := sh.find_child("MapBoard", true, false) as Label3D
	check(sh.doors.size() == 3 and sh.lock != null and sh.bed != null and chest != null and fridge != null and board != null
		and sh.lanterns.size() == 3 and sh.safe_zone != null,
		"fittings: street, flat and Mrs. Chou's doors, bolt, bed, storage chest, fridge, map board '%s', %d lanterns, safe zone" % [board.text if board else "-", sh.lanterns.size()])

	# Safe zone: points.
	var inside := [sh.flat_point(8.0, 3.5, 1.0), sh.flat_point(9.0, 0.7, 1.0), sh.flat_point(6.0, 10.5, 1.0), sh.flat_point(1.6, 4.5, 1.0)]
	var outside := [sh.landing_point(3) + Vector3(0, 1, 0), sh.landing_point(0) + Vector3(0, 1, 0), Vector3(-38.0, 1.0, 160.0),
		Vector3(-20.0, sh.level(2) + 1.0, 158.0), Vector3(-20.0, y4 + 1.0, 150.0), Vector3(-90.0, 1.0, 158.0)]
	check(inside.all(func(q): return SafeZone.is_safe(get_tree(), q)) and !outside.any(func(q): return SafeZone.is_safe(get_tree(), q)),
		"safe zone covers the flat (rooms and balcony), not the landing, lobby, lane, 3F or the street")

	# Storage: opens without a search, never rolls, survives rerolls.
	check(chest.searched and fridge.searched and chest.interaction_text == "Open" and chest.inventory_data.inventory_slots.size() == 24
		and chest.inventory_data.inventory_slots.all(func(sl): return sl == null) and !chest.is_in_group("loot_container"),
		"storage chest: 24 empty slots, opens without a search, not a loot container")
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"green_tea", 2))
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"plasters", 1))
	fridge.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bento", 1))
	var n := LootContainer.reroll_all(get_tree())
	check(n > 50 and _contents(chest) == {&"green_tea": 2, &"plasters": 1} and _contents(fridge) == {&"bento": 1},
		"a reroll of all %d loot containers leaves the storage alone %s" % [n, _contents(chest)])

	# Bolt: from inside, on the closed door only.
	var door = sh.doors["flat"]
	place_player(p, sh.flat_point(1.6, 1.0, 1.0), Vector3(SafehouseInterior.CX1, y4 + 1.0, 156.0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	sh.lock.interact(pic)
	await seconds(0.2)
	var bolted : bool = door.is_locked and sh.lock.interaction_text == "Unbolt door"
	door.interact(pic)
	await seconds(0.8)
	check(bolted and !door.is_open, "the bolt locks the closed door; it does not open while bolted")
	place_player(p, sh.landing_point(3) + Vector3(0.6, 1.0, 0.3), Vector3(-25.0, y4 + 1.0, 156.0))
	await frames(10)
	door.interact(pic)
	await seconds(0.8)
	check(!door.is_open and door.key_hint == SafehouseLock.LOCKED_HINT, "from the landing the bolted door stays shut ('%s')" % door.key_hint)
	place_player(p, sh.flat_point(1.6, 1.0, 1.0), Vector3(SafehouseInterior.CX1, y4 + 1.0, 156.0))
	await frames(10)
	sh.lock.interact(pic)
	door.interact(pic)
	await seconds(1.0)
	var opened : bool = !door.is_locked and door.is_open
	sh.lock.interact(pic)  # open door: the bolt refuses
	check(opened and !door.is_locked, "unbolted it opens; the bolt cannot lock an open door")

	# Walk from Lane A through the street door, up the stair, into the flat.
	var street = sh.doors["street"]
	var g := SafehouseInterior.GROUND
	place_player(p, Vector3(-36.0, g + 1.0, 160.0), Vector3(-30.0, g + 1.0, 160.0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	await frames(10)
	var out_flag := SafeZone.player_is_safe(p)
	street.interact(pic)
	await seconds(1.0)
	var ok : bool = street.is_open
	for wp in [Vector3(-32.2, 0, 160.0), Vector3(-32.2, 0, 156.1), Vector3(-29.6, 0, 156.1)]:
		ok = ok and await _walk_to(wp, 5.0)
	for k in SafehouseInterior.STOREY:
		ok = ok and await _walk_to(Vector3(SafehouseInterior.CX0 + 0.75, 0, SafehouseInterior.LZ - 0.25), 4.0)
		ok = ok and await _walk_to(Vector3(SafehouseInterior.CX0 + 0.75, 0, SafehouseInterior.FZ + 0.75), 5.0)
		ok = ok and await _walk_to(Vector3(SafehouseInterior.CX1 - 0.75, 0, SafehouseInterior.FZ + 0.75), 4.0)
		ok = ok and await _walk_to(Vector3(SafehouseInterior.CX1 - 0.75, 0, SafehouseInterior.LZ - 0.5), 5.0)
	var landing_y := p.global_position.y - 1.0
	var landing_flag := SafeZone.player_is_safe(p)
	for wp in [Vector3(-27.95, 0, 156.1), Vector3(-25.4, 0, 156.1), Vector3(-25.4, 0, 157.45), Vector3(-21.0, 0, 157.45), Vector3(-21.0, 0, 159.0)]:
		ok = ok and await _walk_to(wp, 5.0)
	await frames(10)
	check(ok and absf(landing_y - y4) < 0.3 and !out_flag and !landing_flag and SafeZone.player_is_safe(p),
		"walked from Lane A up to 4F and into the flat (feet %.2f); not safe on the lane or landing, safe inside" % landing_y)

	# Navmesh.
	var map := xs.get_world_3d().navigation_map
	var probes := [sh.landing_point(0), sh.landing_point(3), sh.flat_point(8.0, 3.5), sh.flat_point(6.0, 9.0), sh.flat_point(2.0, 1.5)]
	var bad := probes.filter(func(q): return NavigationServer3D.map_get_closest_point(map, q).distance_to(q) > 0.6)
	var path := NavigationServer3D.map_get_path(map, sh.landing_point(0), sh.landing_point(3), true)
	check(bad.is_empty() and path.size() > 1 and path[path.size() - 1].distance_to(sh.landing_point(3)) < 0.6,
		"navmesh in the lobby, on the 4F landing and in the flat (living room, bedroom, hall) %s; path up the stair" % [bad])

	# Bed: no saving in free roam.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	sh.bed.save_slot = SAVE_SLOT
	var rested := []
	sh.bed.rested.connect(func(saved): rested.append(saved))
	sh.bed.interact(pic)
	GameMode.set_mode(GameMode.Mode.STORY)
	check(rested == [false] and CogitoPlayerState.load_from_slot(SAVE_SLOT) == null, "in free roam the bed does not save")

	# Bed saves; storage, bolt and position survive a load.
	door.interact(pic)  # close
	await seconds(1.0)
	sh.lock.interact(pic)
	place_player(p, sh.flat_point(6.0, 9.4, 1.0), sh.flat_point(6.0, 11.0, 1.0))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	var saved_pos := p.global_position
	sh.bed.interact(pic)
	check(rested == [false, true] and CogitoPlayerState.load_from_slot(SAVE_SLOT) != null, "the bed saves the game (slot '%s')" % SAVE_SLOT)
	chest.inventory_data.inventory_slots[0] = null
	chest.inventory_data.inventory_slots[1] = null
	sh.lock.interact(pic)
	place_player(p, Vector3(-38.0, g + 1.0, 160.0), Vector3(-30.0, g + 1.0, 160.0))
	CogitoSceneManager.load_game(SAVE_SLOT)
	await wait_until(func(): return !is_instance_valid(xs), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var sh2 := (get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth).safehouse
	var p2 := find_player()
	var c2 := _storage(sh2, "safehouse/storage")
	var f2 := _storage(sh2, "safehouse/fridge")
	check(c2 != null and _contents(c2) == {&"green_tea": 2, &"plasters": 1} and _contents(f2) == {&"bento": 1},
		"after loading: the storage keeps what was in it at the save %s %s" % [_contents(c2) if c2 else {}, _contents(f2) if f2 else {}])
	check(sh2.doors["flat"].is_locked and !sh2.doors["flat"].is_open and sh2.lock.interaction_text == "Unbolt door",
		"after loading: the door is still bolted")
	check(p2 != null and p2.global_position.distance_to(saved_pos) < 1.0 and SafeZone.player_is_safe(p2),
		"after loading: the player is back by the bed, in the safe zone")
	# The POI used by free roam points into the safehouse.
	check(SafeZone.is_safe(get_tree(), TaipeiPOIs.SAFEHOUSE_POS) and TaipeiPOIs.SAFEHOUSE_POS.distance_to(SafehouseInterior.START) < 0.01,
		"the free-roam 'safehouse' POI is the start point inside the safe zone")
	CogitoSceneManager.delete_save_slot(SAVE_SLOT)
