extends "res://tools/qa/test_case.gd"
## WP-048: infected on streamed Taipei 101 floors (story mode). A loaded office storey gets a navmesh and
## two spawn zones; infected spawn there (on the floor, on the navmesh, within the budget) and can path
## to the fire-stair door. When the floor unloads its infected are stored, not killed; when it loads
## again the same number comes back. The lobby's south entrance is open.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var p : EFTPlayer
var streamer : T101FloorStreamer
var fp : T101FloorPopulation
var pop : PopulationManager


func _floor_infected(key: String) -> Array:
	var ids := fp.zones_of(key).map(func(z): return z.zone_id)
	return pop.managed.filter(func(i): return is_instance_valid(i) and i.get_parent() != pop.pool and !i.is_dead and i.get_meta(&"spawn_zone", &"") in ids)


## Puts the player (held, no physics) on floor [param f] at (x, z) in the south arm, facing out of the
## window (so both spawn zones, in the east and west arms, are out of view), and waits for the floor.
func _go_to(f: int, x := 0.0, z := 24.0) -> void:
	p.set_physics_process(false)
	p.velocity = Vector3.ZERO
	p.global_position = Vector3(x, T101Spec.elevation(f) + 1.0, z)
	p.rotation.y = PI   # facing +Z
	await wait_until(func(): return streamer.is_loaded("T:%d" % f) and !streamer.is_building(), 30.0)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var region := get_tree().current_scene as TaipeiRegion
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	streamer = get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	fp = region.floor_population
	pop = PopulationManager.find(get_tree())
	check(fp != null and pop != null and region.dressing.get_node_or_null("Barricade_tower_south") == null and region.dressing.get_node_or_null("Barricade_tower_east") != null,
		"story mode: floor population present; the lobby's south entrance is open, the east one still barricaded")
	pop.auto_spawn = true

	# 33F: navmesh, zones.
	await _go_to(33)
	var ready := await wait_until(func(): return fp.is_ready("T:33"), 30.0)
	var nav : T101FloorNav = fp.floors["T:33"].nav if fp.floors.has("T:33") else null
	var zones := fp.zones_of("T:33")
	var registered := zones.all(func(z): return pop.zones.has(z) and z.enabled)
	check(ready and nav and nav.navigation_mesh.get_polygon_count() > 50 and zones.size() == 2 and registered,
		"33F gets a navmesh (%d polygons; parse %.1f ms on the main thread, bake %.0f ms on a worker) and two spawn zones" % [nav.navigation_mesh.get_polygon_count() if nav and nav.navigation_mesh else 0, nav.parse_ms if nav else 0.0, nav.bake_ms if nav else 0.0])

	# Spawns.
	var spawned := await wait_until(func(): return _floor_infected("T:33").size() >= 3, 25.0)
	await seconds(1.0)   # newly spawned bodies drop the 0.1 m onto the floor
	var on_floor := _floor_infected("T:33")
	var map := p.get_world_3d().navigation_map
	var y20 := T101Spec.elevation(33)
	var placed := on_floor.all(func(i): return absf(i.global_position.y - y20) < 0.6 and NavigationServer3D.map_get_closest_point(map, i.global_position).distance_to(i.global_position) < 0.7)
	var where := on_floor.map(func(i): return "y%+.2f nav %.2f" % [i.global_position.y - y20, NavigationServer3D.map_get_closest_point(map, i.global_position).distance_to(i.global_position)])
	check(spawned and placed and pop.alive_total <= pop.global_budget, "%d infected spawn on 33F, standing on its navmesh (budget %d/%d) %s" % [on_floor.size(), pop.alive_total, pop.global_budget, where])

	# Path to a fire-stair door.
	var used := T101LiftPlan.occupied_slots(33)
	var door := Vector3.INF
	for slot in [0, 5]:
		if !used.has(Vector2i(T101LiftPlan.FACE_NORTH, slot)):
			var n := T101LiftPlan.face_normal(T101LiftPlan.FACE_NORTH)
			var t := T101LiftPlan.face_tangent(T101LiftPlan.FACE_NORTH)
			door = n * (T101Spec.CORE_HALF + 0.8) + t * T101LiftPlan.SLOT_OFFSETS[slot] + Vector3(0, y20, 0)
			break
	# The door's reach over the floor: 20 sampled navmesh points in each zone (seeded, so the same points
	# every run; spawn spots vary).
	var rng := RandomNumberGenerator.new()
	rng.seed = 20
	# WP-158 (KI-040): aisles across the desk rows and clear meeting-room doorways took this from 16 of 40 to 37;
	# points the navmesh puts on desk tops (0.7 m up) are not where anyone walks, so only floor-level ones count.
	var reach := 0
	var samples := 0
	var lost := []
	for z in zones:
		for k in 20:
			var q := NavigationServer3D.map_get_closest_point(map, (z as InfectedSpawnZone).random_point(rng))
			if q.y - y20 > 1.0:
				continue
			var path := NavigationServer3D.map_get_path(map, q, door, true)
			samples += 1
			if path.size() >= 2 and path[path.size() - 1].distance_to(door) < 1.0:
				reach += 1
			else:
				lost.append(q.snapped(Vector3.ONE * 0.1))
	check(door != Vector3.INF and samples >= 30 and reach >= 0.9 * samples,
		"infected can path across 33F to the fire-stair door from %d of %d floor-level sampled spots in the zones (90%% needed; cut off: %s)" % [reach, samples, lost])

	# Unload: stored, not killed.
	var n20 := on_floor.size()
	var killed0 := zones.map(func(z): return int(pop.zone_state[z.zone_id].killed))
	var ids := zones.map(func(z): return z.zone_id)
	pop.auto_spawn = false
	await _go_to(89, 0.0, 12.0)
	await wait_until(func(): return !streamer.is_loaded("T:33"), 10.0)
	await frames(5)
	var stored_n : int = ids.map(func(z): return int(pop.stored.get(z, 0))).reduce(func(a, b): return a + b, 0)
	var killed1 := ids.map(func(z): return int(pop.zone_state[z].killed))
	var left := pop.managed.filter(func(i): return is_instance_valid(i) and i.get_parent() != pop.pool and i.get_meta(&"spawn_zone", &"") in ids)
	check(!streamer.is_loaded("T:33") and stored_n == n20 and killed1 == killed0 and left.is_empty() and !ids.any(func(z): return pop.zone(z) != null),
		"riding up to 60F unloads 33F: its %d infected are stored (%d), none killed, its zones removed" % [n20, stored_n])

	# Reload: they come back by count (automatic spawning stays off: only the stored ones return).
	await _go_to(33)
	await wait_until(func(): return fp.is_ready("T:33"), 30.0)
	await wait_until(func(): return _floor_infected("T:33").size() >= n20, 10.0)
	var back := _floor_infected("T:33").size()
	var stored_after : int = ids.map(func(z): return int(pop.stored.get(z, 0))).reduce(func(a, b): return a + b, 0)
	check(back == n20 and stored_after == 0 and pop.alive_total <= pop.global_budget, "back on 33F the same %d infected return (%d), none left stored (%d; alive %d of %d)" % [n20, back, stored_after, pop.alive_total, pop.global_budget])
	Damageable.god_mode = false
	p.set_physics_process(true)
