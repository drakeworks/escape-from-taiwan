extends "res://tools/qa/test_case.gd"
## WP-077 stage 3: Zhonghe's south down Zhulin Road: the school and its shelter, the hospital, Honglu
## Mountain's terraces and settlement, the summit, the tunnel (ZhongheSouth, D-131).
## - Built with the landing, under its navigation; Zhulin Road open south from Yonghe.
## - Solid underfoot at the right height: the road, the school's corridors, the classroom, the nurse's room,
##   the field, the shelter, the hospital's forecourt, its hall and pharmacy, Nanshan Road, each terrace (4, 8,
##   12 m), the open houses, the Fude Temple, the lookout, the tunnel; every stair a run of 0.2 m steps.
## - Closed: the walls round the south (west, south, east), the tunnel's end, the shelter's barricaded door,
##   the railings on the terraces' edges; open: the school gate, the doors into the classroom, the nurse's room,
##   the shelter, the hall and the pharmacy, the tunnel's portal, the gaps at the stairs' heads.
## - One navigation mesh from the foot of the bridge to all of it, the summit 12 m up by three flights of
##   stairs; every loot container in reach.
## - Loot ids unique, a table each; the zones in the landing's population, each at its level; the signs'
##   characters in the font; points of interest over solid ground; the player stands on the summit. Free
##   roam: nothing spawns.

