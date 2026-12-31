extends "res://tools/qa/test_case.gd"
## WP-062: region architecture. RegionManager knows the regions (Taipei ships; a QA fixture region is
## registered here), tracks the current one, applies its threat and loot scale, and moves between regions
## keeping each region's state. Region-scoped save data carries its region ("population@taipei"); saves
## from before (version 1) are migrated.

const FIXTURE := "res://tools/qa/fixtures/test_region/region.tres"
var SLOT := "qa_eft_regions_%d" % OS.get_process_id()


func _slot_ext() -> Dictionary:
	var st := CogitoPlayerState.load_from_slot(SLOT)
	return st.extension_data if st else {}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	var taipei := RegionManager.get_definition(&"taipei")
	check(taipei != null and taipei.scene_path == "res://game/world/regions/taipei/taipei_region.tscn" and taipei.has_connector(&"EastPlaza")
		and taipei.threat == 1.0 and taipei.loot_scale == 1.0, "the Taipei region ships with its data (scene, connectors, threat 1, loot 1)")

	CogitoSceneManager.start_new_game(taipei.scene_path)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	var pop := PopulationManager.find(get_tree())
	check(RegionManager.current_id == &"taipei" and RegionManager.visited == [&"taipei"] and pop.get_save_key() == "population@taipei" and pop.global_budget == 12,
		"a new game starts in Taipei: current region, visited [taipei], population saved as %s, budget %d" % [pop.get_save_key(), pop.global_budget])

	# Mark some Taipei state: the tower has power, a spawn zone is cleared.
	var access := T101Access.find(get_tree())
	access.set_power(true)
	var zone : StringName = pop.zone_state.keys()[0]
	pop.zone_state[zone].cleared = true

	# Travel to the fixture region.
	var fixture := load(FIXTURE) as RegionDefinition
	RegionManager.register(fixture)
	var changes := []
	var cb := func(id, prev): changes.append([id, prev])
	RegionManager.region_changed.connect(cb)
	check(RegionManager.travel_to(&"test_region", &"Arrival") and !RegionManager.travel_to(&"nowhere"), "travel_to goes to a known region and refuses an unknown one")
	await wait_for_scene("TestRegion", 60.0)
	await frames(10)
	var p := find_player()
	var pop2 := PopulationManager.find(get_tree())
	check(RegionManager.current_id == &"test_region" and changes.has([&"test_region", &"taipei"]) and p and p.global_position.distance_to(Vector3(0, 1, 0)) < 1.0,
		"the player arrives in the fixture region at its connector; region_changed(test_region, taipei) %s" % [changes])
	check(pop2 and pop2.get_save_key() == "population@test_region" and pop2.global_budget == 6 and !pop2.zone_state.has(zone),
		"the region's own population: saved as %s, budget 12 x threat 0.5 = %d, none of Taipei's zones" % [pop2.get_save_key() if pop2 else "-", pop2.global_budget if pop2 else -1])
	var cab := get_tree().current_scene.find_child("Cabinet", true, false) as LootContainer
	var rng := RandomNumberGenerator.new()
	rng.seed = cab.loot_seed()
	var expected := cab.loot_table.roll(rng, 0, cab.roll_scale * 2.0, cab.tag_weights).size() + cab.guaranteed_items.size()
	cab.fill()
	var got := 0
	for s in cab.inventory_data.inventory_slots:
		if s:
			got += 1
	check(RegionManager.loot_scale() == 2.0 and got > 0 and got <= expected, "loot rolls scale with the region (x2 here): %d stacks of %d picks" % [got, expected])

	# Back to Taipei: its state is as left.
	check(RegionManager.travel_to(&"taipei", &"EastPlaza"), "travel back to Taipei")
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player()
	pop = PopulationManager.find(get_tree())
	access = T101Access.find(get_tree())
	check(RegionManager.current_id == &"taipei" and RegionManager.visited == [&"taipei", &"test_region"] and access.power and pop.zone_state[zone].cleared
		and p.global_position.distance_to(Vector3(56, 1, 0)) < 2.0,
		"back in Taipei at the east plaza: the tower still has power, the zone is still cleared, both regions visited")

	# Taipei to Taipei: the old scene leaves the tree before the new one enters, so its _exit_tree no longer
	# clears the trimmed-tower flags the new one has just set.
	var before_id := get_tree().current_scene.get_instance_id()   # a lambda must not capture a node that gets freed
	RegionManager.travel_to(&"taipei", &"XinyiSouthSafehouse")
	var arrived := func() -> bool:
		var cs := get_tree().current_scene
		return cs != null and cs.get_instance_id() != before_id and cs.name == "TaipeiRegion"
	await wait_until(arrived, 60.0)
	await frames(20)
	pop = PopulationManager.find(get_tree())
	check(T101Spec.playable_only and !T101Walkers.enabled and !T101SiteBuilder.cap_holes.is_empty()
		and _count_taipei() == 1 and pop.zone_state[zone].cleared,
		"Taipei to Taipei keeps the tower trimmed (playable floors only, no walkers), its zones, and one Taipei in the tree (%s %s %s %d %s)"
		% [T101Spec.playable_only, !T101Walkers.enabled, !T101SiteBuilder.cap_holes.is_empty(), _count_taipei(), pop.zone_state.get(zone, {}).get("cleared", "-") if pop else "no pop"])

	# Save and load: visited regions and scoped keys.
	CogitoSceneManager.save_game(SLOT)
	var ext := _slot_ext()
	check(ext.has("population@taipei") and ext.has("population@test_region") and !ext.has("population") and ext.has("regions")
		and int(ext.get("eft_save", {}).get("version", 0)) == EFTSave.VERSION,
		"the save keeps each region's population under its own key, the visited regions, and save version %d" % EFTSave.VERSION)
	RegionManager.visited.clear()
	pop.zone_state[zone].cleared = false
	CogitoSceneManager.load_game(SLOT)
	await frames(10)
	check(RegionManager.visited == [&"taipei", &"test_region"] and PopulationManager.find(get_tree()).zone_state[zone].cleared,
		"loading restores the visited regions and Taipei's cleared zone")

	# A version 1 save (population unscoped) is migrated.
	var st := CogitoPlayerState.load_from_slot(SLOT)
	st.extension_data["population"] = st.extension_data["population@taipei"]
	st.extension_data.erase("population@taipei")
	st.extension_data["eft_save"] = {"version": 1}
	st.write_state(SLOT)
	PopulationManager.find(get_tree()).zone_state[zone].cleared = false
	CogitoSceneManager.load_game(SLOT)
	await frames(10)
	check(PopulationManager.find(get_tree()).zone_state[zone].cleared and EFTSave.loaded_version == EFTSave.VERSION,
		"a version 1 save's population data moves to population@taipei on load")

	RegionManager.region_changed.disconnect(cb)
	RegionManager.unregister(&"test_region")
	EFTSave.autosave_on_region_change = true
	CogitoSceneManager.delete_save_slot(SLOT)


func _count_taipei() -> int:
	var n := 0
	for c in get_tree().root.get_children():
		if String(c.name).begins_with("TaipeiRegion"):
			n += 1
	return n
