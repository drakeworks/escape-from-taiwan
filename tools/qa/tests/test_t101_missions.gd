extends "res://tools/qa/test_case.gd"
## WP-050: loot and missions in Taipei 101 (story mode). Streamed floors get containers at navmesh spots
## chosen from the floor key (the same spots every time) and fixed props: the lobby security desk (Sky
## Lobby keycard) and a note, the 35F concierge desk (Observatory keycard), the 2F mall pharmacy cabinet,
## the 89F radio. A searched container keeps its contents when its floor unloads and reloads, and across
## a save and load. "Mall pharmacy" (kiosk board) and "Radio on 89F" (the note) complete by script; the
## generator step counts only when the generator actually starts, not a dry try (WP-126).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_t101_missions_%d" % OS.get_process_id()

var p : EFTPlayer
var pic : Node
var streamer : T101FloorStreamer
var loot : T101FloorLoot
var mm : Node


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _at(key: String, pos: Vector3) -> bool:
	p.set_physics_process(false)
	p.velocity = Vector3.ZERO
	p.global_position = pos
	return await wait_until(func(): return loot.placed.has(key), 40.0)


func _box(key: String, n: int) -> LootContainer:
	for c in loot.containers_of(key):
		if is_instance_valid(c) and c.container_id == "t101/%s/%d" % [key, n]:
			return c
	return null


## Moves everything in [param c] with id [param id] to the player.
func _take(c: LootContainer, id: StringName) -> int:
	var n := 0
	for i in c.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = c.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, s.quantity))
			n += s.quantity
			c.inventory_data.inventory_slots[i] = null
	return n


func _ids(c: LootContainer) -> Array:
	var out := []
	for s in c.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			out.append(EFTItemData.of(s.inventory_item).id)
	return out


func _interact(obj: Node) -> void:
	var comp : Node = obj.find_children("*", "InteractionComponent", false, false)[0]
	obj.interact(pic)
	mm._on_interaction(comp, "interact")


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	pic = p.player_interaction_component
	mm = get_node("/root/MissionManager")
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	loot = T101FloorLoot.find(get_tree())
	check(loot != null and mm.definition(&"t101_radio") != null and mm.definition(&"t101_pharmacy") != null and &"t101_pharmacy" in StoreKiosk.BOARD_MISSIONS,
		"floor loot is on; both Taipei 101 missions exist; the pharmacy request is on the kiosk board")

	# Lobby: security desk with the Sky Lobby keycard, the note.
	var y1 := T101Spec.elevation(1)
	var ok := await _at("T:1", Vector3(20.0, y1 + 1.0, 20.0))
	var desk := _box("T:1", 10)
	var note := (streamer.loaded["T:1"] as Node).find_child("RadioNote", true, false)
	var map := p.get_world_3d().navigation_map
	var reach := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, Vector3(20.0, y1, 20.0)), NavigationServer3D.map_get_closest_point(map, desk.global_position) if desk else Vector3.ZERO, true)
	check(ok and desk and desk.guaranteed_items.has(&"keycard_skylobby") and note != null and reach.size() >= 2 and absf(desk.global_position.y - y1) < 0.1,
		"the lobby has a security desk (Sky Lobby keycard), standing on the floor and reachable on the navmesh, and a note")
	# Deterministic spots.
	var spots := loot.containers_of("T:1").map(func(c): return c.global_position)

	# Radio mission starts from the note.
	_interact(note)
	check(mm.is_active(&"t101_radio"), "reading the note starts \"Radio on 89F\"")

	# Pharmacy: board start, the 2F cabinet, collect.
	mm.start(&"t101_pharmacy")
	var at := T101Mall.ATRIUM
	var y2 := T101Spec.elevation(2)
	ok = await _at("P:2", Vector3(at.position.x + 20.0, y2 + 1.0, at.position.y - 4.0))
	var cab := _box("P:2", 10)
	cab._finish_search()
	var ids := _ids(cab)
	var kits := _take(cab, &"first_aid_kit")
	var av := _take(cab, &"antiviral_injector")
	await frames(5)
	check(ok and kits >= 2 and av >= 1 and mm.is_completed(&"t101_pharmacy") and mm.has_flag("t101_pharmacy_done"),
		"the 2F pharmacy cabinet holds first aid kits and an antiviral (%s); taking them completes the request" % [ids])
	var left := _ids(cab)

	# Unload and reload: the cabinet keeps its state.
	await _at("T:33", Vector3(24.0, T101Spec.elevation(33) + 1.0, 6.0))
	await wait_until(func(): return !streamer.is_loaded("P:2"), 15.0)
	await frames(3)
	ok = await _at("P:2", Vector3(at.position.x + 20.0, y2 + 1.0, at.position.y - 4.0))
	var cab2 := _box("P:2", 10)
	check(ok and cab2 != cab and cab2.searched and _ids(cab2) == left, "after 2F unloads and loads again the cabinet is still searched, without what was taken (%s)" % [_ids(cab2)])

	# Save and load: same.
	place_player(p, Vector3(at.position.x + 20.0, y2 + 1.0, at.position.y - 4.0), Vector3(at.position.x + 30.0, y2 + 1.0, at.position.y - 4.0))
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): var l := T101FloorLoot.find(get_tree()); return l != null and l != loot, 40.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	loot = T101FloorLoot.find(get_tree())
	ok = await _at("P:2", Vector3(at.position.x + 20.0, y2 + 1.0, at.position.y - 4.0))
	var cab3 := _box("P:2", 10)
	check(ok and cab3 and cab3.searched and _ids(cab3) == left, "after a save and load the cabinet is still searched, without what was taken")

	# Radio: power, then the 89F radio.
	var acc := T101Access.find(get_tree())
	_interact(acc.generator)   # dry: no fuel yet
	var dry_done : bool = mm.is_objective_done(&"t101_radio", &"power")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"fuel_can", 1))
	_interact(acc.generator)
	var power_done : bool = mm.is_objective_done(&"t101_radio", &"power")
	var y35 := T101Spec.elevation(35)
	ok = await _at("T:35", Vector3(20.0, y35 + 1.0, 18.0))
	var concierge := _box("T:35", 10)
	ok = ok and await _at("T:89", Vector3(15.0, T101Spec.elevation(89) + 1.0, 15.0))
	var radio := (streamer.loaded["T:89"] as Node).find_child("EmergencyRadio", true, false)
	_interact(radio)
	await frames(3)
	check(ok and !dry_done and power_done and concierge and concierge.guaranteed_items.has(&"keycard_observatory") and mm.is_completed(&"t101_radio") and mm.has_flag("m3_radio_contact"),
		"trying the dry generator does not count; starting the B2 generator and using the 89F radio complete \"Radio on 89F\" (flag for M3); the 35F concierge desk holds the Observatory keycard")

	# Same spots again on the lobby.
	ok = await _at("T:1", Vector3(20.0, y1 + 1.0, 20.0))
	var spots2 := loot.containers_of("T:1").map(func(c): return c.global_position)
	check(ok and spots2 == spots, "containers stand at the same spots every time a floor loads (%d on 1F)" % spots.size())
	CogitoSceneManager.delete_save_slot(SLOT)
	Damageable.god_mode = false
	p.set_physics_process(true)
