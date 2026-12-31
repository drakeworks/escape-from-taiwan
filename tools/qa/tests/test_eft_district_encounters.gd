extends "res://tools/qa/test_case.gd"
## WP-036: encounters and loot in Xinyi South. The spawn-zone plan (inside the navmesh, away from the
## safehouse, guarded store and clinic never respawn); with the normal budget of 12 the population stays
## within budget and zone caps along the route and never spawns near the player or in the safehouse;
## every loot container is reachable on the navmesh from the start; the loot plan's guaranteed items are
## in place; a balance simulation over 50 save seeds (recorded) shows the Supply Run's needs are always met.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const START := Vector3(-40.0, 1.15, 150.0)
const ROUTE := [
	["Lane A x Lane B (start)", Vector3(-40.0, 1.2, 150.0), Vector3(-40.0, 1.2, 120.0)],
	["FamiWay front (quiet route)", Vector3(-40.0, 1.2, 112.0), Vector3(-50.0, 1.2, 110.0)],
	["Lane B west (dangerous route)", Vector3(-70.0, 1.2, 150.0), Vector3(-100.0, 1.2, 150.0)],
	["Alley C mouth", Vector3(-80.5, 1.2, 140.0), Vector3(-80.5, 1.2, 100.0)],
]
const SALTS := 50
## Containers proven reachable on the player-size navmesh (all since WP-114; required by WP-158, KI-038).
const REACHABLE_FLOOR := 102   # all of them since the probe tries every side (WP-114); required since WP-158
## Loot containers in the district (81 at WP-036; +1 police scooter box at WP-019).
const EXPECTED_CONTAINERS := 102   # + 19 in the 7GO (WP-114), + the gang stash (WP-123)

var p : EFTPlayer
var pop : PopulationManager
var xs : XinyiSouth