const SCENE := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(SCENE)
	var root := await wait_for_scene("NewTaipeiLanding", 90.0)
	check(root != null, "New Taipei loads")
	if root == null:
		return
	await frames(20)
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	var s := landing.south if landing else null
	check(s != null and s.is_inside_tree() and landing.navigation.is_ancestor_of(s.geo) and s.houses >= 18 and s.cots == 12 and s.desks >= 18,
		"the south is built with the landing, under its navigation (%d houses, %d cots, %d desks)" % [s.houses if s else 0, s.cots if s else 0, s.desks if s else 0])
	if s == null:
		return
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var ray := func(a: Vector3, b: Vector3) -> Dictionary:
		var q := PhysicsRayQueryParameters3D.create(a, b)
		q.exclude = [p.get_rid()]
		return space.intersect_ray(q)

	# Solid underfoot, at each place's level.
	var probes := [["Zhulin Road", Vector3(-152.0, 0, -120.0), 0.0], ["the west corridor", Vector3(-283.0, 0, -110.0), 0.0],
		["the south corridor", Vector3(-240.0, 0, -133.0), 0.0], ["the classroom", Vector3(-267.0, 0, -135.0), 0.0],
		["the nurse's room", Vector3(-255.0, 0, -140.0), 0.0], ["the field", Vector3(-241.0, 0, -104.0), 0.0],
		["the shelter", Vector3(-188.0, 0, -126.5), 0.0], ["the forecourt", Vector3(-106.0, 0, -100.0), 0.0],
		["the emergency hall", Vector3(-106.0, 0, -124.0), 0.0], ["the pharmacy", Vector3(-93.0, 0, -127.0), 0.0],
		["Nanshan Road", Vector3(-200.0, 0, -151.0), 0.0], ["terrace 1", Vector3(-240.0, 0, -160.0), 4.0],
		["terrace 2", Vector3(-220.0, 0, -178.0), 8.0], ["the summit", Vector3(-220.0, 0, -200.0), 12.0],
		["an open house (T1)", Vector3(-275.0, 0, -170.0), 4.0], ["an open house (T2)", Vector3(-261.0, 0, -188.0), 8.0],
		["the Fude Temple", Vector3(-270.0, 0, -205.0), 12.0], ["the lookout", Vector3(-188.0, 0, -197.0), 12.0],
		["the tunnel", Vector3(-150.0, 0, -165.0), 0.0], ["the tunnel, deep", Vector3(-152.0, 0, -186.0), 0.0]]
	var bad : Array[String] = []
	for f in probes:
		var at : Vector3 = f[1]
		var hit : Dictionary = ray.call(Vector3(at.x, f[2] + 2.2, at.z), Vector3(at.x, f[2] - 1.0, at.z))
		if hit.is_empty() or absf(hit.position.y - f[2]) > 0.12:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "solid underfoot at its level: the road, the school, the shelter, the hospital, Nanshan Road, the three terraces, the houses, the temple, the lookout, the tunnel: %s" % [bad])
	var steps_bad := []
	for st in ZhongheSouth.STAIRS:
		var x : float = (st[0] + st[1]) * 0.5
		var z0 : float = st[2]
		var y0 : float = st[3]
		var y1 : float = st[4]
		for k in roundi((y1 - y0) / 0.2):
			var hit : Dictionary = ray.call(Vector3(x, y1 + 2.0, z0 - k * 0.3 - 0.15), Vector3(x, y0 - 0.5, z0 - k * 0.3 - 0.15))
			if hit.is_empty() or absf(hit.position.y - (y0 + (k + 1) * 0.2)) > 0.05:
				steps_bad.append("%s step %d" % [st, k])
				break
	check(steps_bad.is_empty() and ZhongheSouth.STAIRS.size() == 5, "5 flights of stairs, every step 0.2 m up and 0.3 m deep (not: %s)" % [steps_bad])

	# Closed and open.
	var leaks := []
	var shut := []
	for e in [["the west wall", Vector3(-292.0, 13.0, -200.0), Vector3(-300.0, 13.0, -200.0)], ["the south wall", Vector3(-250.0, 13.0, -212.0), Vector3(-250.0, 13.0, -220.0)],
			["the hospital lot's east wall", Vector3(-64.0, 1.2, -100.0), Vector3(-56.0, 1.2, -100.0)], ["its east wall at the landing's hoarding", Vector3(-64.0, 1.2, -71.2), Vector3(-56.0, 1.2, -71.2)],
			["the tunnel's end", Vector3(-152.0, 1.2, -195.0), Vector3(-152.0, 1.2, -210.0)], ["the shelter's barricaded door", Vector3(-179.5, 1.2, -110.0), Vector3(-179.5, 1.2, -118.0)],
			["terrace 1's railing", Vector3(-260.0, 4.8, -158.0), Vector3(-260.0, 4.8, -154.0)], ["terrace 3's railing", Vector3(-260.0, 12.8, -194.0), Vector3(-260.0, 12.8, -190.0)],
			["the school's fence", Vector3(-160.0, 1.2, -120.0), Vector3(-168.0, 1.2, -120.0)]]:
		if (ray.call(e[1], e[2]) as Dictionary).is_empty():
			leaks.append(e[0])
	for e in [["the school gate", Vector3(-160.0, 1.2, -100.0), Vector3(-170.0, 1.2, -100.0)], ["the classroom's door", Vector3(-267.1, 1.2, -131.0), Vector3(-267.1, 1.2, -137.0)],
			["the nurse's room's door", Vector3(-255.1, 1.2, -131.0), Vector3(-255.1, 1.2, -137.0)], ["the shelter's door", Vector3(-194.5, 1.2, -110.0), Vector3(-194.5, 1.2, -118.0)],
			["the hall's emergency door", Vector3(-106.0, 1.2, -114.0), Vector3(-106.0, 1.2, -122.0)], ["its lobby door", Vector3(-122.5, 1.2, -114.0), Vector3(-122.5, 1.2, -120.5)],
			["the pharmacy's door", Vector3(-93.1, 1.2, -119.0), Vector3(-93.1, 1.2, -125.0)], ["the tunnel's portal", Vector3(-152.0, 1.2, -150.0), Vector3(-152.0, 1.2, -162.0)],
			["terrace 1's stairs head", Vector3(-230.0, 4.8, -158.0), Vector3(-230.0, 4.8, -154.0)]]:
		if !(ray.call(e[1], e[2]) as Dictionary).is_empty():
			shut.append(e[0])
	check(leaks.is_empty() and shut.is_empty(), "closed: the walls, the tunnel's end, the barricade, the railings, the fence (open: %s); open: the gate, the doors, the portal, the stairs' heads (shut: %s)" % [leaks, shut])

	# Navigation.
	if !landing.navigation.is_baked:
		await landing.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(30.0, 0.0, 0.0)
	var reach := []
	for g in [["the school gate", Vector3(-160.0, 0, -100.0)], ["the classroom", Vector3(-267.0, 0, -135.5)], ["the nurse's room", Vector3(-255.0, 0, -140.0)],
			["the shelter", Vector3(-188.0, 0, -126.5)], ["the field", Vector3(-241.0, 0, -104.0)], ["the emergency hall", Vector3(-106.0, 0, -124.0)],
			["the pharmacy", Vector3(-93.0, 0, -127.0)], ["the tunnel, deep", Vector3(-152.0, 0, -186.0)], ["terrace 1", Vector3(-240.0, 4.0, -160.0)],
			["terrace 2", Vector3(-220.0, 8.0, -178.0)], ["the summit", Vector3(-220.0, 12.0, -200.0)], ["the Fude Temple", Vector3(-270.0, 12.0, -205.0)],
			["the lookout", Vector3(-188.0, 12.0, -197.0)], ["the T2 open house", Vector3(-261.0, 8.0, -188.0)]]:
		var pth := NavigationServer3D.map_get_path(map, start, g[1], true)
		var off := pth[pth.size() - 1].distance_to(g[1]) if pth.size() > 0 else 99.0
		if off > 1.2:
			reach.append("%s (%.1f m off)" % [g[0], off])
	check(reach.is_empty(), "the navigation mesh runs from the foot of the bridge down Zhulin Road to the school, the shelter, the hospital, the tunnel, and up the stairs to the terraces and the summit: %s" % [reach])
	var no_way := []
	for c in s.containers:
		var at : Vector3 = c.global_position
		var pth := NavigationServer3D.map_get_path(map, start, at, true)
		if pth.size() == 0 or Vector2(pth[pth.size() - 1].x, pth[pth.size() - 1].z).distance_to(Vector2(at.x, at.z)) > 1.6 or absf(pth[pth.size() - 1].y - at.y) > 1.0:
			no_way.append(c.container_id)
	check(no_way.is_empty(), "a way to within reach of each of the %d loot containers, at its level (not: %s)" % [s.containers.size(), no_way])

	# Loot, zones, signs, points of interest.
	var ids := {}
	var no_table := 0
	for c in s.containers:
		ids[c.container_id] = true
		if c.loot_table == null:
			no_table += 1
	check(s.containers.size() == 20 and ids.size() == 20 and no_table == 0, "20 loot containers, ids unique, a table each (%d)" % s.containers.size())
	var wrong_level := []
	for z in s.zones:
		var lv := ZhongheSouth.level_at(z.global_position)
		if absf(z.global_position.y - (lv + 1.5)) > 0.01:
			wrong_level.append(z.zone_id)
	check(s.zones.size() == 8 and s.zones.all(func(q): return q.get_parent() == pop) and wrong_level.is_empty()
			and s.zones.any(func(q): return q.zone_id == &"zs_er" and q.settings != null and q.settings.resource_path.ends_with("patient.tres")),
		"8 infected zones in the landing's population, each at its terrace's level (not: %s); patients in the hospital" % [wrong_level])
	var missing := []
	for l in s.labels:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(s.labels.size() + s.boards * 2 == 24 and s.boards == 7 and missing.is_empty(), "12 signs: %d painted boards, %d labels on plates, every character in the sign font (missing %s)" % [s.boards, s.labels.size(), missing])
	var off_ground := []
	for poi in ZhongheSouth.pois():
		var at : Vector3 = poi.pos
		var hit : Dictionary = ray.call(at + Vector3(0, 1.0, 0), at - Vector3(0, 3.0, 0))
		if hit.is_empty() or at.y - hit.position.y > 1.2 or at.y - hit.position.y < 0.5:
			off_ground.append(poi.id)
	check(ZhongheSouth.pois().size() == 10 and off_ground.is_empty(), "10 points of interest, each over solid ground (%s)" % [off_ground])

	# The player stands on the summit.
	p.global_position = Vector3(-220.0, 13.5, -200.0)
	await seconds(1.5)
	check(p.global_position.y > 11.8 and p.global_position.y < 13.2 and Vector2(p.global_position.x, p.global_position.z).distance_to(Vector2(-220.0, -200.0)) < 0.5,
		"the player stands on the summit, 12 m up (%s)" % [p.global_position])

	# Free roam: nothing spawns.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(SCENE)
	var root_id := root.get_instance_id()
	await wait_until(func(): return _scene_id() != root_id, 90.0)
	var root2 := await wait_for_scene("NewTaipeiLanding", 90.0)
	await seconds(6.0)
	var pop2 := PopulationManager.find(get_tree())
	var s2 := get_tree().get_first_node_in_group(&"zhonghe_south") as ZhongheSouth
	check(root2 != null and s2 != null and s2.zones.size() == 8 and pop2 != null and pop2.alive_total == 0,
		"free roam: the south is built, nothing spawns (%d alive)" % [pop2.alive_total if pop2 else -1])
	GameMode.set_mode(GameMode.Mode.STORY)
