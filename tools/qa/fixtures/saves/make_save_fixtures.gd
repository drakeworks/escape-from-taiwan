extends "res://tools/qa/test_case.gd"
## WP-097 stage 3a (D-172): writes a set of save fixtures for the current checkpoint (not a suite test):
##   FIXTURE_SET=0159 godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/fixtures/saves/make_save_fixtures.gd
## Four saves, one per act, each built with the real systems in story mode and saved by CogitoSceneManager:
## - act1: Xinyi South, the Supply Run under way, gear equipped, hurt and hungry, a fridge half emptied, the
##   safehouse chest stocked;
## - act2: Act 1 done (its missions completed), a2_daan under way, a pistol and ammunition, the Temple Watch's
##   first standing;
## - act3: Act 2 done, through the road west into New Taipei (two regions' states), the Temple Watch friendly;
## - act4: Act 3 done, at Keelung by the road east (three regions' states), every route known, the freighter
##   chosen.
## Each slot's files go to res://tools/qa/fixtures/saves/<set>/<slot>/ with expect.json (SaveFixture.snapshot).
## A set is never rewritten: a later build writes a new one beside it.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"

var mm : Node
var p : EFTPlayer
var out_dir := ""


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _give(pairs: Array) -> void:
	for pair in pairs:
		p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(pair[0], pair[1]))


func _complete(ids: Array) -> void:
	for id in ids:
		if mm.status(id) != mm.Status.COMPLETED:
			mm.start(id)
			mm.complete(id, true)


func _new_game(scene: String) -> void:
	var before := get_tree().current_scene
	CogitoSceneManager.start_new_game(scene)
	await wait_until(func(): return get_tree().current_scene != before and get_tree().current_scene != null and get_tree().current_scene.scene_file_path == scene and find_player() != null, 120.0)
	await frames(30)
	p = find_player() as EFTPlayer


func _travel(region: StringName) -> void:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(region)
	var before := get_tree().current_scene
	get_node("/root/RegionManager").travel_to(region)
	await wait_until(func(): return get_tree().current_scene != before and get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path and find_player() != null, 120.0)
	await frames(30)
	p = find_player() as EFTPlayer


func _save(slot: String) -> void:
	await seconds(2.0)   # the player settles on the ground (just arrived or placed)
	p.velocity = Vector3.ZERO
	CogitoSceneManager.delete_save_slot(slot)
	CogitoSceneManager.switch_active_slot_to(slot)
	CogitoSceneManager.save_game(slot)
	var e := SaveFixture.snapshot(get_tree(), slot)
	await seconds(0.5)
	var dst := out_dir.path_join(slot)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dst))
	var files := SaveFixture.slot_files(slot)
	for f in files:
		DirAccess.copy_absolute(ProjectSettings.globalize_path(CogitoSceneManager.cogito_state_dir.path_join(f)), ProjectSettings.globalize_path(dst.path_join(f)))
	var w := FileAccess.open(dst.path_join(SaveFixture.EXPECT), FileAccess.WRITE)
	w.store_string(JSON.stringify(e, "  ", true))
	w.close()
	check(files.size() >= 2 and !e.missions.is_empty() and !e.inventory.is_empty(), "%s: %d files, %s at %s; %d flags, %d missions, %d items" % [slot, files.size(), String(e.scene).get_file(), e.position, e.flags.size(), e.missions.size(), e.inventory.size()])


func run() -> void:
	var set_name := OS.get_environment("FIXTURE_SET")
	if set_name == "":
		check(false, "FIXTURE_SET (the checkpoint number) is not set")
		return
	out_dir = SaveFixture.ROOT.path_join(set_name)
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(out_dir)):
		check(false, "the set %s exists already: sets are never rewritten" % set_name)
		return
	mm = get_node("/root/MissionManager")
	var fa := get_node("/root/Factions")
	var routes := get_node("/root/Routes")
	GameMode.set_mode(GameMode.Mode.STORY)
	XinyiSouth.auto_start_missions = true

	# Act 1.
	await _new_game(TAIPEI)
	await wait_until(func(): return mm.is_active(&"supply_run"), 10.0)
	var slot := "fx%s_act1" % set_name
	_give([[&"bandage", 3], [&"bottled_water", 2], [&"onigiri", 1], [&"stab_vest", 1], [&"baseball_bat", 1]])
	p.equipment.equip_from_inventory(_index(&"stab_vest"))
	p.equipment.equip_from_inventory(_index(&"baseball_bat"))
	await frames(5)
	p.get_attribute("health").set_attribute(70, 100)
	p.get_attribute("hunger").set_attribute(41, 100)
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	for c in xs.find_children("*", "LootContainer", true, false):
		var lc := c as LootContainer
		if lc.get_container_id() == "safehouse/storage":
			lc.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"canned_food", 3))
	place_player(p, Vector3(-40.0, 1.15, 150.0), Vector3(-40.0, 1.15, 140.0))
	await _save(slot)

	# Act 2.
	await _new_game(TAIPEI)
	slot = "fx%s_act2" % set_name
	_complete([&"supply_run", &"a1_prologue", &"a1_fever", &"a1_morning", &"a1_ah_hui", &"a1_kao_pills", &"a1_rage", &"a1_tower", &"a1_raid"])
	mm.set_flag("a1_hui_met")
	mm.set_flag("a1_hui_home")
	mm.start(&"a2_daan")
	_give([[&"police_pistol", 1], [&"ammo_9mm", 24], [&"bandage", 2]])
	fa.change(&"temple_watch", 10, "fixture")
	place_player(p, Vector3(-60.0, 1.15, 150.0), Vector3(-60.0, 1.15, 140.0))
	await _save(slot)

	# Act 3: by the road west into New Taipei.
	await _new_game(TAIPEI)
	slot = "fx%s_act3" % set_name
	_complete([&"supply_run", &"a1_prologue", &"a1_raid", &"a2_daan", &"a2_studio", &"a2_market", &"a2_hospital", &"a2_lab", &"a2_lin"])
	mm.set_flag("a2_lin_protect")
	mm.set_flag("a2_maya_joined")
	mm.start(&"a3_temple")
	fa.change(&"temple_watch", 35, "fixture")
	_give([[&"baseball_bat", 1], [&"fuel_can", 1], [&"canned_food", 2]])
	await _travel(&"new_taipei")
	await _save(slot)

	# Act 4: by the road east to Keelung; every route known; the freighter chosen.
	await _new_game(TAIPEI)
	slot = "fx%s_act4" % set_name
	_complete([&"supply_run", &"a1_prologue", &"a1_raid", &"a2_daan", &"a2_lab", &"a2_lin", &"a3_temple", &"a3_fireworks", &"a3_industrial", &"a3_tamsui", &"a3_road", &"a3_authority", &"a3_crew", &"a3_lastship"])
	for f in ["a3_fei_met", "a3_amy_met", "a3_chen_joined"]:
		mm.set_flag(f)
	fa.change(&"harbour_crew", 20, "fixture")
	fa.change(&"port_authority", -15, "fixture")
	_give([[&"first_aid_kit", 2], [&"fuel_can", 2]])
	await _travel(&"keelung")
	place_player(p, KeelungRegion.ARRIVAL + Vector3(5.0, 0.0, 3.0), KeelungRegion.ARRIVAL + Vector3(20.0, 0.0, 3.0))   # off the arrival point
	var why : String = routes.commit(&"freighter")
	check(why == "", "the freighter chosen (%s)" % why)
	await _save(slot)
	print("FIXTURES written to ", out_dir)