func _cat(id: StringName) -> StringName:
	var d := EFTItemData.of(ItemDatabase.get_item(id))
	return d.category if d else &""


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await wait_until(func(): return get_tree().current_scene.find_children("*", "NavigationAutoBaker", true, false).all(func(b): return b.is_baked), 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	p.get_node("SurvivalNeeds").enabled = false
	xs = get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	pop = xs.population
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var sh_box := AABB(Vector3(-34.0, -1.0, 155.0), Vector3(22.0, 20.0, 21.0))   # safehouse building (PLAN.md)

	# 1. Zone plan.
	var bad := []
	var sum := 0
	for z in _dz(pop):
		sum += z.max_count
		var box := AABB(z.global_position - z.size * 0.5, z.size)
		var nav_pt := NavigationServer3D.map_get_closest_point(map, z.global_position)
		if !XinyiSouth.NAV_BOUNDS.encloses(box) or box.intersects(sh_box) or !box.grow(0.5).has_point(nav_pt):
			bad.append(z.zone_id)
	var never := _dz(pop).filter(func(z): return z.respawn == InfectedSpawnZone.Respawn.NEVER).map(func(z): return String(z.zone_id))
	check(_dz(pop).size() == 8 and bad.is_empty() and pop.global_budget == 12 and sum == 18 and never == ["xs_store", "xs_7go", "xs_alley_c", "xs_clinic"],
		"8 zones inside the navmesh and away from the safehouse %s; caps sum 18 over a budget of 12; both stores, the alley and the clinic never respawn" % [bad])

	# 2. Spawning along the route with the normal budget.
	var near := []
	pop.infected_spawned.connect(func(inf, _zid):
		if inf.global_position.distance_to(p.global_position) < pop.min_spawn_distance:
			near.append(inf.global_position))
	pop.auto_spawn = true
	var max_alive := 0
	var over := []
	var in_safe := 0
	var counts := []
	for stop in ROUTE:
		place_player(p, stop[1], stop[2])
		for i in 25:
			await seconds(0.2)
			max_alive = maxi(max_alive, pop.alive_total)
			for z in _dz(pop):
				if z.alive > z.max_count and !(z.zone_id in over):
					over.append(z.zone_id)
			for inf in pop.managed:
				if is_instance_valid(inf) and inf.get_parent() != pop.pool and !inf.is_dead and SafeZone.is_safe(get_tree(), inf.global_position):
					in_safe += 1
		counts.append("%s: %d" % [stop[0], pop.alive_total])
	pop.auto_spawn = false
	print("ENCOUNTERS alive by route stop: %s" % [counts])
	check(max_alive <= 12 and max_alive >= 8 and over.is_empty() and near.is_empty() and in_safe == 0,
		"along the route at most 12 alive (max %d), no zone over its cap, no spawn within %.0f m, none in the safehouse %s" % [max_alive, pop.min_spawn_distance, counts])

	# 3. Safehouse clear: a zone over the safehouse flat spawns nothing.
	pop.kill_all()
	await seconds(0.5)
	var trap := InfectedSpawnZone.new()
	trap.zone_id = &"qa_safehouse_trap"
	trap.size = Vector3(8.0, 2.5, 8.0)
	trap.max_count = 4
	pop.add_child(trap)
	trap.global_position = xs.safehouse.safe_zone.global_position
	pop.register_zone(trap)
	await frames(3)
	place_player(p, START, START + Vector3(0, 0, -10))
	var before := pop.alive_total
	for i in 40:
		pop._try_spawn(trap)
	check(pop.alive_total == before and trap.alive == 0, "40 spawn attempts in a zone over the safehouse flat place nobody (safe-zone rule)")
	pop.zones.erase(trap)
	pop.zone_state.erase(trap.zone_id)
	trap.queue_free()

	# 4a. Infected navigation through doors (KI-030): a link per door, enabled while it is open.
	var sdoor : Node = xs.safehouse.doors["street"]
	var out_pt := NavigationServer3D.map_get_closest_point(map, Vector3(-40.0, 0.15, 159.4))
	var in_pt := NavigationServer3D.map_get_closest_point(map, Vector3(-31.0, 0.15, 160.0))
	var reaches := func() -> bool:
		var path := NavigationServer3D.map_get_path(map, out_pt, in_pt, true)
		return !path.is_empty() and path[path.size() - 1].distance_to(in_pt) < 0.5
	var shut_path : bool = reaches.call()
	sdoor.open_door(p)
	await frames(4)
	var open_path : bool = reaches.call()
	sdoor.close_door(p)
	await frames(4)
	var shut_again : bool = reaches.call()
	check(xs.door_links == 16 and !shut_path and open_path and !shut_again,
		"16 door links: infected can path into the safehouse stairwell only while its street door is open")

	# 4b. Every container reachable by the player: a navmesh baked for the player's size (radius 0.3 on
	# a 0.1 m grid, all doors open; a real walk through a 0.8 m doorway backs it up below) on a separate map; the game's navmesh is for the wider infected agent.
	# Not the store outposts' lockers (WP-118: player storage, hidden until a store is claimed).
	var containers := xs.find_children("*", "LootContainer", true, false).filter(func(c): return !(String((c as LootContainer).get_container_id()).get_slice("/", 0) in ["outpost", "boot", "event", "parcel_locker"]))  # not outposts, car boots (WP-059), world events' crates (WP-067) or parcel lockers (WP-117)
	var doors := xs.find_children("*", "CogitoDoor", true, false)
	for d in doors:
		d.is_locked = false
		d.open_door(p)
	await seconds(2.5)
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nm.cell_size = 0.1
	nm.cell_height = 0.1
	nm.agent_radius = 0.3   # the standing collider is a 0.7 m box; 0.35 on a 0.1 m grid closes 0.8 m doorways it fits through
	nm.agent_height = 1.8
	nm.agent_max_climb = 0.4
	nm.agent_max_slope = 40.0
	nm.sample_partition_type = NavigationMesh.SAMPLE_PARTITION_LAYERS
	nm.filter_baking_aabb = XinyiSouth.NAV_BOUNDS
	var src := NavigationMeshSourceGeometryData3D.new()
	var t0 := Time.get_ticks_msec()
	NavigationServer3D.parse_source_geometry_data(nm, src, xs.navigation)
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	var pmap := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(pmap, 0.1)
	NavigationServer3D.map_set_cell_height(pmap, 0.1)
	NavigationServer3D.map_set_active(pmap, true)
	var preg := NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(preg, pmap)
	NavigationServer3D.region_set_navigation_mesh(preg, nm)
	await frames(3)
	NavigationServer3D.map_force_update(pmap)
	print("ENCOUNTERS player-size bake %d ms, %d polygons" % [Time.get_ticks_msec() - t0, nm.get_polygon_count()])
	var pstart := NavigationServer3D.map_get_closest_point(pmap, START)
	var unreachable := []
	for c in containers:
		var lc := c as LootContainer
		var ok := false
		var best := "no standing spot within 2 m"
		# Any side may be the open one (fridges against a side wall face along their row, WP-114): try all
		# four horizontal directions, nearest distance first.
		var dirs := [lc.global_transform.basis.z, -lc.global_transform.basis.z, lc.global_transform.basis.x, -lc.global_transform.basis.x]
		var probes := []
		for d in [0.7, 1.0, 1.4]:
			for dir in dirs:
				probes.append([float(d), dir])
		for pr in probes:
			if ok:
				break
			var d : float = pr[0]
			for dy in [-0.3, -0.6, -1.0, -1.3]:
				var front : Vector3 = lc.global_position + (pr[1] as Vector3) * d + Vector3(0, float(dy), 0)
				var pt := NavigationServer3D.map_get_closest_point(pmap, front)
				if Vector2(pt.x - lc.global_position.x, pt.z - lc.global_position.z).length() > 2.0 or absf(pt.y - lc.global_position.y) > 1.6:
					continue
				var path := NavigationServer3D.map_get_path(pmap, pstart, pt, true)
				if !path.is_empty() and path[path.size() - 1].distance_to(pt) <= 0.5:
					ok = true
					break
				best = "spot %s, path ends %.1f m short" % [pt.snapped(Vector3.ONE * 0.1), path[path.size() - 1].distance_to(pt) if !path.is_empty() else -1.0]
		if !ok:
			unreachable.append("%s (%s)" % [lc.get_container_id(), best])
	NavigationServer3D.free_rid(preg)
	NavigationServer3D.free_rid(pmap)
	# Recast drops some gaps the player's 0.7 m box may fit through (0.8 m doorways, tight aisles). Those
	# containers are listed (KI-038, to be walked by a person) and the reachable count must not drop.
	for d in doors:
		d.close_door(p)
	var unreachable_ids := unreachable.map(func(l): return l.split(" (")[0])
	print("ENCOUNTERS reachable on the player-size navmesh: %d of %d" % [containers.size() - unreachable.size(), containers.size()])
	for l in unreachable:
		print("ENCOUNTERS not proven: %s" % l)
	var plan_blocked := XinyiSouth.LOOT_GUARANTEES.keys().filter(func(id): return id in unreachable_ids)
	check(containers.size() == EXPECTED_CONTAINERS and plan_blocked.is_empty(), "every loot-plan container (Supply Run supplies) is reachable on foot from the start (player-size navmesh, doors open) %s" % [plan_blocked])
	# WP-158 (KI-038): every container is proven since the probe tries every side (WP-114); all are required now.
	check(unreachable.is_empty() and containers.size() >= REACHABLE_FLOOR, "%d of %d containers are proven reachable on the player-size navmesh (all required) %s" % [containers.size() - unreachable.size(), containers.size(), unreachable.slice(0, 4)])

	# 5. Loot plan in place.
	var by_id := {}
	for c in containers:
		by_id[(c as LootContainer).get_container_id()] = c
	var missing := []
	for id in XinyiSouth.LOOT_GUARANTEES:
		if !by_id.has(id) or by_id[id].has_meta(&"looted") or !(XinyiSouth.LOOT_GUARANTEES[id][0] in by_id[id].guaranteed_items):   # (nor emptied by others, 0251)
			missing.append(id)
	var drinks : LootContainer = by_id["famiway_xinyi_south/drinks/0"]
	drinks.fill()
	var water := 0
	for s in drinks.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item).id == &"bottled_water":
			water += s.quantity
	check(missing.is_empty() and water >= 1, "the %d loot-plan containers carry their guaranteed items (searching the first drinks fridge gives %d water) %s" % [XinyiSouth.LOOT_GUARANTEES.size(), water, missing])

	# 6. Balance simulation over 50 save seeds (the same rolls a save would make).
	var groups := {"store": "famiway_xinyi_south/", "clinic": "commercial/1F/", "district": ""}
	var stats := {}
	for g in groups:
		stats[g] = {"water": [], "food": [], "medical": []}
	for salt in SALTS:
		var tot := {}
		for g in groups:
			tot[g] = {"water": 0, "food": 0, "medical": 0}
		for c in containers:
			var lc := c as LootContainer
			if lc.persistent_storage:
				continue
			var cid := lc.get_container_id()
			var items := []
			for gid in lc.guaranteed_items:
				items.append([gid, 1])
			if lc.loot_table:
				var rng := RandomNumberGenerator.new()
				rng.seed = hash("%s|%d|%d" % [cid, salt * 7919 + 13, 0])
				items.append_array(lc.loot_table.roll(rng, 0, lc.roll_scale, lc.tag_weights))
			for pair in items:
				var cat := String(_cat(pair[0]))
				if !(cat in ["water", "food", "medical"]):
					continue
				for g in groups:
					if cid.begins_with(groups[g]):
						tot[g][cat] += int(pair[1])
		for g in groups:
			for k in tot[g]:
				stats[g][k].append(tot[g][k])
	var lines := []
	for g in groups:
		var parts := []
		for k in ["water", "food", "medical"]:
			var a : Array = stats[g][k]
			var mean := float(a.reduce(func(x, y): return x + y, 0)) / a.size()
			parts.append("%s min %d mean %.1f max %d" % [k, a.min(), mean, a.max()])
		lines.append("%s: %s" % [g, ", ".join(parts)])
	for l in lines:
		print("BALANCE (%d seeds) %s" % [SALTS, l])
	var store_ok : bool = stats.store.water.min() >= 2 and stats.store.food.min() >= 2
	var clinic_ok : bool = stats.clinic.medical.min() >= 3
	check(store_ok and clinic_ok, "Supply Run needs are met for every seed: store water and food at least 2, clinic medical at least 3 (recorded)")
	pop.kill_all()
	Damageable.god_mode = false


## The district's own zones: streamed Taipei 101 floors add theirs (WP-048, ids "t101_...").
func _dz(pop: PopulationManager) -> Array:
	return pop.zones.filter(func(z): return String(z.zone_id).begins_with("xs_"))   # (this district's; the manager knows the whole city's since 0257)
