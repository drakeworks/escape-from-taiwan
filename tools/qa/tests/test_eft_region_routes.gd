extends "res://tools/qa/test_case.gd"
## WP-097 stage 2: route tests per region (D-171). Each of the five regions is loaded in story mode (a new game started
## there), its navigation meshes baked (NavigationAutoBaker, at runtime) and every door opened and unlocked (the
## player can open them; door links follow), then:
## - The targets: the arrivals (the region's connectors), road exits (TravelExit), departure posts (RouteDeparture),
##   stores (StoreInstance), outpost logbooks (StoreOutpost) and the objective markers the region builds as it loads
##   (ObjectiveArea / ObjectiveTarget: the sites' own markers, the first mission's areas, the route posts'). Markers
##   the story directors place as a stage begins are covered by the act tests that play those stages.
## - Each target inside a navigation mesh's bounds is walked to on that mesh from the site's start: an arrival inside
##   the same bounds (the regions outside Taipei), or for Taipei's sites their start on the street, taken from the
##   sites' own constants (a spawn zone or the entrance). A target counts as reached when it lies near the mesh (2.5 m across, 2.5 m up or down) and the
##   path ends at its nearest mesh point (within 1 m), or, for a thing on furniture, when the path reaches a spot
##   beside it (within 1.8 m across, level or up to 2 m below: the player's reach).
## - A target outside every mesh (Taipei's streets between its sites carry no navigation mesh: a player-size bake of
##   the whole city takes minutes) must stand on solid ground: a ray finds ground within 3 m below it.
## - The few targets that fail for a known reason are listed in UNWALKED with the reason; an entry no longer needed
##   fails, so the list cannot go stale.
## The meshes are the infected's (cell 0.25 m): a path on one is a walkable route, not proof the player's capsule fits
## (DEVELOPMENT_RULES' opening sizes keep the two close; test_eft_district_encounters bakes a player-size mesh for
## Xinyi South).

const REGIONS := [&"taipei", &"new_taipei", &"tamsui", &"keelung", &"songshan"]
const NEAR_XZ := 2.5
const NEAR_Y := 2.5
const END_TOL := 1.0

## "region/kind/name" -> why it is not reached the ordinary way.
const UNWALKED := {
	"taipei/arrival/XinyiSouthSafehouse": "the safehouse flat is kept off the infected's mesh on purpose (a SafeZone behind a bolted door); the player's walk from the street to the flat is test_eft_safehouse's",
	"taipei/marker/side_cat_note": "Mrs. Chou's door, on the same stair behind the same bolted street door; the stair's landings are walked in test_eft_safehouse",
	"taipei/marker/side_cat_bowl": "in Mrs. Chou's room, behind that door (WP-215)",
	"taipei/marker/side_roach": "the kitchen of the safehouse flat, behind the same bolted street door (WP-216)",
	"new_taipei/marker/side_class_room": "Yonghe High is chained from the inside: Zhen climbs in over the bicycle shed; the way inside is walked in test_eft_side_class",
	"new_taipei/marker/side_class_rack": "the same school, upstairs (test_eft_side_class)",
	"new_taipei/marker/side_song_bao": "in Uncle Bao's tin room: its door is narrower than the street's mesh allows; the way to it, over the planks, is walked in test_eft_side_song",
	"tamsui/marker/side_agei_room": "over Mrs. Yeh's shop, behind her locked door, up a stair too steep for the street's mesh (nothing follows him there); Zhen's way up is walked in test_eft_side_agei",
}


## Each Taipei site's start on the street (its own constants): the infected mesh of a site is an island, reached from
## the city's streets, which carry no mesh.
static func site_starts() -> Dictionary:
	var c := func(r: Rect2, y: float) -> Vector3: return Vector3(r.get_center().x, y + 0.5, r.get_center().y)
	return {
		"XinyiSouth": Vector3(-40.0, XinyiSouthBuilder.GROUND + 1.0, 150.0),   # Lane A, south of the walk-ups (WP-036's start)
		"XinyiHospital": c.call(XinyiHospital.SPAWN_ZONES[0][1], XinyiHospital.G),   # the forecourt
		"NangangLab": c.call(NangangLab.SPAWN_ZONES[1][1], NangangLab.G),            # the street outside the gate
		"MrtStation": c.call(MrtStation.ENTRANCE, MrtStation.PAVE),                  # the stair's opening in the pavement
		"NightMarket": Vector3(-638.0, NightMarket.G + 0.5, -10.0),               # the street before the 7GO (WP-124: the west end's centre is a stall's top, an island)
		"AnheLanes": c.call(AnheLanes.SPAWN_ZONES[0][1], AnheLanes.G),               # the lane's west end
	}

