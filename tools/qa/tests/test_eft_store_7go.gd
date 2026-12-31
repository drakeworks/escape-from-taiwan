extends "res://tools/qa/test_case.gd"
## WP-114: the 7GO downtown store on Xinyi Rd. Built from 7go_downtown.tres by the store kit with the 7GO
## brand (no brand checks in the kit), placed in the store building's 11 m arcade opening facing Xinyi
## Rd, in the outbreak state; downtown seating corner; loot rolls per area with the store tables; its own
## never-respawning spawn zone; a player-size path from the start to its counter; navmesh inside; the
## WP-037 shutters leave its front clear.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const START := Vector3(-40.0, 0.15, 150.0)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var xs := get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	var s := xs.store_7go
	var layout := load(XinyiSouth.STORE_7GO_LAYOUT) as StoreLayout
	check(s != null and s.layout == layout and String(s.brand.display_name) == "7GO" and layout.variant == &"downtown" and s.outbreak and xs.navigation.is_ancestor_of(s),
		"the 7GO is built from 7go_downtown.tres with the 7GO brand, in the outbreak state, under the navigation root")

	# Placement: front on the arcade wall facing north, inside the store building, clear of FamiWay.
	var front := s.global_position
	var inward := -s.global_transform.basis.z   # the kit builds the interior towards local -z
	var b : Dictionary = XinyiSouthBuilder.BUILDINGS["store"]
	var opening : Dictionary = b.doors[0]
	var fw := xs.store
	var gap := absf(s.global_position.x - fw.global_position.x)
	check(absf(front.z - 102.47) < 0.05 and inward.z > 0.99 and absf(front.x - float(opening.t)) < 0.01 and is_equal_approx(float(opening.w), layout.width) and gap > layout.width * 0.5 + fw.layout.depth,
		"front on the store building's arcade wall (z %.2f), facing Xinyi Rd, filling its %.0f m opening; FamiWay's footprint is clear" % [front.z, float(opening.w)])

	# Downtown: bigger than the FamiWay, with the seating corner (two tables).
	check(layout.width > fw.layout.width and layout.depth > fw.layout.depth and layout.seating_corner and s.areas.has(&"seating"),
		"downtown layout: %.0f x %.0f m (FamiWay %.0f x %.0f) with the window seating corner" % [layout.width, layout.depth, fw.layout.width, fw.layout.depth])

	# Loot: every container has its area's table.
	var cs := s.containers()
	var tables_ok := cs.all(func(c): return c.loot_table != null)
	check(cs.size() >= 15 and tables_ok, "%d lootable containers, each with its area's loot table" % cs.size())

	# Spawn zone and navigation.
	var pop := xs.population
	var z := pop.zone(&"xs_7go")
	var map := (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var inside := s.global_position + inward * 5.0 + Vector3(0, 0.3, 0)
	var nav_in := NavigationServer3D.map_get_closest_point(map, inside)
	var in_store := nav_in.z > 102.7 and nav_in.z < 102.5 + layout.depth and nav_in.x > s.global_position.x - layout.width * 0.5 and nav_in.x < s.global_position.x + layout.width * 0.5
	check(z != null and z.respawn == InfectedSpawnZone.Respawn.NEVER and z.max_count == 2 and in_store and Vector2(nav_in.x - inside.x, nav_in.z - inside.z).length() < 2.5,
		"its spawn zone xs_7go (2, never respawns) and the navmesh reaches inside the store (zone %s, nearest %s to %s)" % [z != null, nav_in.snapped(Vector3.ONE * 0.1), inside.snapped(Vector3.ONE * 0.1)])
	var counter : LootContainer
	for c in cs:
		if String(c.get_container_id()).contains("/counter/"):
			counter = c
	var path := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, START), NavigationServer3D.map_get_closest_point(map, counter.global_position + counter.global_transform.basis.z * 1.0), true)
	var end_ok := !path.is_empty() and path[path.size() - 1].distance_to(NavigationServer3D.map_get_closest_point(map, counter.global_position + counter.global_transform.basis.z * 1.0)) < 0.6
	check(counter != null and end_ok, "a path leads from the start on Lane A to the 7GO counter (%.0f m)" % _length(path))

	# WP-037 shutters do not cover the shop front.
	var x0 := s.global_position.x - layout.width * 0.5
	var x1 := s.global_position.x + layout.width * 0.5
	var covered := XinyiSouthDressing.SHUTTERS.filter(func(sp): return sp[1] > x0 and sp[0] < x1)
	check(covered.is_empty(), "no shutter covers the 7GO front (x %.1f..%.1f)" % [x0, x1])


func _length(path: PackedVector3Array) -> float:
	var l := 0.0
	for i in range(1, path.size()):
		l += path[i].distance_to(path[i - 1])
	return l
