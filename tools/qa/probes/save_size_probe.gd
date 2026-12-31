extends "res://tools/qa/test_case.gd"
## WP-065 (D-158): measures a save with every region visited. Starts a new game in Taipei, travels to each
## region in turn, comes back to Taipei and saves; prints each scene state's size and the slot's total.
## Not part of the QA; run with:
##   godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/save_size_probe.gd

const SLOT := "qa_save_size"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(RegionManager.get_definition(&"taipei").scene_path)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	var ids : Array = RegionManager.definitions.keys().filter(func(k): return String(k) != "taipei")
	ids.sort()
	ids.append(&"taipei")
	for id in ids:
		var def := RegionManager.get_definition(id)
		var before := get_tree().current_scene
		RegionManager.travel_to(id)
		await wait_until(func(): return get_tree().current_scene != before and get_tree().current_scene != null and RegionManager.current_id == id, 120.0)
		await seconds(3.0)
		print("PROBE visited %s (%s)" % [id, get_tree().current_scene.name])
	CogitoSceneManager.save_game(SLOT)
	var total := CogitoSceneManager.slot_size(SLOT)
	for s in CogitoSceneManager.scene_states_in(SLOT):
		var f := FileAccess.open(CogitoSceneState.get_file_path(SLOT, s), FileAccess.READ)
		print("PROBE scene state %s: %d KB" % [s, f.get_length() / 1024])
	var pf := FileAccess.open(CogitoSceneManager.cogito_state_dir + CogitoSceneManager.cogito_player_state_prefix + SLOT + ".res", FileAccess.READ)
	print("PROBE player state: %d KB" % [pf.get_length() / 1024 if pf else -1])
	print("PROBE slot total: %d KB with %d scene states" % [total / 1024, CogitoSceneManager.scene_states_in(SLOT).size()])
	check(total > 0, "measured")
	CogitoSceneManager.delete_save_slot(SLOT)
	EFTSave.autosave_on_region_change = true
