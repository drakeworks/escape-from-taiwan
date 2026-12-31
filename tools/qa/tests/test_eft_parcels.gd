extends "res://tools/qa/test_case.gd"
## WP-117 (D-200): parcels and the parcel network (ParcelNetwork, ParcelLocker).
## - Four tracking slips, found through the tracking_slips table (parcel shelves, desks, bedrooms, car boots).
## - A parcel locker in each store (both Xinyi South stores) works only with the store's power; one at the Temple
##   Watch's camp (New Taipei) and one in the Harbour Crew's yard (Keelung).
## - A slip for a parcel waiting in a locker hands the parcel over when that locker opens (once; the slip is used).
## - All lockers open onto one shared store: what goes in at the FamiWay is there at the 7GO, in Yonghe and in
##   Keelung, and after a save and load.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_parcels_%d" % OS.get_process_id()

var p : EFTPlayer
var pic
var hints : Array = []


func _n(id: StringName) -> int:
	return Money.count(p.inventory_data, id)


func _locker(id: String) -> ParcelLocker:
	for l in get_tree().get_nodes_in_group(&"parcel_locker"):
		if (l as ParcelLocker).locker_id == id:
			return l
	return null


func _arrive(scene_name: String) -> void:
	await wait_for_scene(scene_name, 120.0)
	await frames(30)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	hints.clear()
	pic.hint_prompt.connect(func(_i, t): hints.append(String(t)))
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)


func _iface():
	return p.get_node(p.player_hud).inventory_interface


func _open(l: ParcelLocker) -> bool:
	l.interact(pic)
	await frames(3)
	return l.is_open and _iface().is_inventory_open and _iface().external_inventory_owner == l


