extends "res://tools/qa/test_case.gd"
## Bakes the navmesh of every Taipei 101 storey that gets one in story mode (WP-141) and saves it to
## T101FloorNav.CACHE_DIR, where the game loads it instead of baking during play. Run again whenever a
## floor's layout changes (test_t101_nav_cache fails when a shipped mesh no longer matches its floor):
## godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/navmesh/bake_t101_navmeshes.gd

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	T101FloorNav.use_cache = false
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	var p := find_player()
	p.set_physics_process(false)
	p.global_position = Vector3(-40.0, 1.2, 150.0)   # Xinyi South: no tower floors wanted
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	var fp : T101FloorPopulation = get_tree().current_scene.get("floor_population")
	DirAccess.make_dir_recursive_absolute(T101FloorNav.CACHE_DIR)
	var saved := []
	for key in T101FloorPopulation.nav_keys():
		streamer.forced = [key]
		streamer.load_now([key])
		var ok := await wait_until(func(): return fp.is_ready(key), 60.0)
		if !ok:
			check(false, "%s baked" % key)
			continue
		var nm : NavigationMesh = (fp.floors[key].nav as T101FloorNav).navigation_mesh
		var err := ResourceSaver.save(nm, T101FloorNav.cache_path(key), ResourceSaver.FLAG_COMPRESS)
		saved.append("%s %d polys" % [key, nm.get_polygon_count()])
		check(err == OK, "%s saved (%d polygons)" % [key, nm.get_polygon_count()])
		streamer.forced = []
		await frames(3)
	T101FloorNav.use_cache = true
	print("BAKED ", saved)
