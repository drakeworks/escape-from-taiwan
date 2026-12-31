extends "res://tools/qa/test_case.gd"
## WP-065 stage 1, part 2 of 2: a fresh process loads "qa_xregion" (saved in the fixture region) and goes
## back to Taipei, which must be as part 1 left it, although it was left before the save and the temp
## slot is new. A stale temp state for Taipei (as another game in the same session leaves) is put there
## first: loading replaces it. Last, a new game saved into the slot keeps none of the old game's regions (scene states or
## region-scoped data in the player state).

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const FIXTURE := "res://tools/qa/fixtures/test_region/region.tres"
const SLOT := "qa_xregion"
const EXPECT := "user://qa_xregion_expect.json"
const W := preload("res://tools/qa/tests/test_eft_regions_save_1_write.gd")


## JSON turns counts into floats; compare as ints.
func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k in a:
		if !b.has(k) or int(a[k]) != int(b[k]):
			return false
	return true


func run() -> void:
	var temp := CogitoSceneManager.TEMP_SLOT
	check(CogitoSceneManager.slot_exists(SLOT) and FileAccess.file_exists(EXPECT) and CogitoSceneManager.scene_states_in(temp).is_empty(),
		"part 1's slot and expectations exist; the temp slot starts empty in a new process")
	var e : Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXPECT))
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	RegionManager.register(load(FIXTURE) as RegionDefinition)
	CogitoSceneState.new().write_state(temp, "TaipeiRegion")   # stale: another game's Taipei, empty

	await open_scene("res://demo/demo_main_menu.tscn")
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.load_game(SLOT)
	await wait_for_scene("TestRegion", 60.0)
	await frames(20)
	var cab := get_tree().current_scene.find_child("Cabinet", true, false) as LootContainer
	var drops := 0
	for n in get_tree().get_nodes_in_group(&"Persist"):
		for c in n.find_children("*", "PickupComponent", true, false):
			var sd = (c as PickupComponent).slot_data
			if sd and EFTItemData.of(sd.inventory_item) and EFTItemData.of(sd.inventory_item).id == &"bandage":
				drops += 1
	check(cab.searched and _same(W.counts(cab.inventory_data), e.cabinet) and drops == 1,
		"loaded in the fixture region: the cabinet as left %s (searched %s), the bandages on the floor (%d)" % [W.counts(cab.inventory_data), cab.searched, drops])
	check(CogitoSceneManager.scene_states_in(temp) == CogitoSceneManager.scene_states_in(SLOT),
		"loading put the slot's scene states in the temp slot: %s" % [CogitoSceneManager.scene_states_in(temp)])

	RegionManager.travel_to(&"taipei", &"EastPlaza")
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var by := W.containers(xs)
	var chest := W.counts((by["safehouse/storage"] as LootContainer).inventory_data)
	var fridge : LootContainer = by["famiway_xinyi_south/drinks/0"]
	var gate := xs.apartment.find_child("StreetGate", true, false)
	check(_same(chest, e.chest) and fridge.searched and W.counts(fridge.inventory_data).is_empty() and gate.is_open and xs.population.is_cleared(&"xs_alley_c"),
		"back in Taipei, left before the save: the storage chest %s, the fridge still empty, the gate open, the zone cleared" % [chest])

	# A new game saved into this slot keeps nothing of the old game's other regions: no scene state, and no
	# region-scoped save data (the fixture region's population) carried over in the player state.
	var old_root := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(TAIPEI)
	var fresh := func() -> bool:
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != old_root and cs.name == "TaipeiRegion"
	await wait_until(fresh, 90.0)
	await frames(20)
	CogitoSceneManager.save_game(SLOT)
	var st := CogitoPlayerState.load_from_slot(SLOT)
	var ext : Dictionary = st.extension_data if st else {}
	check(CogitoSceneManager.scene_states_in(SLOT) == PackedStringArray(["TaipeiRegion"]) and ext.has("population@taipei") and !ext.has("population@test_region"),
		"a new game saved into the slot keeps only its own regions: scene states %s; population keys %s" % [CogitoSceneManager.scene_states_in(SLOT), ext.keys().filter(func(k): return String(k).begins_with("population"))])

	RegionManager.unregister(&"test_region")
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(EXPECT))
