extends "res://tools/qa/test_case.gd"
## WP-169 stage 1 (D-245): outbreak dressing along the main roads of Songshan, Keelung, Tamsui and New Taipei;
## WP-189 (D-257): cars left askew and up on the kerb, broken glass; the corridor unchanged.
## WP-181 (D-252): and Taipei's roads beyond the tower's 450 m (Taipei has no street navmesh in play: its
## paths are test_eft_city_routes', which bakes the streets with the dressing in place).
## For each region: the dressing is there (cars where the road is wide enough, scooters, litter); a clear
## corridor of at least RouteDressing.clear_width stays open down every road; nothing stands on an
## exclusion (arrivals, exits, pumps, the truck, the market); nothing overlaps what the region built; the
## navmesh still runs end to end along every road; the same seed builds the same dressing.

const REGIONS := [
	["res://game/world/regions/songshan/songshan_region.tscn", "Songshan", &"songshan_region"],
	["res://game/world/regions/keelung/keelung_region.tscn", "Keelung", &"keelung_region"],
	["res://game/world/regions/tamsui/tamsui_region.tscn", "Tamsui", &"tamsui_region"],
	["res://game/world/regions/new_taipei/new_taipei_landing.tscn", "New Taipei", &"new_taipei_landing"],
	["res://game/world/regions/taipei/taipei_region.tscn", "Taipei", &""],
]


func _region(group: StringName) -> Node:
	if group != &"":
		return get_tree().get_first_node_in_group(group)
	return get_tree().current_scene if get_tree().current_scene is TaipeiRegion else null