func _close(l: ParcelLocker) -> void:
	if l.is_open:
		l.interact(pic)
	await frames(3)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	await _arrive("TaipeiRegion")

	# Slips and loot.
	var slips : Array = ParcelNetwork.PARCELS.values().map(func(v): return v["slip"])
	var missing := slips.filter(func(i): return !ItemDatabase.has_item(i))
	var shelf := load("res://game/items/loot_tables/store_parcel_shelf.tres") as LootTable
	var seen := {}
	for s in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		for pair in shelf.roll(rng):
			seen[pair[0]] = true
	var found := slips.filter(func(i): return seen.has(i)).size()
	var desc_ok := ItemDatabase.get_item(&"slip_tw4471").descpription.contains("FamiWay") and ItemDatabase.get_item(&"slip_kl3350").descpription.contains("Keelung")
	check(missing.is_empty() and slips.size() == 4 and found == 4 and desc_ok,
		"4 tracking slips (missing %s), all found on parcel shelves; each says where its parcel waits" % [missing])

	# The stores' lockers and power.
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var fw := _locker("famiway_xinyi_south")
	var go := _locker("7go_xinyi_rd")
	var fw_power := xs.store.get_node("Power") as StorePower
	var go_power := xs.store_7go.get_node("Power") as StorePower
	var in_store := fw != null and go != null and fw.store == xs.store and go.store == xs.store_7go
	fw.interact(pic)
	await frames(3)
	var dark : String = hints.back() if hints.size() else ""
	check(in_store and !fw.is_open and !_iface().is_inventory_open and dark == "Parcel locker: no power." and fw.interaction_text == "Open parcel locker",
		"a parcel locker in each Xinyi South store; without power: '%s'" % dark)

	# A named parcel.
	fw_power.fuel_hours = 6.0
	fw_power.set_generator(true)
	Money.give(p.inventory_data, &"slip_tw4471", 1)
	Money.give(p.inventory_data, &"slip_tw5208", 1)
	var kits := _n(&"first_aid_kit")
	var bands := _n(&"bandage")
	var opened := await _open(fw)
	var got : String = hints.back() if hints.size() else ""
	check(opened and got.contains("TW-4471") and got.contains("Lee Mei-hua") and _n(&"first_aid_kit") == kits + 1 and _n(&"bandage") == bands + 2
		and _n(&"slip_tw4471") == 0 and _n(&"slip_tw5208") == 1 and ParcelNetwork.collected(&"tw4471") and !ParcelNetwork.collected(&"tw5208"),
		"powered, the FamiWay locker opens and hands over parcel TW-4471 (a first aid kit, 2 bandages); the 7GO's slip is kept")

	# Sending: in at the FamiWay, out at the 7GO.
	fw.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 3))
	fw.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 2))
	await _close(fw)
	var after_fw := ParcelNetwork.totals()
	go_power.fuel_hours = 6.0
	go_power.set_generator(true)
	var opened_go := await _open(go)
	var got_go : String = hints.back() if hints.size() else ""
	var go_has := ParcelNetwork.data_of(go.inventory_data)
	var go_tape := 0
	for e in go_has:
		if e[1] == "duct_tape":
			go_tape += int(e[2])
	# Take the tins out (as dragging them out would).
	for i in go.inventory_data.inventory_slots.size():
		var sl = go.inventory_data.inventory_slots[i]
		if sl and EFTItemData.of(sl.inventory_item).id == &"canned_food":
			go.inventory_data.inventory_slots[i] = null
	go.inventory_data.inventory_updated.emit(go.inventory_data)
	await _close(go)
	check(after_fw.get(&"duct_tape", 0) == 3 and after_fw.get(&"canned_food", 0) == 2 and opened_go and got_go.contains("TW-5208") and go_tape == 3
		and _n(&"slip_tw5208") == 0 and !ParcelNetwork.totals().has(&"canned_food"),
		"what goes in at the FamiWay (3 tape, 2 tins) is in the 7GO's locker; there parcel TW-5208 is handed over; what is taken out leaves the network")

	# A used slip again: nothing.
	Money.give(p.inventory_data, &"slip_tw4471", 1)
	var kits2 := _n(&"first_aid_kit")
	await _open(fw)
	await _close(fw)
	check(_n(&"slip_tw4471") == 1 and _n(&"first_aid_kit") == kits2, "a parcel is handed over once: a second TW-4471 slip opens nothing")

	# Save and load.
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.set_global(ParcelNetwork.KEY, {})
	CogitoSceneManager.load_game(SLOT)
	await seconds(1.0)
	await _arrive("TaipeiRegion")
	check(ParcelNetwork.totals().get(&"duct_tape", 0) == 3 and ParcelNetwork.collected(&"tw4471") and ParcelNetwork.collected(&"tw5208"),
		"the network's contents and the parcels handed over survive a save and load")

	# New Taipei: the Temple Watch's camp.
	Money.give(p.inventory_data, &"slip_nt0912", 1)
	Money.give(p.inventory_data, &"slip_kl3350", 1)
	RegionManager.travel_to(&"new_taipei")
	await _arrive("NewTaipeiLanding")
	var yh := _locker("yonghe_camp")
	var tins := _n(&"canned_food")
	var opened_yh := await _open(yh) if yh else false
	var yh_tape := 0
	if yh:
		for e in ParcelNetwork.data_of(yh.inventory_data):
			if e[1] == "duct_tape":
				yh_tape += int(e[2])
		yh.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 1))
		await _close(yh)
	var camp := Rect2(-255.0, 33.0, 10.0, 8.0)
	check(yh != null and camp.grow(0.5).has_point(Vector2(yh.global_position.x, yh.global_position.z)) and opened_yh and yh_tape == 3
		and _n(&"canned_food") == tins + 3 and ParcelNetwork.collected(&"nt0912"),
		"New Taipei: the locker at the Temple Watch's camp holds the 3 tape sent from Taipei and hands over parcel NT-0912 (3 tins, 2 water)")

	# Keelung: the Harbour Crew's yard.
	RegionManager.travel_to(&"keelung")
	await _arrive("KeelungRegion")
	var kl := _locker("keelung_crew")
	var shells := _n(&"ammo_12gauge")
	var opened_kl := await _open(kl) if kl else false
	var tot := ParcelNetwork.totals()
	if kl:
		await _close(kl)
	check(kl != null and opened_kl and tot.get(&"duct_tape", 0) == 3 and tot.get(&"bottled_water", 0) == 1 and _n(&"ammo_12gauge") == shells + 4
		and ParcelNetwork.collected(&"kl3350"),
		"Keelung: the Crew's locker holds what was sent from Taipei and Yonghe and hands over parcel KL-3350 (4 shells, 2 painkillers)")
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
