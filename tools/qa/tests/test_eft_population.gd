extends "res://tools/qa/test_case.gd"
## WP-025: infected population. KI-047 (WP-097): spawns keep 0.9 m clear of live infected. Automatic spawning is off in tests until enabled; with it on, zones
## fill up to their max and the global budget is never exceeded; spawns are on the navmesh, out of the
## player's view and away from the player; far unseen infected despawn (not counted as kills); LOD tiers
## by distance; killing a NEVER zone's infected clears it for good, also after save/load; free roam
## spawns nothing; kill_all; performance with 40 infected (recorded).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_population_%d" % OS.get_process_id()   # parallel stress runs must not share a slot
const WATCH := Vector3(-40.0, 1.2, 165.0)   # Lane A x Lane B: all four zones within 90 m

var p : EFTPlayer
var pop : PopulationManager


func _put(pos: Vector3, look: Vector3) -> void:
	place_player(p, pos, look)
	await frames(3)


func _clear_world() -> void:
	pop.auto_spawn = false
	pop.kill_all()
	await seconds(0.3)
	for inf in pop.managed.duplicate():
		if is_instance_valid(inf) and inf.get_parent() != pop.pool:
			ObjectPool.release_node(inf)
	await frames(3)
	pop.managed.clear()
	pop.alive_total = 0
	for z in _dz(pop):
		z.alive = 0
		pop.zone_state[z.zone_id] = {"killed": 0, "cleared": false, "cleared_at": 0.0}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	Damageable.god_mode = true   # the player is not the subject here
	await _put(WATCH, WATCH + Vector3(0, 0, 10))
	await seconds(1.5)
	var zone_sum := 0
	for z in XinyiSouth.SPAWN_ZONES:
		zone_sum += int(z[2])
	# KI-079: the zones of the hospital, the lanes, the station and the lab are added after Xinyi South's and are known too. The numbers below are Xinyi South's.
	var others := []
	for z in pop.zones.duplicate():
		if !XinyiSouth.SPAWN_ZONES.any(func(x): return x[0] == z.zone_id) and !String(z.zone_id).begins_with("t101_"):
			others.append(z.zone_id)
			pop.zones.erase(z)
	check(others.size() >= NangangLab.SPAWN_ZONES.size() + XinyiHospital.SPAWN_ZONES.size() + AnheLanes.SPAWN_ZONES.size(), "the city's other zones are known to it too (%d)" % others.size())
	check(pop != null and _dz(pop).size() == XinyiSouth.SPAWN_ZONES.size() and !pop.auto_spawn and pop.alive_total == 0 and EntityRegistry.count(&"infected") == 0,
		"Xinyi South has a population manager with its %d zones (WP-036 plan); tests start with automatic spawning off (nothing spawned)" % _dz(pop).size())

	# Fill up: budget and zone caps, out of view, away from the player, on the navmesh.
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var spawns := []
	var bad_spawns := []
	var crowded := []   # KI-047 (WP-097): a zone spawn inside another live infected's clearance
	pop.infected_spawned.connect(func(inf, zid):
		var pos : Vector3 = inf.global_position
		spawns.append(zid)
		if zid != &"":
			for other in EntityRegistry.get_in_radius(&"infected", pos, PopulationManager.SPAWN_CLEARANCE * 0.95):
				if other != inf:
					crowded.append([zid, pos])
		var on_nav := NavigationServer3D.map_get_closest_point(map, pos).distance_to(pos) < 0.8
		if zid == &"":
			return   # console spawns (spawn_at without a zone) are not checked
		if pop._seen(pos + Vector3(0, 1.2, 0)) or pos.distance_to(p.global_position) < pop.min_spawn_distance or !on_nav or !pop.zone(zid).contains(pos):
			bad_spawns.append([zid, pos]))
	pop.global_budget = 8
	pop.auto_spawn = true
	var max_alive := 0
	var zone_over := false
	for i in 50:
		await seconds(0.2)
		max_alive = maxi(max_alive, pop.alive_total)
		for z in _dz(pop):
			zone_over = zone_over or z.alive > z.max_count
	check(max_alive == 8 and pop.alive_total == 8 and !zone_over and EntityRegistry.count(&"infected") == 8,
		"with a budget of 8 the zones fill to exactly 8 alive (never more, no zone over its max) in 10 s")
	check(spawns.size() == 8 and bad_spawns.is_empty(), "every spawn is on the navmesh, inside its zone, out of view and at least %.0f m away %s" % [pop.min_spawn_distance, bad_spawns])
	pop.global_budget = zone_sum   # the district's normal budget (12) is below the zones' sum on purpose
	await wait_until(func(): return pop.alive_total == zone_sum, 12.0)
	var full_total := pop.alive_total
	check(full_total == zone_sum and _dz(pop).all(func(z): return z.alive == z.max_count), "raising the budget to the zones' sum fills every zone to its max (%d of %d)" % [full_total, zone_sum])
	var probe : Vector3 = (EntityRegistry.get_entities(&"infected")[0] as Node3D).global_position
	check(crowded.is_empty() and pop._crowded(probe) and !pop._crowded(probe + Vector3(0, 5.0, 0)),
		"KI-047: no zone spawn lands within %.1f m of a live infected (%d spawns; crowded %s); the check finds one standing there and none 5 m above" % [PopulationManager.SPAWN_CLEARANCE, spawns.size(), crowded])

	# Despawn far and unseen; not counted as kills.
	pop.auto_spawn = false
	# Spawn spots are random within the zones (66-97 m from the far point): a 50 m despawn line keeps the check deterministic.
	# Count despawns before moving: the manager may tick during the move.
	var despawned := []
	pop.infected_despawned.connect(func(inf): despawned.append(inf))
	pop.despawn_distance = 50.0
	# KI-042 (WP-097): one that spotted the player while the zones filled hunts him and rightly stays (a pursuer is
	# not shaken off): the likeliest of the two reasons one stayed (2 of 18 under load; the other, being seen, does not
	# fit a player facing away). The subject here is the unalerted.
	for inf in pop.managed:
		if is_instance_valid(inf):
			inf.perception.reset()
	await _put(Vector3(-5.0, 1.2, 40.0), Vector3(0, 1.2, 0))   # Xinyi Rd far north, facing away
	var far_alive := func(): return pop.managed.filter(func(inf): return is_instance_valid(inf) and inf.get_parent() != pop.pool and inf.global_position.distance_to(p.global_position) > pop.despawn_distance).size()
	await wait_until(func(): return despawned.size() > 0 and far_alive.call() == 0, 8.0)
	var far_list := pop.managed.filter(func(inf): return inf.global_position.distance_to(p.global_position) > pop.despawn_distance and inf.get_parent() != pop.pool)
	var far_left := far_list.size()
	for inf in far_list:
		print("DIAG far infected at %s: state %d target %s seen %s dead %s" % [inf.global_position, inf.perception.state, inf.perception.target, pop._seen(inf.global_position + Vector3(0, 1.2, 0)), inf.is_dead])
	var kills := 0
	for k in pop.zone_state:
		kills += int(pop.zone_state[k].killed)
	check(despawned.size() > 0 and far_left == 0 and kills == 0 and pop.alive_total == full_total - despawned.size(),
		"walking away: %d infected beyond %.0f m despawn back to the pool, not counted as kills (far left %d, kills %d, alive %d)" % [despawned.size(), pop.despawn_distance, far_left, kills, pop.alive_total])
	pop.despawn_distance = 100.0

	# LOD tiers.
	await _clear_world()
	await _put(WATCH, WATCH + Vector3(0, 0, 10))
	pop.despawn_distance = 1000.0
	var near := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, WATCH + Vector3(0, -1, -20)))
	# The district navmesh is ~100 m across: the reduced and frozen ones stand on the street to the north.
	var mid := pop.spawn_at(Vector3(-40.0, 0.3, 85.0))
	var farv := pop.spawn_at(Vector3(-40.0, 0.3, 30.0))
	await seconds(0.6)
	var dm := mid.global_position.distance_to(p.global_position)
	var dfar := farv.global_position.distance_to(p.global_position)
	check(near.lod == Infected.Lod.FULL and mid.lod == Infected.Lod.REDUCED and farv.lod == Infected.Lod.FROZEN
		and farv.process_mode == Node.PROCESS_MODE_DISABLED and is_equal_approx(mid.perception.interval_scale, Infected.REDUCED_PERCEPTION_SCALE)
		and near.process_mode != Node.PROCESS_MODE_DISABLED,
		"LOD: full at 20 m, reduced at %.0f m (perception x%.0f slower), frozen at %.0f m (processing off)" % [dm, Infected.REDUCED_PERCEPTION_SCALE, dfar])
	pop.despawn_distance = 100.0

	# Clearing a NEVER zone; it stays cleared, also after save/load.
	await _clear_world()
	var alley := pop.zone(&"xs_alley_c")
	var cleared := []
	pop.zone_cleared.connect(func(z): cleared.append(z))
	for zp in [Vector3(-80.5, 0.2, 110.0), Vector3(-80.5, 0.2, 125.0)]:
		pop.spawn_at(NavigationServer3D.map_get_closest_point(map, zp), &"xs_alley_c")
	await frames(3)
	pop.kill_all()
	await frames(3)
	pop.auto_spawn = true
	await seconds(3.0)
	check(cleared == [&"xs_alley_c"] and pop.is_cleared(&"xs_alley_c") and alley.alive == 0 and int(pop.zone_state[&"xs_alley_c"].killed) == 2,
		"killing the alley's 2 infected clears it; it does not respawn (NEVER)")
	pop.auto_spawn = false
	await _clear_world()
	pop.zone_state[&"xs_alley_c"] = {"killed": 2, "cleared": true, "cleared_at": pop.play_time}
	await _put(WATCH, WATCH + Vector3(0, 0, 10))
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return !is_instance_valid(pop), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	pop = PopulationManager.find(get_tree())
	p = find_player() as EFTPlayer
	check(pop != null and pop.is_cleared(&"xs_alley_c") and !pop.is_cleared(&"xs_lot") and int(pop.zone_state[&"xs_alley_c"].killed) == 2,
		"after loading, the alley is still cleared")
	CogitoSceneManager.delete_save_slot(SLOT)

	# Free roam: no spawning.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	pop.auto_spawn = true
	await seconds(3.0)
	var fr_alive := pop.alive_total
	GameMode.set_mode(GameMode.Mode.STORY)
	check(fr_alive == 0, "in free roam the population applies no pressure (nothing spawns)")
	pop.auto_spawn = false

	# Performance: 40 active infected near the player.
	await _put(WATCH, WATCH + Vector3(0, 0, 10))
	await seconds(1.0)
	var base := 0.0
	for i in 60:
		await get_tree().physics_frame
		base += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	base /= 60.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 25
	var n := 0
	while n < 40:
		var c := Vector3(rng.randf_range(-60.0, -30.0), 0.2, rng.randf_range(145.0, 185.0))
		var pt := NavigationServer3D.map_get_closest_point(map, c)
		if pt.distance_to(c) < 2.0 and pt.distance_to(p.global_position) > 4.0:
			if pop.spawn_at(pt):
				n += 1
	await seconds(2.0)
	var loaded := 0.0
	var tick_max := 0
	var tick_sum := 0
	var tick_n := 0
	var last_tick := pop.ticks
	for i in 120:
		await get_tree().physics_frame
		loaded += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		if pop.ticks != last_tick:
			last_tick = pop.ticks
			tick_max = maxi(tick_max, pop.last_tick_usec)
			tick_sum += pop.last_tick_usec
			tick_n += 1
	var tick_mean := float(tick_sum) / maxi(tick_n, 1)
	loaded /= 120.0
	var ai_ms := (loaded - base) * 1000.0
	var full := pop.managed.filter(func(inf): return inf.lod == Infected.Lod.FULL).size()
	print("PERF population: %d infected (%d full LOD): physics %.2f ms -> %.2f ms per frame (AI +%.2f ms); manager tick mean %.3f ms, max %.3f ms over %d ticks" % [pop.alive_total, full, base * 1000.0, loaded * 1000.0, ai_ms, tick_mean / 1000.0, tick_max / 1000.0, tick_n])
	check(pop.alive_total == 40 and full == 40 and tick_n > 0 and tick_mean < 2000.0, "40 infected spawned in full LOD; the manager tick averages %.3f ms, under 2 ms (AI physics +%.2f ms per frame, recorded)" % [tick_mean / 1000.0, ai_ms])
	var killed := pop.kill_all()
	check(killed == 40 and pop.alive_total == 0, "kill_all kills every managed infected (%d)" % killed)
	Damageable.god_mode = false


## The district's own zones: streamed Taipei 101 floors add theirs (WP-048, ids "t101_...").
func _dz(pop: PopulationManager) -> Array:
	return pop.zones.filter(func(z): return !String(z.zone_id).begins_with("t101_"))