func _road_path_ok(map: RID, r: Dictionary) -> Array:
	var f := RouteDressing.road_frame(r.rect)
	var y : float = r.get("y", 0.0)
	var a := Vector3(f.from + 8.0, y, f.centre) if f.axis == "x" else Vector3(f.centre, y, f.from + 8.0)
	var b := Vector3(f.to - 8.0, y, f.centre) if f.axis == "x" else Vector3(f.centre, y, f.to - 8.0)
	var pa := NavigationServer3D.map_get_closest_point(map, a)
	var pb := NavigationServer3D.map_get_closest_point(map, b)
	var path := NavigationServer3D.map_get_path(map, pa, pb, true)
	var length := 0.0
	for i in range(1, path.size()):
		length += path[i - 1].distance_to(path[i])
	var straight := a.distance_to(b)
	var ok := path.size() > 1 and path[-1].distance_to(pb) < 1.0 and length < straight * 1.25 + 6.0 \
		and pa.distance_to(a) < 3.0 and pb.distance_to(b) < 3.0
	return [ok, length, straight]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	var totals := {}
	for reg in REGIONS:
		var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
		CogitoSceneManager.start_new_game(reg[0])
		await wait_until(func(): return _scene_id() != before and _region(reg[2]) != null, 120.0)
		var scene : Node = _region(reg[2])
		await seconds(2.0)
		var taipei : bool = scene is TaipeiRegion
		var d : RouteDressing = scene.get("route_dressing" if taipei else "dressing")
		check(d != null and is_instance_valid(d), "%s has route dressing" % reg[1])
		if d == null:
			continue
		var name_s : String = reg[1]
		totals[name_s] = [d.car_transforms.size(), d.scooter_transforms.size(), d.litter_count, d.skipped_blocked]
		check(d.scooter_transforms.size() > 4 and d.litter_count > 20,
			"%s: %d cars, %d scooters, %d litter (%d skipped where the region already built)" % [name_s, d.car_transforms.size(), d.scooter_transforms.size(), d.litter_count, d.skipped_blocked])
		# The corridor.
		var narrowest := INF
		for r in d.roads:
			narrowest = minf(narrowest, d.min_clear_width(r.rect))
		# WP-189: left in a hurry: askew and kerb-mounted cars, broken glass, all outside the corridor (above).
		var askew := d.car_kinds.count(&"askew")
		var kerb := d.car_kinds.count(&"kerb")
		check(d.car_kinds.size() == d.car_transforms.size() and askew + kerb >= maxi(1, d.car_transforms.size() / 8) and (d.glass_transforms.size() > 0 or d.car_transforms.size() < 8),
			"%s: cars left in a hurry: %d askew, %d up on the kerb of %d, %d pieces of glass" % [name_s, askew, kerb, d.car_transforms.size(), d.glass_transforms.size()])
		check(narrowest >= d.clear_width - 0.01, "%s: a corridor at least %.1f m wide stays clear down every road (narrowest %.1f m)" % [name_s, d.clear_width, narrowest])
		# Exclusions.
		var on_excl := 0
		for t in d.car_transforms + d.scooter_transforms:
			for e in d.exclusions:
				if e.has_point(Vector2(t.origin.x, t.origin.z)):
					on_excl += 1
		check(on_excl == 0, "%s: nothing on an arrival, exit, pump, truck, market or junction (%d)" % [name_s, on_excl])
		# No car or scooter in front of a door, an exit or a container (within 4 m of it).
		var blocking := []
		for n in get_tree().current_scene.find_children("*", "Node3D", true, false):
			if !(n is SurvivalDoor or n is TravelExit or n is LootContainer):
				continue
			var np := (n as Node3D).global_position
			for t in d.car_transforms + d.scooter_transforms:
				if Vector2(t.origin.x - np.x, t.origin.z - np.z).length() < 4.0:
					blocking.append("%s at %s" % [n.name, np.snapped(Vector3.ONE)])
					break
		check(blocking.is_empty(), "%s: no car or scooter in front of a door, exit or container: %s" % [name_s, blocking])
		# Nothing overlaps what the region built (the dressing's own boxes left out of the query).
		var overlaps := 0
		for t in d.car_transforms:
			if d.blocked(t, Vector3(RouteDressing.CAR_W - 0.5, 1.5, RouteDressing.CAR_L - 0.5)):
				overlaps += 1
		check(overlaps == 0, "%s: no car overlaps the region's buildings or props (%d)" % [name_s, overlaps])
		if taipei:
			# Beyond the tower's dressing, never inside it; and both ends of each road piece reach the city's edge.
			var inside := 0
			for t in d.car_transforms + d.scooter_transforms:
				if Vector2(t.origin.x, t.origin.z).length() < (scene.dressing as TaipeiOutbreakDressing).radius:
					inside += 1
			check(inside == 0 and d.roads.size() >= 7 and d.car_transforms.size() > 20,
				"Taipei: %d road pieces beyond the tower's 450 m, nothing inside it (%d)" % [d.roads.size(), inside])
			continue
		# The navmesh runs end to end along every road (cars are carved, the corridor is not).
		var map : RID = (scene as Node3D).get_world_3d().navigation_map
		var nav : Node = scene.get("navigation")
		await wait_until(func(): return nav == null or nav.is_baked, 60.0)
		await seconds(1.0)
		var bad := []
		for r in d.roads:
			var res := _road_path_ok(map, r)
			if !res[0]:
				bad.append("%s %.0f/%.0f m" % [r.rect, res[1], res[2]])
		check(bad.is_empty(), "%s: a path runs the length of every dressed road (%s)" % [name_s, bad])
		# Deterministic.
		var again := RouteDressing.new()
		again.roads = d.roads
		again.exclusions = d.exclusions.duplicate()
		again.seed_value = d.seed_value
		scene.add_child(again)
		check(again.car_transforms.size() == d.car_transforms.size() and again.scooter_transforms.size() == d.scooter_transforms.size()
			and (again.car_transforms.is_empty() or again.car_transforms[0].origin.is_equal_approx(d.car_transforms[0].origin)),
			"%s: the same seed builds the same dressing" % name_s)
		again.queue_free()
		await frames(2)
	print("ROUTE DRESSING ", totals)
