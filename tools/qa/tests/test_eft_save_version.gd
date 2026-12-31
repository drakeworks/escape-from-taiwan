extends "res://tools/qa/test_case.gd"
## WP-041: game save version and autosave. A save carries {"version": VERSION}; a save without it (written
## before WP-041) is migrated to the current version on load; a save from a newer build loads with a
## warning; moving to a region (TEMP transition) autosaves in story mode but never in free roam.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_save_version_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var es : Node


func _reload() -> void:
	CogitoSceneManager.load_game(SLOT)
	await seconds(1.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)


func _edit_version(v: Variant) -> void:
	var st := CogitoPlayerState.load_from_slot(SLOT)
	if v == null:
		st.extension_data.erase("eft_save")
	else:
		st.extension_data["eft_save"] = {"version": v}
	ResourceSaver.save(st, CogitoPlayerState.get_file_path(SLOT))


func run() -> void:
	es = get_node("/root/EFTSave")
	es.autosave_on_region_change = true
	es.autosave_slot = "qa_autosave_%d" % OS.get_process_id()   # parallel stress runs must not share a slot
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.delete_save_slot(es.autosave_slot)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	var st := CogitoPlayerState.load_from_slot(SLOT)
	check(st.extension_data.has("eft_save") and int(st.extension_data["eft_save"].version) == es.VERSION, "a save carries the game save version %d" % es.VERSION)

	await _reload()
	check(es.loaded_version == es.VERSION, "loading a current save needs no migration")

	var migrations := []
	es.migrated.connect(func(a, b): migrations.append([a, b]))
	_edit_version(null)
	await _reload()
	check(migrations == [[0, es.VERSION]] and es.loaded_version == es.VERSION and find_player() != null, "a save without the version (pre-WP-041) is migrated 0 -> %d on load %s" % [es.VERSION, migrations])

	_edit_version(99)
	await _reload()
	check(es.loaded_version == 99 and migrations.size() == 1 and find_player() != null, "a save from a newer build loads as is (with a warning)")

	# Autosave on a region change (TEMP transition), not on loads or in free roam.
	CogitoSceneManager.delete_save_slot(es.autosave_slot)
	var autos := []
	es.autosaved.connect(func(slot, why): autos.append(why))
	CogitoSceneManager.transition_to_scene(REGION)
	await seconds(1.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await wait_until(func(): return !autos.is_empty(), 5.0)
	check(autos == ["region change"] and CogitoSceneManager.slot_exists(es.autosave_slot), "moving to a region autosaves (slot %s) %s" % [es.autosave_slot, autos])
	CogitoSceneManager.delete_save_slot(es.autosave_slot)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	check(!es.autosave("test") and !CogitoSceneManager.slot_exists(es.autosave_slot), "free roam never autosaves")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	es.autosave_slot = es.AUTOSAVE_SLOT