var report := {}


func _targets(root: Node) -> Array:
	var out := []
	for c in root.get("connectors"):
		out.append(["arrival", String(c.name), (c as Node3D).global_position])
	for e in get_tree().get_nodes_in_group(&"travel_exits"):
		if root.is_ancestor_of(e):
			out.append(["exit", String(e.name), (e as Node3D).global_position])
	for n in root.find_children("*", "RouteDeparture", true, false):
		out.append(["departure", String(n.name), (n as Node3D).global_position])
	for n in root.find_children("*", "StoreInstance", true, false):
		out.append(["store", String(n.name), (n as Node3D).global_position])
	for n in root.find_children("*", "StoreOutpost", true, false):
		out.append(["outpost", "%s/%s" % [n.get_parent().name, n.name], (n as Node3D).global_position])
	var seen := {}
	for n in get_tree().get_nodes_in_group(&"objective_marker"):
		if !root.is_ancestor_of(n):
			continue
		var key := String(n.marker_key())
		var name := key if !seen.has(key) else "%s#%d" % [key, seen[key]]
		seen[key] = int(seen.get(key, 1)) + 1
		var pos : Vector3 = n.marker_position() if n.has_method("marker_position") else (n as Node3D).global_position
		out.append(["marker", name, pos])
	return out


func _bounds(b: NavigationAutoBaker) -> AABB:
	return (b.global_transform * b.bake_bounds).grow(1.0)


## The site's start on [param b]'s mesh: a Taipei site's street start, else an arrival inside its bounds.
func _start(b: NavigationAutoBaker, arrivals: Array, map: RID) -> Array:
	var site := String(b.get_parent().name)
	var starts := site_starts()
	if starts.has(site):
		return ["%s's street" % site, NavigationServer3D.map_get_closest_point(map, starts[site])]
	var box := _bounds(b)
	for a in arrivals:
		if box.has_point(a[2]):
			return [a[1], NavigationServer3D.map_get_closest_point(map, a[2])]
	return []


## A thing on furniture (a log on a workbench) is reached when the player can stand beside it: a mesh point within
## REACH across and 2 m below or level, on the path from [param from].
const REACH := 1.8
func _beside(map: RID, from: Vector3, at: Vector3) -> bool:
	for r in [0.8, 1.2, 1.6]:
		for k in 8:
			var probe := at + Vector3(cos(k * PI / 4.0) * r, -0.9, sin(k * PI / 4.0) * r)
			var pt := NavigationServer3D.map_get_closest_point(map, probe)
			var d := pt - at
			if Vector2(d.x, d.z).length() > REACH or d.y > 0.3 or d.y < -2.0:
				continue
			var path := NavigationServer3D.map_get_path(map, from, pt, true)
			if path.size() > 0 and path[path.size() - 1].distance_to(pt) <= END_TOL:
				return true
	return false


