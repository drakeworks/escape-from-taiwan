extends "res://tools/qa/test_case.gd"
## WP-073 stage 1: Linjiang night market, west of Keelung Road. Built in Taipei on its own ground (the site
## leaves its surface out, the generic city builds nothing there, no street trees in the gate or the lane's
## mouth); solid where it is walked on and built where the shophouses stand; the navigation mesh links the
## gate to the camp (through the barricade's gap), the open shops, the temple, the clinic and the car park
## (by the lane); loot and infected zones (on Xinyi South's budget); the camp is a safe zone; its lights come
## on at night and go off by day; every sign's characters are in the sign font; the player can stand in
## the camp.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const G := NightMarket.G


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var nm := region.night_market
	check(nm != null and nm.is_inside_tree(), "the night market is built")
	if nm == null:
		return
	var neighbours := region.find_child("Neighbours", true, false)
	var in_area := 0
	for sv in neighbours.get("generic_solids"):
		var c : Vector3 = sv[0]
		var hs : Vector3 = sv[1] * 0.5
		if Rect2(c.x - hs.x, c.z - hs.z, hs.x * 2.0, hs.z * 2.0).intersects(NightMarket.AREA):
			in_area += 1
	var site := region.find_child("Site", true, false)
	var trees_in := 0
	for tr in site.get("_trees") + site.get("_lamps"):
		for r in NightMarket.CLEAR:
			if (r as Rect2).has_point(Vector2(tr.origin.x, tr.origin.z)):
				trees_in += 1
	check(T101SiteBuilder.cap_holes.has(NightMarket.AREA) and in_area == 0 and trees_in == 0,
		"on its own ground: the site's surface left out, no generic buildings (%d) and no trees or lamps at the gate or the lane (%d)" % [in_area, trees_in])

	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var floors := [
		["the street at the gate", Vector3(-550.0, 3.0, -10.0)],
		["the street between the stalls", Vector3(-610.0, 3.0, -12.8)],
		["the north arcade", Vector3(-600.0, 3.0, -16.0)],
		["the pharmacy", Vector3(-639.0, 3.0, -22.0)],
		["the mini-mart", Vector3(-636.0, 3.0, 1.0)],
		["the camp", Vector3(-675.0, 3.0, -10.0)],
		["the temple courtyard", Vector3(-684.0, 3.0, -20.0)],
		["the temple hall", Vector3(-676.0, 3.5, -30.0)],
		["the clinic", Vector3(-687.0, 3.0, 1.0)],
		["the lane", Vector3(-613.0, 3.0, 30.0)],
		["the car park", Vector3(-650.0, 3.0, 32.0)],
	]
	var bad : Array[String] = []
	for f in floors:
		var q := PhysicsRayQueryParameters3D.create(f[1], f[1] - Vector3(0, 6.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - G) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	for b in [["a shophouse roof", Vector3(-620.0, 40.0, -30.0)], ["the apartment block", Vector3(-580.0, 40.0, 30.0)]]:
		var q := PhysicsRayQueryParameters3D.create(b[1], b[1] - Vector3(0, 40.0, 0))
		var hit := space.intersect_ray(q)
		if hit.is_empty() or hit.position.y < 8.0:
			bad.append("%s (%s)" % [b[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "solid where it is walked on, built where the houses stand: %s" % [bad])

	if !nm.navigation.is_baked:
		await nm.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var gate := Vector3(-550.0, G, -10.0)
	var reach := []
	for goal in [["the camp, through the barricade's gap", Vector3(-675.0, G, -9.0)],
			["the pharmacy", Vector3(-639.0, G, -22.0)],
			["the tea shop", Vector3(-607.0, G, -21.0)],
			["the mini-mart", Vector3(-636.0, G, 1.0)],
			["the noodle shop", Vector3(-580.0, G, 1.5)],
			["the temple hall", Vector3(-676.0, G, -30.0)],
			["the clinic", Vector3(-687.0, G, 1.5)],
			["the car park, by the lane", Vector3(-650.0, G, 32.0)],
			["the lane's mouth on Xinyi Road", Vector3(-613.0, G, 47.0)]]:
		var pth := NavigationServer3D.map_get_path(map, gate, goal[1], true)
		var off := pth[pth.size() - 1].distance_to(goal[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh goes from the gate to the camp, the shops, the temple, the clinic and the car park: %s" % [reach])

	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var ids := []
	for z in nm.zones:
		if xs and z.get_parent() == xs.population:
			ids.append(z.zone_id)
	check(nm.containers.size() == NightMarket.CONTAINERS.size() and ids.size() == NightMarket.SPAWN_ZONES.size(),
		"loot (%d containers) and infected zones on Xinyi South's budget: %s" % [nm.containers.size(), ids])
	var camp := Vector3(-675.0, G + 1.0, -9.0)
	check(nm.safe_zone.contains(camp) and !nm.safe_zone.contains(Vector3(-640.0, G + 1.0, -10.0)) and !nm.safe_zone.contains(Vector3(-650.0, G + 1.0, 30.0)),
		"the camp behind the barricade is a safe zone (the street and the car park are not)")

	# The camp's lights: on at night, off by day.
	var lighting := region.get_node_or_null(^"Lighting")
	lighting.call("set_time_of_day", 22.0)
	await frames(10)
	var night_on := nm.camp_lights[0].visible and nm.camp_lights[0].light_energy > 0.5
	lighting.call("set_time_of_day", 12.0)
	await frames(10)
	var day_off := !nm.camp_lights[0].visible
	check(night_on and day_off, "the camp's lights come on at night (%s) and go off by day (%s)" % [night_on, day_off])

	var font := NightMarket.FONT
	var missing := []
	var data = JSON.parse_string(FileAccess.get_file_as_string(NightMarket.SIGNAGE))
	for s in data["signs"]:
		for ch in String(s.zh) + String(s.en):
			if ch != " " and !font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(data["signs"].size() >= 20 and nm.labels.size() + nm.boards * 2 >= data["signs"].size() and missing.is_empty(),
		"%d signs (%d labels), every character in the sign font: missing %s" % [data["signs"].size(), nm.labels.size(), missing])

	p.global_position = camp + Vector3(0, 0.3, 0)
	await frames(40)
	check(p.is_on_floor() and absf(p.global_position.y - 1.0 - G) < 0.4, "the player stands in the camp (y %.2f)" % p.global_position.y)
