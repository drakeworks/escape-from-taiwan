extends "res://tools/qa/test_case.gd"
## WP-080 stage 3: Keelung's hillside town (KeelungRegion; D-140). WP-191: its hills painted (HillsideMaterial).
## - Built: the market's stalls and their numbered lanterns, the open shops, the terrace houses, the flights of
##   stairs, the town's containers and infected zones, the market's arch sign (every character in the font).
## - Open: Rensan Road from the harbour road into the market (stage 1's barricade gone), the lane west, the alley,
##   the steps' lane, the temple's doorway, an open house's doorway.
## - Solid underfoot: the market, an arcade, an open shop, the temple's hall (its ceiling over it), the steps,
##   the three terraces (y 4, 8, 12).
## - Closed: the hill at the terraces' west and east ends and behind T3; the railings on T1 (behind the temple),
##   T2 and T3; the town's south edge west of the alley.
## - The navigation mesh reaches the market's far end, the temple's hall, the lane, the alley, each terrace, both
##   open houses and the lookout from the harbour road.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(SCENE)
	var root := await wait_for_scene("KeelungRegion", 90.0)
	check(root != null, "Keelung loads")
	if root == null:
		return
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var p := StoryKit.player(get_tree())
	var missing := []
	var arch := false
	for l in k.labels:
		arch = k.street.used.has("keelung:kl_miaokou")
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(k.stalls == 32 and k.lanterns == 32 and k.open_shops == 5 and k.houses >= 36 and k.steps == KeelungRegion.STAIRS.size()
			and k.containers.size() == 26 and k.zones.size() == 20 and arch and missing.is_empty(),
		"built: %d stalls, %d lanterns, %d open shops, %d terrace houses, %d flights of stairs, %d containers, %d infected zones, the arch's sign %s (missing in the font: %s)"
			% [k.stalls, k.lanterns, k.open_shops, k.houses, k.steps, k.containers.size(), k.zones.size(), arch, missing])

	var space := p.get_world_3d().direct_space_state
	var ray := func(a: Vector3, b: Vector3) -> Dictionary:
		var q := PhysicsRayQueryParameters3D.create(a, b)
		q.exclude = [p.get_rid(), k.car.get_rid()]
		return space.intersect_ray(q)
	var shut := []
	for o in [["Rensan Road (the market's west walkway)", Vector3(59.0, 1.0, 6.0), Vector3(59.0, 1.0, 78.0)],
			["the market's east walkway", Vector3(71.0, 1.0, 6.0), Vector3(71.0, 1.0, 78.0)],
			["the lane west", Vector3(54.0, 1.0, 42.0), Vector3(-18.0, 1.0, 42.0)], ["the alley", Vector3(-22.0, 1.0, 20.0), Vector3(-22.0, 1.0, 120.0)],
			["the steps' lane", Vector3(36.0, 1.0, 88.0), Vector3(36.0, 1.0, 121.5)], ["the temple's doorway", Vector3(65.0, 1.0, 100.0), Vector3(65.0, 1.0, 112.0)],
			["the house on the steps", Vector3(88.0, 5.0, 134.0), Vector3(88.0, 5.0, 140.0)]]:
		var h := ray.call(o[1], o[2]) as Dictionary
		if !h.is_empty():
			shut.append("%s at %s" % [o[0], h.position])
	check(shut.is_empty(), "open: Rensan Road into the market, its walkways, the lane, the alley, the steps' lane, the temple's doorway, an open house %s" % [shut])

	var bad := []
	for pr in [["the market", 59.0, 50.0, 5.0, 0.0], ["an arcade", 54.5, 30.0, 3.0, 0.0], ["an open shop", 49.0, 31.0, 3.0, 0.0],
			["the temple's hall", 65.0, 112.0, 6.0, 0.0], ["the steps", 36.0, 125.15, 6.0, 2.2], ["T1", 90.0, 132.0, 9.0, 4.0],
			["T2", 90.0, 148.0, 12.0, 8.0], ["T3 at the lookout", 82.0, 164.0, 14.5, 12.0]]:
		var h := ray.call(Vector3(pr[1], pr[3], pr[2]), Vector3(pr[1], -6.0, pr[2])) as Dictionary
		if h.is_empty() or absf((h.position as Vector3).y - float(pr[4])) > 0.15:
			bad.append("%s %s" % [pr[0], (h.position as Vector3).y if !h.is_empty() else "none"])
	var ceiling := ray.call(Vector3(65.0, 1.0, 112.0), Vector3(65.0, 20.0, 112.0)) as Dictionary
	check(bad.is_empty() and !ceiling.is_empty() and absf((ceiling.position as Vector3).y - KeelungRegion.TEMPLE_H) < 0.1,
		"solid underfoot: the market, an arcade, an open shop, the temple's hall (its ceiling at %.1f m), the steps, T1, T2, T3 %s"
			% [(ceiling.position as Vector3).y if !ceiling.is_empty() else -1.0, bad])

	var open := []
	for e in [["the hill west of the terraces", Vector3(25.0, 5.0, 135.0), Vector3(10.0, 5.0, 135.0)], ["the hill east of them", Vector3(145.0, 5.0, 135.0), Vector3(160.0, 5.0, 135.0)],
			["the hill behind T3", Vector3(66.0, 13.0, 172.0), Vector3(66.0, 13.0, 200.0)],
			["T1's railing behind the temple", Vector3(65.0, 4.5, 130.0), Vector3(65.0, 4.5, 126.0)], ["T2's railing", Vector3(90.0, 8.5, 146.0), Vector3(90.0, 8.5, 140.0)],
			["T3's railing", Vector3(70.0, 12.5, 162.0), Vector3(70.0, 12.5, 156.0)], ["the south edge west of the alley", Vector3(-60.0, 1.0, 127.0), Vector3(-60.0, 1.0, 140.0)]]:
		if (ray.call(e[1], e[2]) as Dictionary).is_empty():
			open.append(e[0])
	check(open.is_empty(), "closed: the hill round the terraces, the railings on T1, T2 and T3, the south edge %s" % [open])

	if !k.navigation.is_baked:
		await k.navigation.navigation_ready
	var map := p.get_world_3d().navigation_map
	var from := Vector3(65.0, 0.0, 0.0)
	await wait_until(func(): return NavigationServer3D.map_get_path(map, from, Vector3(30.0, 0.0, 0.0), true).size() > 0, 20.0)
	var reach := []
	for goal in [["the market's far end", Vector3(59.0, 0.0, 76.0)], ["the temple's hall", Vector3(65.0, 0.0, 113.0)], ["the lane", Vector3(0.0, 0.0, 42.0)],
			["the alley", Vector3(-22.0, 0.0, 100.0)], ["T1", Vector3(90.0, 4.0, 132.0)], ["T2", Vector3(90.0, 8.0, 148.0)],
			["the house on the steps", Vector3(88.0, 4.0, 140.0)], ["the hillside kitchen (T2)", Vector3(120.0, 8.0, 156.0)], ["the lookout", Vector3(82.0, 12.0, 164.0)]]:
		var path := NavigationServer3D.map_get_path(map, from, goal[1], true)
		var off : float = path[path.size() - 1].distance_to(goal[1]) if path.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s %.1f m off" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh reaches the market, the temple, the lane, the alley, T1, T2, both open houses, the lookout %s" % [reach])
	# WP-191 (D-259), WP-221: the hills wear the woods with their relief, not a flat colour; the houses on them are built, and stand on the slope.
	var hills := 0
	for mi in k.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for si in (m.mesh.get_surface_count() if m.mesh else 0):
			if m.mesh.surface_get_material(si) == HillsideMaterial.make():
				hills += 1
	var woods := 0                       # WP-225: and crowns stand on the slopes
	for w in k.find_children("Woods_*", "MultiMeshInstance3D", true, false):
		woods += (w as MultiMeshInstance3D).multimesh.instance_count
	check(woods >= 1500, "trees stand on Keelung's hills (%d crowns)" % woods)
	var homes := 0
	for h in k.get_children():
		if h.has_meta(&"houses"):
			homes += int(h.get_meta(&"houses"))
	check(hills > 0 and homes >= 60, "Keelung's hills wear the woods (%d surfaces) and %d houses stand on them" % [hills, homes])
	Damageable.god_mode = false
	GameMode.set_mode(GameMode.Mode.STORY)
