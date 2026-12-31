extends Node
## WP-065 stage 1 (D-158): every region's state in every save. A new game: duct tape into the safehouse
## storage, the apartment's street gate opened; then the QA fixture region: bandages left on its floor;
## saved there. A restart is stood in for (the temp slot emptied, then a stale, empty Taipei state put in
## it, as another game would leave), and the slot loaded: the bandages lie where they were left; back in
## Taipei the gate is open and the storage holds the duct tape.
## godot --path . --resolution 1280x720 res://tools/qa/shots/save_shots.tscn -- <out_dir>

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const FIXTURE := "res://tools/qa/fixtures/test_region/region.tres"
const SLOT := "qa_save_shots"

var out := "/tmp/shots"


func _ready() -> void:
	_run.call_deferred()


func _wait_scene(n: String) -> void:
	for i in 1200:
		var cs := get_tree().current_scene
		if cs and cs.name == n:
			break
		await get_tree().process_frame
	for i in 40:
		await get_tree().process_frame


func _player() -> Node3D:
	return get_tree().get_first_node_in_group("Player") as Node3D


func _shot(view: String, at: Vector3, look: Vector3) -> void:
	var p := _player()
	if p:
		p.set_physics_process(false)
		p.global_position = at
		for i in 12:
			await get_tree().physics_frame
		get_viewport().get_camera_3d().look_at(look, Vector3.UP)
	await get_tree().create_timer(0.8).timeout
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("save_%s.png" % view))
	print("shot ", view)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	# The scene changes free the current scene: stand a placeholder in for this node.
	var ph := Node.new()
	ph.name = "Placeholder"
	get_tree().root.add_child.call_deferred(ph)
	await get_tree().process_frame
	get_tree().current_scene = ph
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(TAIPEI)
	await _wait_scene("TaipeiRegion")
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var chest : LootContainer
	for c in xs.find_children("*", "LootContainer", true, false):
		if (c as LootContainer).get_container_id() == "safehouse/storage":
			chest = c
	chest.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"duct_tape", 2))
	xs.apartment.find_child("StreetGate", true, false).open_door(_player())
	await get_tree().create_timer(1.5).timeout

	RegionManager.register(load(FIXTURE) as RegionDefinition)
	RegionManager.travel_to(&"test_region", &"Arrival")
	await _wait_scene("TestRegion")
	ItemDatabase.spawn_pickup(&"bandage", 2, get_tree().current_scene, Vector3(2.0, 0.6, -3.0))
	await get_tree().create_timer(0.5).timeout
	CogitoSceneManager.save_game(SLOT)

	# A restart, and another game's Taipei in the temp slot.
	CogitoSceneManager.reset_scene_states(CogitoSceneManager.TEMP_SLOT)
	CogitoSceneState.new().write_state(CogitoSceneManager.TEMP_SLOT, "TaipeiRegion")
	CogitoSceneManager.load_game(SLOT)
	await get_tree().create_timer(1.0).timeout
	await _wait_scene("TestRegion")
	await _shot("fixture_loaded", Vector3(1.0, 0.4, -1.2), Vector3(2.0, 0.3, -3.0))

	RegionManager.travel_to(&"taipei", &"XinyiSouthSafehouse")
	await _wait_scene("TaipeiRegion")
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var gate := xs.apartment.find_child("StreetGate", true, false) as Node3D
	var g := gate.global_position
	await _shot("taipei_gate", g + gate.global_transform.basis.z * 4.0 + Vector3(1.5, 1.0, 0), g + Vector3(0, 1.0, 0))
	for c in xs.find_children("*", "LootContainer", true, false):
		if (c as LootContainer).get_container_id() == "safehouse/storage":
			chest = c
	var cp := chest.global_position
	await _shot("taipei_storage", cp + chest.global_transform.basis.z * 1.8 + Vector3(0, 0.7, 0), cp + Vector3(0, 0.4, 0))
	chest.interact(_player().get_node_or_null("PlayerInteractionComponent"))
	await _shot("taipei_storage_open", cp + chest.global_transform.basis.z * 1.8 + Vector3(0, 0.7, 0), cp + Vector3(0, 0.4, 0))
	CogitoSceneManager.delete_save_slot(SLOT)
	get_tree().quit()