func _ground(at: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.0, 0), at + Vector3(0, -3.0, 0), 1)
	return !get_tree().current_scene.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _region(id: StringName) -> Dictionary:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path, 120.0)
	await frames(30)
	var root := get_tree().current_scene
	var p := find_player()
	var map : RID = p.get_world_3d().navigation_map
	var bakers := root.find_children("*", "NavigationAutoBaker", true, false)
	await wait_until(func(): return bakers.all(func(b): return !is_instance_valid(b) or b.is_baked), 180.0)
	for d in root.find_children("*", "CogitoDoor", true, false):
		d.is_locked = false
		d.open_door(p)
	await seconds(2.5)   # the doors swing open; their navigation links follow; the map syncs
	var targets := _targets(root)
	var arrivals := targets.filter(func(t): return t[0] == "arrival")
	var problems := []   # [key, text]
	var walked := 0
	var grounded := 0
	var per_site := {}
	var beside := []
	for t in targets:
		var key := "%s/%s/%s" % [id, t[0], t[1]]
		var site : NavigationAutoBaker = null
		for b in bakers:
			if _bounds(b).has_point(t[2]):
				site = b
				break
		if site == null:
			if _ground(t[2]):
				grounded += 1
			else:
				problems.append([key, "outside every navigation mesh and no ground within 3 m below"])
			continue
		var start := _start(site, arrivals, map)
		var sname : String = site.get_parent().name
		per_site[sname] = int(per_site.get(sname, 0)) + 1
		if start.is_empty():
			problems.append([key, "the site %s has no arrival or spawn zone to start from" % sname])
			continue
		var cp := NavigationServer3D.map_get_closest_point(map, t[2])
		var d : Vector3 = cp - t[2]
		if Vector2(d.x, d.z).length() > NEAR_XZ or absf(d.y) > NEAR_Y:
			problems.append([key, "off the mesh (%.1f m across, %.1f m up/down)" % [Vector2(d.x, d.z).length(), d.y]])
			continue
		var path := NavigationServer3D.map_get_path(map, start[1], cp, true)
		if path.size() > 0 and path[path.size() - 1].distance_to(cp) <= END_TOL:
			walked += 1
		elif _beside(map, start[1], t[2]):
			walked += 1
			beside.append(key)
		else:
			problems.append([key, "not reached from %s (the path ends %.1f m short)" % [start[0], path[path.size() - 1].distance_to(cp) if path.size() > 0 else -1.0]])
	var kinds := {}
	for t in targets:
		kinds[t[0]] = int(kinds.get(t[0], 0)) + 1
	return {"bakers": bakers.size(), "targets": targets.size(), "kinds": kinds, "walked": walked, "grounded": grounded, "sites": per_site, "problems": problems, "beside": beside}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	var all_problems := []
	for id in REGIONS:
		var r : Dictionary = await _region(id)
		report[id] = r
		print("  info %s: %d meshes; %d targets %s; %d walked to %s (beside: %s); %d on the streets (ground checked)" % [id, r.bakers, r.targets, r.kinds, r.walked, r.sites, r.beside, r.grounded])
		for pr in r.problems:
			print("  info   %s: %s%s" % [pr[0], pr[1], "  [listed: %s]" % UNWALKED[pr[0]] if UNWALKED.has(pr[0]) else ""])
		all_problems.append_array(r.problems)
		var bad : Array = r.problems.filter(func(pr): return !UNWALKED.has(pr[0]))
		check(r.targets > 1 and r.walked >= 1 and bad.is_empty(),
			"%s: every arrival, exit, post, store, outpost and loaded marker walked to on its site's mesh (%d) or on solid ground (%d); problems %s"
				% [id, r.walked, r.grounded, bad.map(func(pr): return "%s: %s" % pr).slice(0, 5)])
	var stale := UNWALKED.keys().filter(func(k): return !all_problems.any(func(pr): return pr[0] == k))
	check(stale.is_empty(), "every listed exception is still needed (%d listed; stale %s)" % [UNWALKED.size(), stale])
	var kinds_all := {}
	var sites_all := 0
	for id in report:
		sites_all += report[id].sites.size()
		for k in report[id].kinds:
			kinds_all[k] = int(kinds_all.get(k, 0)) + int(report[id].kinds[k])
	check(report.size() == REGIONS.size() and kinds_all.get("exit", 0) >= 8 and kinds_all.get("departure", 0) == 5 and kinds_all.get("store", 0) >= 2
			and kinds_all.get("outpost", 0) >= 2 and kinds_all.get("arrival", 0) >= 10 and sites_all >= 8,
		"all five regions: %s over %d site meshes with targets (8 road exits, 5 departure posts, 10 arrivals; the night market's and Anhe's markers come with their story stages)" % [kinds_all, sites_all])
