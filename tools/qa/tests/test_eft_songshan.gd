extends "res://tools/qa/test_case.gd"
## WP-082 stage 4a: Songshan Airport (SongshanRegion, region.tres; Taipei's exit north; D-149).
## - The region is known: its connector, Taipei as its neighbour; Taipei lists it and its arrival from there
##   (KeelungRdNorth).
## - Taipei's exit north (Keelung Road), the road up to it clear: on foot, the journey is offered; arrival on Dunhua
##   North Road facing the terminal.
## - Built: the containers, the infected zones, the signs (every character in the font), two airliners, Amy's plane
##   in the hangar.
## - Solid underfoot: the road, the forecourt, the terminal's floor, the apron, the taxiway, the runway, the hangar's
##   floor, the fuel farm; the airliners and the plane are solid.
## - Closed at its edges (the hoardings, the road's end).
## - The navigation mesh runs from the arrival into the terminal, out through a gate door to the apron, to the hangar,
##   the fuel farm, both ends of the runway.
## - The way back: Taipei at Keelung Road's north end, facing south into the city.
## - Story mode: the plane's departure post in the hangar; free roam: none. Taipei's exit north waits for a3_amy_met.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const SONGSHAN := "res://game/world/regions/songshan/songshan_region.tscn"


func _load(scene: String, root_name: String, story: bool) -> Node:
	GameMode.set_mode(GameMode.Mode.STORY if story else GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(scene)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene(root_name, 120.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	return root


func run() -> void:
	Travel.force_event = "quiet"
	Damageable.god_mode = true
	var ss_def := RegionManager.get_definition(&"songshan")
	var tp_def := RegionManager.get_definition(&"taipei")
	check(ss_def != null and ss_def.has_connector(&"DunhuaNorth") and ss_def.default_connector == &"DunhuaNorth" and ss_def.neighbours.has(&"taipei")
			and tp_def.neighbours.has(&"songshan") and tp_def.has_connector(&"KeelungRdNorth"),
		"Songshan is a region (arrival: DunhuaNorth); Taipei lists it and its arrival from there")
	var tp := await _load(TAIPEI, "TaipeiRegion", false)
	check(tp != null, "Taipei loads (free roam)")
	if tp == null:
		return
	var region := get_tree().get_first_node_in_group(&"taipei_region")
	if region == null:
		region = get_tree().current_scene.find_child("TaipeiRegion*", true, false)
	var ex : TravelExit = null
	for x in get_tree().current_scene.find_children("*", "TravelExit", true, false):
		if (x as TravelExit).destination == &"songshan":
			ex = x
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(-512.0, 1.2, -560.0), Vector3(-512.0, 1.2, -686.0))
	q.exclude = [p.get_rid()]
	var blocked := space.intersect_ray(q)
	check(ex != null and !ex.requires_vehicle and ex.arrival_connector == &"DunhuaNorth" and blocked.is_empty(),
		"Taipei's exit north: Keelung Road's north end, on foot, the road up to it clear %s" % [blocked.get("collider", "")])
	if ex == null:
		return
	p.global_position = ex.global_position
	var offered := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)
	var text : String = DialogueBox.current(get_tree()).dialogue.current.text if offered else ""
	check(offered and text.contains("Songshan"), "on foot: the journey north is offered ('%s')" % text.substr(0, 60))
	if !offered:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var ss := await wait_for_scene("SongshanRegion", 120.0)
	await frames(30)
	check(ss != null and RegionManager.current_id == &"songshan", "Songshan loads")
	if ss == null:
		return
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var s := get_tree().get_first_node_in_group(&"songshan_region") as SongshanRegion
	p = StoryKit.player(get_tree())
	var fwd := -p.global_transform.basis.z
	check(p.global_position.distance_to(SongshanRegion.ARRIVAL) < 2.0 and fwd.z < -0.9,
		"arrival on Dunhua North Road, facing north to the terminal (%s)" % p.global_position)

	# Built.
	var missing := []
	for l in s.labels + [s.exit.label]:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(s.containers.size() == 12 and s.zones.size() == 8 and s.airliners.size() == 2 and s.plane != null and missing.is_empty() and s.labels.size() >= 20 and s.street.used.size() >= 40
			and s.departure == null,
		"built: %d containers, %d infected zones, %d sign labels (missing in the font: %s), two airliners, the plane; free roam: no departure post"
			% [s.containers.size(), s.zones.size(), s.labels.size(), missing])

	# Solid underfoot.
	space = p.get_world_3d().direct_space_state
	var down := func(x: float, z: float, from_y: float) -> Dictionary:
		var r := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, -6.0, z))
		r.exclude = [p.get_rid()]
		return space.intersect_ray(r)
	var probes := [["the road", 0.0, 56.0, 5.0, 0.0], ["Dunhua North Road", -40.0, 90.0, 5.0, 0.0], ["the forecourt", -65.0, 42.0, 4.0, 0.0],
		["the terminal's floor", -65.0, 18.0, 6.0, 0.1], ["the apron", -70.0, -10.0, 5.0, 0.0], ["the taxiway", 60.0, -54.0, 5.0, 0.0],
		["the runway", 100.0, -100.0, 5.0, 0.0], ["the hangar's floor", 120.0, -10.0, 8.0, 0.08], ["the fuel farm", 190.0, -12.0, 5.0, 0.1]]
	var bad := []
	for pr in probes:
		var h := down.call(pr[1], pr[2], pr[3]) as Dictionary
		if h.is_empty() or absf((h.position as Vector3).y - float(pr[4])) > 0.15:
			bad.append("%s %s" % [pr[0], (h.position as Vector3).y if !h.is_empty() else "none"])
	check(bad.is_empty(), "solid underfoot: the road, Dunhua, the forecourt, the terminal, the apron, the taxiway, the runway, the hangar, the fuel farm %s" % [bad])
	var jet := down.call(AIRLINERS_X(), -24.0, 12.0) as Dictionary
	var wing := down.call(SongshanRegion.PLANE.x + 4.0, SongshanRegion.PLANE.z - 0.3, 6.0) as Dictionary
	check(!jet.is_empty() and (jet.position as Vector3).y > 4.0 and !wing.is_empty() and wing.collider == s.plane,
		"an airliner's fuselage and the plane's wing are solid")

	# Closed at its edges.
	var ray := func(a: Vector3, b: Vector3) -> bool:
		var r := PhysicsRayQueryParameters3D.create(a, b)
		r.exclude = [p.get_rid()]
		return !space.intersect_ray(r).is_empty()
	var edges := [["the north hoarding", Vector3(0, 1, -140), Vector3(0, 1, -160)], ["the west hoarding", Vector3(-290, 1, -50), Vector3(-310, 1, -50)],
		["the east hoarding", Vector3(290, 1, -50), Vector3(310, 1, -50)], ["the south hoarding", Vector3(100, 1, 100), Vector3(100, 1, 120)],
		["the road's end", Vector3(-40, 1, 108), Vector3(-40, 1, 120)]]
	var open := []
	for e in edges:
		if !ray.call(e[1], e[2]):
			open.append(e[0])
	check(open.is_empty(), "closed at the edges: the hoardings, the road's end %s" % [open])

	# The navigation mesh.
	if !s.navigation.is_baked:
		await s.navigation.navigation_ready
	var map := p.get_world_3d().navigation_map
	var from := Vector3(-40.0, 0.0, 92.0)
	await wait_until(func(): return NavigationServer3D.map_get_path(map, from, Vector3(-40.0, 0.0, 70.0), true).size() > 0, 15.0)
	var reach := []
	for goal in [["the terminal hall", Vector3(-65.0, 0.1, 18.0)], ["the apron, through a gate door", Vector3(-70.0, 0.0, -8.0)],
			["the hangar, by the plane", SongshanRegion.PLANE + Vector3(-7.0, 0.08, 2.0)], ["the fuel farm", Vector3(190.0, 0.1, -12.0)],
			["runway 10's end", Vector3(-250.0, 0.0, -100.0)], ["runway 28's end", Vector3(250.0, 0.0, -100.0)]]:
		var path := NavigationServer3D.map_get_path(map, from, goal[1], true)
		var off : float = path[path.size() - 1].distance_to(goal[1]) if path.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s %.1f m off" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh runs from the arrival into the terminal, out to the apron, the hangar, the fuel farm, the runway's ends %s" % [reach])

	# The way back.
	p.global_position = s.exit.global_position
	var back := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)
	check(back and DialogueBox.current(get_tree()).dialogue.current.text.contains("Taipei"), "the way back to Taipei is offered")
	if !back:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var tp2 := await wait_for_scene("TaipeiRegion", 120.0)
	await frames(30)
	p = StoryKit.player(get_tree())
	var f2 := -p.global_transform.basis.z
	check(tp2 != null and RegionManager.current_id == &"taipei" and p.global_position.distance_to(Vector3(-520.0, 1.0, -676.0)) < 2.0 and f2.z > 0.9,
		"back in Taipei at Keelung Road's north end, facing south into the city (%s)" % p.global_position)

	# Story mode: the plane's post; Taipei's exit north waits for Amy Lo.
	await _load(SONGSHAN, "SongshanRegion", true)
	var s2 := get_tree().get_first_node_in_group(&"songshan_region") as SongshanRegion
	check(s2.departure != null and s2.departure.route == &"plane" and s2.departure.global_position.distance_to(SongshanRegion.PLANE) < 9.0,
		"story mode: the plane's departure post in the hangar, by the plane")
	await _load(TAIPEI, "TaipeiRegion", true)
	var ex2 : TravelExit = null
	for x in get_tree().current_scene.find_children("*", "TravelExit", true, false):
		if (x as TravelExit).destination == &"songshan":
			ex2 = x
	var mm := get_node("/root/MissionManager")
	var locked_before := ex2.is_story_locked()
	mm.set_flag("a3_amy_met", true)
	check(locked_before and !ex2.is_story_locked() and ex2.required_flag == "a3_amy_met", "story mode: Taipei's exit north opens once Amy Lo has told Zhen about the plane")
	Travel.force_event = ""
	Damageable.god_mode = false
	GameMode.set_mode(GameMode.Mode.STORY)


static func AIRLINERS_X() -> float:
	return (SongshanRegion.AIRLINERS[0] as Vector3).x
