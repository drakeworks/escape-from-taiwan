extends "res://tools/qa/test_case.gd"
## WP-077 stage 1: Yonghe town, west of the New Taipei landing (YongheTown, D-129).
## - Built with the landing, its collision under the landing's navigation region; the arrival connector
##   FuheBridgeEnd and the landing's exit are unchanged.
## - Solid underfoot on the roads, in every open shop, the plaza, the lanes, the hall (on its platform), on the
##   stage, in the lot; built where every walk-up stands.
## - The dressing: window cages, a water tank on every roof, scooters, lanterns.
## - One navigation mesh from the foot of the bridge to the crossroads, every shop, the lot, the Watch's gate,
##   and through the gate to the plaza, the hall, the stage and the market lane. The market lane's barricade
##   is closed (the way in from Yonghe Road goes round by the gate); the gate is the only gap in the Watch's
##   barricade.
## - No infected zone inside the Watch's walls; the town's zones in the landing's population; loot ids unique,
##   every container with a table; every sign's characters in the sign font; Zhulin Road's north end and the
##   landing's edges closed, Yonghe Road open west (stage 2) and Zhulin Road south (stage 3); every point of
##   interest on solid ground; the player stands in the plaza.
## - Free roam: the town's zones spawn nothing.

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
	var t := landing.town if landing else null
	check(t != null and t.is_inside_tree() and landing.navigation.is_ancestor_of(t.geo) and t.plots.size() == 32,
		"Yonghe town is built with the landing, its collision under the landing's navigation (%d plots)" % [t.plots.size() if t else 0])
	if t == null:
		return
	var conn := root.get_node_or_null(^"Connectors/FuheBridgeEnd") as Node3D
	check(conn and conn.global_position.distance_to(NewTaipeiLanding.ARRIVAL) < 0.01 and landing.exit.destination == &"taipei",
		"the arrival connector FuheBridgeEnd and the exit back to Taipei are where they were")
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)

	# Solid underfoot.
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var probes := [["Yonghe Road west", Vector3(-230.0, 0, 0.0), 0.0], ["the crossroads", Vector3(-152.0, 0, 0.0), 0.0],
		["Zhulin Road north", Vector3(-152.0, 0, 50.0), 0.0], ["Zhulin Road south", Vector3(-152.0, 0, -50.0), 0.0],
		["the temple lane", Vector3(-175.0, 0, 48.0), 0.0], ["the plaza", Vector3(-225.0, 0, 45.0), 0.0],
		["the market lane", Vector3(-259.5, 0, 22.0), 0.0], ["the hall", Vector3(-230.0, 0, 75.0), YongheTown.PH],
		["the porch", Vector3(-230.0, 0, 67.5), YongheTown.PH], ["the stage", Vector3(-226.0, 0, 34.0), YongheTown.STAGE_H],
		["the parking lot", Vector3(-240.0, 0, -52.0), 0.0], ["the driveway", Vector3(-178.0, 0, -54.0), 0.0],
		["the landing's road", Vector3(-100.0, 0, 0.0), 0.0]]
	for kind in t.rooms:
		var r : Array = t.rooms[kind]
		probes.append(["the %s" % kind, YongheTown._w(r[0], (r[1] + r[2]) * 0.5, r[3] - r[4] * 0.6, 0.0), 0.0])   # just inside the shutter
	var bad : Array[String] = []
	for f in probes:
		var at : Vector3 = f[1]
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 3.0, 0), at - Vector3(0, 2.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - f[2]) > 0.1:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	for pl in t.plots:
		var c := YongheTown._w(pl[0], (pl[1] + pl[2]) * 0.5, (pl[3] + pl[4]) * 0.5, 40.0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(c, c - Vector3(0, 40.0, 0)))
		if hit.is_empty() or hit.position.y < YongheTown.GF + YongheTown.ST * (pl[6] - 1) - 0.5:
			bad.append("plot at %s (%s)" % [c, "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty() and t.rooms.size() == 7, "solid underfoot on the roads, in the 7 shops, the lanes, the plaza, the hall, the stage and the lot; built where the walk-ups stand: %s" % [bad])
	check(t.cages > 60 and t.tanks == t.plots.size() and t.scooters > 40 and t.lanterns >= 30,
		"the dressing: %d window cages, %d water tanks (one a roof), %d scooters, %d lanterns" % [t.cages, t.tanks, t.scooters, t.lanterns])

	# The roads' ends and the landing's edges are closed.
	var open : Array[String] = []
	for e in [["Zhulin Road's north end", Vector3(-145.0, 1.2, 66.0), Vector3(-145.0, 1.2, 76.0)],
			["the landing's south edge", Vector3(0.0, 1.2, -66.0), Vector3(0.0, 1.2, -76.0)],
			["the landing's north edge", Vector3(40.0, 1.2, 66.0), Vector3(40.0, 1.2, 76.0)],
			["the lot's south wall", Vector3(-250.0, 1.2, -62.0), Vector3(-250.0, 1.2, -76.0)],
			["the lot's west wall", Vector3(-286.0, 1.2, -50.0), Vector3(-300.0, 1.2, -50.0)],
			["the market lane's barricade", Vector3(-258.0, 1.2, 9.0), Vector3(-258.0, 1.2, 16.0)]]:
		var q := PhysicsRayQueryParameters3D.create(e[1], e[2])
		q.exclude = [p.get_rid()]
		if space.intersect_ray(q).is_empty():
			open.append(e[0])
	var west := PhysicsRayQueryParameters3D.create(Vector3(-280.0, 1.2, 0.0), Vector3(-310.0, 1.2, 0.0))
	west.exclude = [p.get_rid()]
	var south := PhysicsRayQueryParameters3D.create(Vector3(-157.0, 1.2, -60.0), Vector3(-157.0, 1.2, -80.0))
	south.exclude = [p.get_rid()]
	check(open.is_empty() and space.intersect_ray(west).is_empty() and space.intersect_ray(south).is_empty(),
		"closed: Zhulin Road's north end, the landing's edges, the lot's walls, the market lane's barricade (open: %s); Yonghe Road runs on west (stage 2), Zhulin Road on south (stage 3)" % [open])

	# Navigation.
	if !landing.navigation.is_baked:
		await landing.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(30.0, 0.0, 0.0)
	var goals := [["the crossroads", Vector3(-152.0, 0.0, 0.0)], ["the Watch's gate (outside)", Vector3(-176.0, 0.0, 48.0)],
		["the plaza", Vector3(-225.0, 0.0, 45.0)], ["the hall", Vector3(-230.0, YongheTown.PH, 76.0)],
		["the stage", Vector3(-226.0, YongheTown.STAGE_H, 34.0)], ["the market lane", Vector3(-259.5, 0.0, 22.0)],
		["the parking lot", Vector3(-240.0, 0.0, -52.0)], ["Yonghe Road's west end", Vector3(-282.0, 0.0, 6.0)],
		["Zhulin Road north", Vector3(-152.0, 0.0, 62.0)], ["Zhulin Road south", Vector3(-152.0, 0.0, -62.0)]]
	for kind in t.rooms:
		var r : Array = t.rooms[kind]
		goals.append(["the %s" % kind, YongheTown._w(r[0], (r[1] + r[2]) * 0.5, r[3] - r[4] * 0.6, 0.0)])
	var reach := []
	for g in goals:
		var pth := NavigationServer3D.map_get_path(map, start, g[1], true)
		var off := pth[pth.size() - 1].distance_to(g[1]) if pth.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s (%.1f m off)" % [g[0], off])
	var no_way := []
	for c in t.containers:
		var at : Vector3 = c.global_position
		var pth := NavigationServer3D.map_get_path(map, start, at, true)
		if pth.size() == 0 or Vector2(pth[pth.size() - 1].x, pth[pth.size() - 1].z).distance_to(Vector2(at.x, at.z)) > 1.6:
			no_way.append(c.container_id)
	check(no_way.is_empty(), "a way to within reach of each of the %d loot containers (not: %s)" % [t.containers.size(), no_way])
	check(reach.is_empty(), "the navigation mesh runs from the foot of the bridge to the crossroads, the shops, the lot, the gate, and inside to the plaza, the hall, the stage and the market lane: %s" % [reach])
	var into := NavigationServer3D.map_get_path(map, Vector3(-176.0, 0.0, 48.0), Vector3(-225.0, 0.0, 45.0), true)
	var through_gate := false
	for k in range(1, into.size()):
		var a := into[k - 1]
		var b := into[k]
		if (a.x - YongheTown.BARRICADE_X) * (b.x - YongheTown.BARRICADE_X) <= 0.0:
			var z := lerpf(a.z, b.z, (YongheTown.BARRICADE_X - a.x) / (b.x - a.x) if b.x != a.x else 0.0)
			through_gate = z > YongheTown.GATE.x and z < YongheTown.GATE.y
	var round_trip := NavigationServer3D.map_get_path(map, Vector3(-259.0, 0.0, 9.0), Vector3(-259.0, 0.0, 20.0), true)
	var length := 0.0
	for k in range(1, round_trip.size()):
		length += round_trip[k - 1].distance_to(round_trip[k])
	check(through_gate and length > 150.0,
		"into the plaza through the gate in the Watch's barricade; from Yonghe Road into the market lane the way goes round by the gate (%.0f m), not through its barricade" % length)

	# The Watch's walls: no infected inside; the town's zones join the landing's population.
	var inside := []
	for z in t.zones:
		if YongheTown.inside_walls(z.global_position):
			inside.append(z.zone_id)
	check(YongheTown.inside_walls(Vector3(-225.0, 0, 45.0)) and YongheTown.inside_walls(Vector3(-230.0, 0, 76.0))
			and YongheTown.inside_walls(Vector3(-259.0, 0, 22.0)) and !YongheTown.inside_walls(Vector3(-176.0, 0, 48.0))
			and !YongheTown.inside_walls(Vector3(-152.0, 0, 0.0)) and inside.is_empty(),
		"the Watch's walls: the plaza, the hall, the market lane and the lane inside the gate; no infected zone inside (%s)" % [inside])
	check(t.zones.size() == 6 and t.zones.all(func(z): return z.get_parent() == pop) and landing.zones.size() == 2
			and t.zones.any(func(z): return z.zone_id == &"yh_pharmacy" and absf(z.global_position.x - (-220.0)) < 1.0),
		"6 infected zones in the landing's population (one in the pharmacy), as well as the landing's 2")
	var ids := {}
	var no_table := 0
	for c in t.containers:
		ids[c.container_id] = true
		if c.loot_table == null:
			no_table += 1
	check(t.containers.size() >= 20 and ids.size() == t.containers.size() and no_table == 0,
		"%d loot containers, ids unique, every one with a loot table" % t.containers.size())
	var missing := []
	for l in t.labels:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	var boards := t.street.used.keys().filter(func(id: String) -> bool: return id.begins_with("yonghe:")).size()
	check(t.labels.size() == 10 and boards == 12 and missing.is_empty(), "17 signs: %d painted boards on the fronts and gates, %d labels on plates, every character in the sign font (missing %s)" % [boards, t.labels.size(), missing])
	var off_ground := []
	for poi in YongheTown.pois():
		var at : Vector3 = poi.pos
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.0, 0), at - Vector3(0, 3.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or at.y - hit.position.y > 1.2 or at.y - hit.position.y < 0.5:
			off_ground.append(poi.id)
	check(YongheTown.pois().size() == 9 and off_ground.is_empty(), "9 points of interest, each over solid ground (%s)" % [off_ground])

	# The player stands in the plaza.
	p.global_position = Vector3(-222.0, 1.5, 44.0)
	await seconds(1.5)
	check(absf(p.global_position.y - 0.0) < 1.2 and p.global_position.y > -0.2 and Vector2(p.global_position.x, p.global_position.z).distance_to(Vector2(-222.0, 44.0)) < 0.5,
		"the player stands in the plaza (%s)" % [p.global_position])

	# Free roam: nothing spawns.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(SCENE)
	var root_id := root.get_instance_id()
	await wait_until(func(): return _scene_id() != root_id, 90.0)   # the same scene's name: wait for the new one
	var root2 := await wait_for_scene("NewTaipeiLanding", 90.0)
	await seconds(6.0)
	var pop2 := PopulationManager.find(get_tree())
	var t2 := get_tree().get_first_node_in_group(&"yonghe_town") as YongheTown
	check(root2 != null and t2 != null and t2.zones.size() == 6 and pop2 != null and pop2.alive_total == 0,
		"free roam: the town is built, its zones spawn nothing (%d alive)" % [pop2.alive_total if pop2 else -1])
	GameMode.set_mode(GameMode.Mode.STORY)
