extends "res://tools/qa/test_case.gd"
## WP-141: Taipei 101 floor navmeshes ship baked (T101FloorNav.CACHE_DIR). Every storey that gets a navmesh
## in story mode has one; each still matches a fresh bake of its floor (if not, run
## tools/navmesh/bake_t101_navmeshes.gd); with the cache a floor is ready without baking; the floor meshes
## have no edge connections and the mall 1F is linked to the lobby.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	var p := find_player()
	p.set_physics_process(false)
	p.global_position = Vector3(-40.0, 1.2, 150.0)
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	var fp : T101FloorPopulation = get_tree().current_scene.get("floor_population")
	var keys := T101FloorPopulation.nav_keys()
	var missing := keys.filter(func(k): return !T101FloorNav.cache.has(k))
	check(keys.size() >= 12 and missing.is_empty(), "every storey with a navmesh ships one (%d: %s), none missing %s" % [keys.size(), keys, missing])

	# With the cache: ready at once, no bake, no edge connections.
	streamer.forced = ["P:1", "T:1"]
	streamer.load_now(["P:1", "T:1"])
	var ok := await wait_until(func(): return fp.is_ready("P:1") and fp.is_ready("T:1"), 10.0)
	var nav : T101FloorNav = fp.floors["P:1"].nav if fp.floors.has("P:1") else null
	var map : RID = get_tree().current_scene.get_world_3d().navigation_map
	(get_tree().current_scene.get_node("NearLinks") as NearLinks).all_back()      # he stands 150 m away: the link is off the map until he is near (WP-240)
	await wait_until(func(): return fp.floors["P:1"].has("links"), 5.0)
	await seconds(0.3)
	var a := NavigationServer3D.map_get_closest_point(map, Vector3(20, 0.5, 20))
	var b := NavigationServer3D.map_get_closest_point(map, Vector3(-100, 0.5, -20))
	var path := NavigationServer3D.map_get_path(map, a, b, true)
	check(ok and nav and nav.from_cache and nav.parse_ms == 0.0 and !nav.use_edge_connections and path.size() > 1 and path[path.size() - 1].distance_to(b) < 0.5,
		"a cached floor is ready without a bake, has no edge connections, and the lobby connects to the mall (path %d points)" % path.size())
	streamer.forced = []
	await frames(3)

	# Beside the tower the mall is shut: its corners are cut in and lean away, and up to 0258 one could walk off the edge there, down to the street.
	var open_ := []
	var floors_ := ["P:1", "P:2", "P:3", "P:4", "P:5"]
	streamer.forced = floors_ + ["T:2", "T:3", "T:4", "T:5"]
	streamer.load_now(streamer.forced)
	await wait_until(func(): return floors_.all(func(k): return fp.is_ready(k)), 20.0)
	await frames(10)
	var space : PhysicsDirectSpaceState3D = get_tree().current_scene.get_world_3d().direct_space_state
	for f in [1, 2, 3, 4, 5]:
		var y := T101Spec.elevation(f)
		for z in [-33.0, -32.4, -31.8, -31.0, -30.0, -29.0, -28.0, -27.0, -26.4, 26.4, 27.0, 28.0, 29.0, 30.0, 31.0, 31.8, 32.4, 33.0]:
			var x := -36.0
			while x < -26.0:   # as one walks: a step on, and whether there is still a floor
				var from := Vector3(x, y + 0.9, z)
				if !space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3(0.3, 0, 0), 1)).is_empty():
					break
				x += 0.25
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, y + 0.9, z), Vector3(x, y - 1.2, z), 1)).is_empty():
					open_.append("%dF z %.1f at x %.1f" % [f, z, x])
					break
	check(open_.is_empty(), "nobody can step out of the mall beside the tower (%s)" % [open_.slice(0, 8)])
	streamer.forced = []
	await frames(3)

	# Each shipped mesh matches a fresh bake.
	T101FloorNav.use_cache = false
	var stale := []
	for key in keys:
		streamer.forced = [key]
		streamer.load_now([key])
		if !await wait_until(func(): return fp.is_ready(key), 60.0):
			stale.append(key + " (no bake)")
			continue
		var fresh : NavigationMesh = (fp.floors[key].nav as T101FloorNav).navigation_mesh
		var shipped : NavigationMesh = T101FloorNav.cache[key]
		# (the biggest, B2 with its 4453 polygons, comes out one more on a Mac than on the Linux that baked it: one in two thousand may differ, a smaller floor must match)
		var may := shipped.get_polygon_count() / 2000
		if absi(fresh.get_polygon_count() - shipped.get_polygon_count()) > may or absi(fresh.vertices.size() - shipped.vertices.size()) > may * 4:
			stale.append("%s (%d/%d polygons)" % [key, shipped.get_polygon_count(), fresh.get_polygon_count()])
		streamer.forced = []
		await frames(3)
	T101FloorNav.use_cache = true
	check(stale.is_empty(), "every shipped navmesh matches a fresh bake of its floor (else run tools/navmesh/bake_t101_navmeshes.gd) %s" % [stale])
