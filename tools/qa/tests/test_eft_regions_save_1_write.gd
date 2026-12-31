extends "res://tools/qa/test_case.gd"
## WP-065 stage 1, part 1 of 2 (separate processes): every region's state in every save (D-158).
## Changes Taipei (the safehouse storage, a store fridge emptied, the apartment's street gate opened, a
## spawn zone cleared), travels to the QA fixture region, takes from its cabinet and leaves an item on its
## floor, and saves there to "qa_xregion". The slot must hold both regions' scene states; its size is
## measured against a budget. Part 2 loads the slot in a fresh process and goes back to Taipei.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const FIXTURE := "res://tools/qa/fixtures/test_region/region.tres"
const SLOT := "qa_xregion"
const EXPECT := "user://qa_xregion_expect.json"
## A slot must stay under this many bytes (D-158: every region visited measured 98 KB at 0145, Taipei 61 KB).
const BUDGET := 2 * 1024 * 1024


static func counts(inv) -> Dictionary:
	var out := {}
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			var id := String(EFTItemData.of(s.inventory_item).id)
			out[id] = int(out.get(id, 0)) + s.quantity
	return out


static func containers(root: Node) -> Dictionary:
	var by := {}
	for c in root.find_children("*", "LootContainer", true, false):
		by[(c as LootContainer).get_container_id()] = c
	return by


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(EXPECT))
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	var p := find_player()
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var e := {}

	# Taipei: the storage chest, a fridge emptied, the street gate, a cleared zone.
	var by := containers(xs)
	var chest : LootContainer = by["safehouse/storage"]
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 2))
	e.chest = counts(chest.inventory_data)
	var fridge : LootContainer = by["famiway_xinyi_south/drinks/0"]
	fridge.fill()
	fridge.searched = true
	for i in fridge.inventory_data.inventory_slots.size():
		fridge.inventory_data.inventory_slots[i] = null
	var gate := xs.apartment.find_child("StreetGate", true, false)
	gate.open_door(p)
	await seconds(1.5)
	xs.population.zone_state[&"xs_alley_c"] = {"killed": 2, "cleared": true, "cleared_at": xs.population.play_time}
	check(int(e.chest.get("duct_tape", 0)) >= 2 and gate.is_open and fridge.searched and counts(fridge.inventory_data).is_empty(),
		"Taipei changed: duct tape in the storage chest %s, a store fridge emptied, the street gate open, a zone cleared" % [e.chest])

	# The fixture region: one stack out of the cabinet, bandages left on the floor.
	RegionManager.register(load(FIXTURE) as RegionDefinition)
	RegionManager.travel_to(&"test_region", &"Arrival")
	await wait_for_scene("TestRegion", 60.0)
	await frames(10)
	var cab := get_tree().current_scene.find_child("Cabinet", true, false) as LootContainer
	cab.fill()
	cab.searched = true
	for i in cab.inventory_data.inventory_slots.size():
		if cab.inventory_data.inventory_slots[i]:
			cab.inventory_data.inventory_slots[i] = null
			break
	e.cabinet = counts(cab.inventory_data)
	var drop := ItemDatabase.spawn_pickup(&"bandage", 2, get_tree().current_scene, Vector3(3, 0.6, -3))
	await frames(5)
	check(drop != null and drop.is_in_group(&"Persist") and CogitoSceneState.exists_for_slot(CogitoSceneManager.TEMP_SLOT, "TaipeiRegion"),
		"in the fixture region: the cabinet searched with one stack taken %s, bandages on the floor; Taipei's state is in the temp slot" % [e.cabinet])

	# Save here: both regions' scene states go into the slot.
	CogitoSceneManager.save_game(SLOT)
	var scenes := CogitoSceneManager.scene_states_in(SLOT)
	check(scenes.has("TaipeiRegion") and scenes.has("TestRegion"), "the slot holds every region's state: %s" % [scenes])
	var size := CogitoSceneManager.slot_size(SLOT)
	var parts := []
	for s in scenes:
		var f := FileAccess.open(CogitoSceneState.get_file_path(SLOT, s), FileAccess.READ)
		parts.append("%s %d KB" % [s, f.get_length() / 1024 if f else -1])
	check(size > 0 and size < BUDGET, "the slot's size: %d KB (budget %d KB): %s" % [size / 1024, BUDGET / 1024, ", ".join(parts)])
	var f := FileAccess.open(EXPECT, FileAccess.WRITE)
	f.store_string(JSON.stringify(e))
	f.close()
	RegionManager.unregister(&"test_region")
	EFTSave.autosave_on_region_change = true
