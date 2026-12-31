extends "res://tools/qa/test_case.gd"
## WP-075 stage 1: the Anhe lanes in Daan, west of Keelung Road, south of Xinyi Road.
## - Built in Taipei on its own ground: the site leaves its surface out, no generic buildings, no street
##   trees or lamps at the lane's mouth, the alleys' mouths or the station plaza.
## - Solid underfoot in the lane, the alleys, the shops, the park and the plaza; built where the walk-ups
##   stand.
## - The street dressing: window cages, a water tank on every roof, scooters along the fronts.
## - The navigation mesh goes from Keelung Road through the lane and the alleys to the four shops, the park,
##   the Xinyi Road fronts and the station plaza (the garage and the walk-up: test_eft_anhe_garage).
## - Loot and infected zones on Xinyi South's budget; every sign's characters are in the sign font.
## - The player can stand in the park.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := AnheLanes.G


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var a := region.anhe
	check(a != null and a.is_inside_tree(), "the Anhe lanes are built")
	if a == null:
		return
	var neighbours := region.find_child("Neighbours", true, false)
	var in_area := 0
	for sv in neighbours.get("generic_solids"):
		var c : Vector3 = sv[0]
		var hs : Vector3 = sv[1] * 0.5
		if Rect2(c.x - hs.x, c.z - hs.z, hs.x * 2.0, hs.z * 2.0).intersects(AnheLanes.AREA):
			in_area += 1
	var site := region.find_child("Site", true, false)
	var trees_in := 0
	for tr in site.get("_trees") + site.get("_lamps"):
		for r in AnheLanes.CLEAR:
			if (r as Rect2).has_point(Vector2(tr.origin.x, tr.origin.z)):
				trees_in += 1
	check(T101SiteBuilder.cap_holes.has(AnheLanes.AREA) and in_area == 0 and trees_in == 0,
		"on its own ground (%d generic buildings; %d trees or lamps in the clear spots)" % [in_area, trees_in])

	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var bad : Array[String] = []
	for f in [["the lane", Vector3(-610.0, 0, 153.0)], ["the west alley", Vector3(-648.0, 0, 130.0)], ["the east alley", Vector3(-598.0, 0, 190.0)],
			["the Xinyi Road front", Vector3(-640.5, 0, 103.8)], ["the breakfast shop", Vector3(-666.5, 0, 111.5)], ["the grocery", Vector3(-614.0, 0, 111.5)],
			["the laundromat", Vector3(-655.0, 0, 146.5)], ["the hardware store", Vector3(-579.5, 0, 143.0)], ["the park", Vector3(-640.0, 0, 175.0)],
			["the station plaza", Vector3(-550.0, 0, 120.0)]]:
		var q := PhysicsRayQueryParameters3D.create(f[1] + Vector3(0, 3.0, 0), f[1] - Vector3(0, 2.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - G) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	for pl in a.plots:
		var c := Vector3((pl[0] + pl[1]) * 0.5, 40.0, (pl[2] + pl[3]) * 0.5)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(c, c - Vector3(0, 40.0, 0)))
		if hit.is_empty() or hit.position.y < AnheLanes.GF + AnheLanes.ST * (pl[5] - 1) - 0.5:
			bad.append("plot at x %.0f (%s)" % [c.x, "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "solid underfoot in the lane, alleys, shops, park and plaza; built where the %d walk-ups stand: %s" % [a.plots.size(), bad])
	check(a.cages > 100 and a.tanks >= a.plots.size() and a.scooters > 80,
		"the lanes' things: %d window cages, %d water tanks (one a roof), %d scooters" % [a.cages, a.tanks, a.scooters])

	if !a.navigation.is_baked:
		await a.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(-549.0, G, 153.0)
	var reach := []
	for goal in [["the breakfast shop", Vector3(-666.5, G, 110.5)], ["the grocery", Vector3(-614.0, G, 111.0)],
			["the laundromat", Vector3(-655.0, G, 146.0)], ["the hardware store", Vector3(-579.5, G, 143.5)],
			["the park", Vector3(-636.0, G, 176.0)], ["the Xinyi Road front", Vector3(-640.5, G, 103.8)],
			["the west alley", Vector3(-648.0, G, 125.0)], ["the east alley's south end", Vector3(-598.0, G, 205.0)],
			["the station plaza", Vector3(-552.0, G, 120.0)]]:
		var pth := NavigationServer3D.map_get_path(map, start, goal[1], true)
		var off := pth[pth.size() - 1].distance_to(goal[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh reaches the shops, the park, the fronts, the alleys and the plaza: %s" % [reach])   # the garage and the walk-up: test_eft_anhe_garage

	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var ids := []
	for z in a.zones:
		if xs and z.get_parent() == xs.population:
			ids.append(z.zone_id)
	check(a.containers.size() == AnheLanes.CONTAINERS.size() and ids.size() == AnheLanes.SPAWN_ZONES.size(),
		"loot (%d containers) and infected zones on Xinyi South's budget: %s" % [a.containers.size(), ids])

	var missing := []
	var data = JSON.parse_string(FileAccess.get_file_as_string(AnheLanes.SIGNAGE))
	for s in data["signs"]:
		for ch in String(s.zh) + String(s.en):
			if ch != " " and ch != "\n" and !AnheLanes.FONT.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(missing.is_empty() and a.labels.size() + a.boards >= data["signs"].size(), "%d labels, every character in the sign font: missing %s" % [a.labels.size(), missing])

	p.global_position = Vector3(-638.0, G + 1.3, 174.0)
	await frames(40)
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - G) < 0.4, "the player stands in the park (y %.2f)" % p.global_position.y)
