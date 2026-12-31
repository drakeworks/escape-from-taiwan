extends "res://tools/qa/test_case.gd"
## WP-080 stage 2: Keelung's port (KeelungRegion; D-139).
## - Built: the container stacks, three quay cranes, the port's containers and infected zones, the ships' names
##   (every character in the font).
## - Open: the Port Authority's gate and the gap in the Harbour Crew's fence (walk through them); the
##   terminal's doors (east and south).
## - Solid underfoot: the yard, the terminal's hall (and its ceiling over it), the berth, the ramp, the fort's
##   terrace, a container aisle, the crane lane.
## - Closed: the cliffs either side, the railings along the quays' edges and at the harbour mouth, the
##   terminal's west wall.
## - The navigation mesh reaches the terminal's hall, the fort's terrace, the container aisles and the crane
##   lane from the road.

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
	for l in k.labels:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	var names := []
	for l in k.labels:
		if l.text.contains("ORIENT STAR") or l.text.contains("COAST GUARD"):
			names.append(l.text)
	check(k.stacks == 240 and k.cranes == 3 and k.containers.size() == 26 and k.zones.size() == 20 and names.size() == 2 and missing.is_empty(),
		"built: %d container stacks, %d quay cranes, %d containers, %d infected zones, the ships' names %s (missing in the font: %s)"
			% [k.stacks, k.cranes, k.containers.size(), k.zones.size(), names, missing])

	var space := p.get_world_3d().direct_space_state
	var ray := func(a: Vector3, b: Vector3) -> Dictionary:
		var q := PhysicsRayQueryParameters3D.create(a, b)
		q.exclude = [p.get_rid(), k.car.get_rid()]
		return space.intersect_ray(q)
	var gx := (KeelungRegion.AUTHORITY_GATE.x + KeelungRegion.AUTHORITY_GATE.y) * 0.5
	var cg := (KeelungRegion.CREW_GATE.x + KeelungRegion.CREW_GATE.y) * 0.5
	var shut := []
	for o in [["the Authority's gate", Vector3(gx, 1.0, -10.0), Vector3(gx, 1.0, -20.0)], ["the Crew's gap", Vector3(cg, 1.0, -10.0), Vector3(cg, 1.0, -22.0)],
			["the terminal's east door", Vector3(-64.0, 1.0, -172.0), Vector3(-76.0, 1.0, -172.0)],
			["the terminal's south door", Vector3(-110.0, 1.0, -114.0), Vector3(-110.0, 1.0, -126.0)]]:
		if !(ray.call(o[1], o[2]) as Dictionary).is_empty():
			shut.append(o[0])
	check(shut.is_empty(), "open: the Authority's gate, the gap in the Crew's fence, the terminal's doors %s" % [shut])

	var bad := []
	for pr in [["the yard", -104.0, -60.0, 5.0, 0.0], ["the terminal's hall", -100.0, -160.0, 5.0, 0.0], ["the berth", -66.0, -300.0, 5.0, 0.0],
			["the ramp's middle", -146.0, -350.0, 12.0, KeelungRegion.FORT_H * 0.5], ["the fort's terrace", -150.0, -390.0, 14.0, KeelungRegion.FORT_H],
			["a container aisle", 104.0, -250.0, 5.0, 0.0], ["the crane lane", 70.0, -300.0, 5.0, 0.0]]:
		var h := ray.call(Vector3(pr[1], pr[3], pr[2]), Vector3(pr[1], -6.0, pr[2])) as Dictionary
		if h.is_empty() or absf((h.position as Vector3).y - float(pr[4])) > 0.15:
			bad.append("%s %s" % [pr[0], (h.position as Vector3).y if !h.is_empty() else "none"])
	var ceiling := ray.call(Vector3(-100.0, 1.0, -160.0), Vector3(-100.0, 20.0, -160.0)) as Dictionary
	check(bad.is_empty() and !ceiling.is_empty() and absf((ceiling.position as Vector3).y - KeelungRegion.TERMINAL_H) < 0.1,
		"solid underfoot: the yard, the terminal's hall (its ceiling at %.1f m), the berth, the ramp, the terrace, an aisle, the crane lane %s"
			% [(ceiling.position as Vector3).y if !ceiling.is_empty() else -1.0, bad])

	var open := []
	for e in [["the west cliff", Vector3(-185.0, 1.0, -250.0), Vector3(-200.0, 1.0, -250.0)], ["the east cliff", Vector3(145.0, 1.0, -250.0), Vector3(160.0, 1.0, -250.0)],
			["the west quay's edge", Vector3(-64.0, 0.5, -250.0), Vector3(-56.0, 0.5, -250.0)], ["the east quay's edge", Vector3(64.0, 0.5, -320.0), Vector3(56.0, 0.5, -320.0)],
			["the mouth (west)", Vector3(-90.0, 0.5, -410.0), Vector3(-90.0, 0.5, -430.0)], ["the mouth (east)", Vector3(100.0, 0.5, -412.0), Vector3(100.0, 0.5, -430.0)],
			["the fort's parapet", Vector3(-160.0, KeelungRegion.FORT_H + 0.5, -410.0), Vector3(-160.0, KeelungRegion.FORT_H + 0.5, -430.0)],
			["the terminal's west wall", Vector3(-140.0, 1.0, -160.0), Vector3(-160.0, 1.0, -160.0)]]:
		if (ray.call(e[1], e[2]) as Dictionary).is_empty():
			open.append(e[0])
	check(open.is_empty(), "closed: the cliffs, the quays' edges, the harbour mouth, the fort's parapet, the terminal's west wall %s" % [open])

	if !k.navigation.is_baked:
		await k.navigation.navigation_ready
	var map := p.get_world_3d().navigation_map
	await wait_until(func(): return NavigationServer3D.map_get_path(map, Vector3(-100.0, 0.0, 0.0), Vector3(-60.0, 0.0, 0.0), true).size() > 0, 20.0)
	var reach := []
	for goal in [["the terminal's hall", Vector3(-100.0, 0.0, -160.0)], ["the fort's terrace", Vector3(-150.0, KeelungRegion.FORT_H, -392.0)],
			["the berth", Vector3(-70.0, 0.0, -330.0)], ["a container aisle", Vector3(104.0, 0.0, -300.0)], ["the crane lane", Vector3(70.0, 0.0, -380.0)]]:
		var path := NavigationServer3D.map_get_path(map, Vector3(-100.0, 0.0, 0.0), goal[1], true)
		var off : float = path[path.size() - 1].distance_to(goal[1]) if path.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s %.1f m off" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh reaches the terminal, the fort's terrace, the berth, the container aisles, the crane lane %s" % [reach])
	Damageable.god_mode = false
	GameMode.set_mode(GameMode.Mode.STORY)
