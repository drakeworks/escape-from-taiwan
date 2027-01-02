extends "res://tools/qa/test_case.gd"
## WP-079 stage 2: Tamsui (TamsuiRegion, region.tres; New Taipei's exit north; D-136).
## - The region is known: its connector, New Taipei as its neighbour; New Taipei lists Tamsui and its arrival
##   from there (ZhulinRoadNorth).
## - New Taipei's exit north (Zhulin Road): on foot, refused (a vehicle); in the truck, the journey; arrival at
##   MRT Tamsui Station, on foot, facing into town, the truck Zhen came in parked by the road.
## - The town is built: the old street's shophouses (six open shops), the containers, the infected zones, the
##   signs (every character in the font), the Golden Harvest on the sand.
## - Solid underfoot at each level: the street, an open shop, the station plaza, the ramp, the fort's terrace,
##   Lover's Bridge, the ferry pier, the beach, the boat's deck; the harbour basin is water.
## - Closed at its edges (the hoardings, the road's end, the breakwater, the bank's railing).
## - The navigation mesh reaches the fort's terrace, the wharf hall, the beach by the boat.
## - The road back: on foot refused; in the truck, back to New Taipei at Zhulin Road's north end, facing town.

const NT := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"


func _drive_into(truck: DrivableCar, exit: TravelExit, p: Node3D) -> bool:
	truck.global_position = exit.global_position + Vector3(0, -0.6, 0)
	await frames(5)
	if truck.driver == null:
		truck.enter(p)
	await frames(5)
	truck.global_position = exit.global_position + Vector3(0, -0.6, 0)
	truck.linear_velocity = Vector3.ZERO
	return await wait_until(func(): return DialogueBox.current(get_tree()) != null, 4.0)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	Travel.force_event = "quiet"
	Damageable.god_mode = true
	var ts_def := RegionManager.get_definition(&"tamsui")
	var nt_def := RegionManager.get_definition(&"new_taipei")
	check(ts_def != null and ts_def.has_connector(&"TamsuiStation") and ts_def.default_connector == &"TamsuiStation" and ts_def.neighbours.has(&"new_taipei")
			and nt_def.neighbours.has(&"tamsui") and nt_def.has_connector(&"ZhulinRoadNorth"),
		"Tamsui is a region (arrival: TamsuiStation); New Taipei lists it and its arrival from there")
	CogitoSceneManager.start_new_game(NT)
	var nt := await wait_for_scene("NewTaipeiLanding", 90.0)
	check(nt != null, "New Taipei loads (free roam)")
	if nt == null:
		return
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	var p := StoryKit.player(get_tree())
	var ex := landing.exit_tamsui
	var space := p.get_world_3d().direct_space_state
	# The east lane up Zhulin Road (abandoned cars lie along the middle of it) to the exit's box.
	var q := PhysicsRayQueryParameters3D.create(Vector3(-149.0, 1.0, 10.0), Vector3(-149.0, 1.0, 60.0))
	q.exclude = [p.get_rid()]
	var blocked := space.intersect_ray(q)
	check(ex != null and ex.destination == &"tamsui" and ex.requires_vehicle and ex.arrival_connector == &"TamsuiStation" and blocked.is_empty()
			and ex.global_position.distance_to(NewTaipeiLanding.TAMSUI_EXIT) < 0.1,
		"New Taipei's exit north: Zhulin Road's north end, by vehicle, the road up to it clear")
	Travel.last_refusal = ""
	p.global_position = ex.global_position
	await wait_until(func(): return Travel.last_refusal != "", 3.0)
	check(Travel.last_refusal.contains("need a vehicle") and DialogueBox.current(get_tree()) == null, "on foot: refused ('%s')" % Travel.last_refusal)
	p.global_position = ex.global_position + Vector3(0, 0, -12.0)
	await seconds(0.6)
	var truck := landing.industrial.truck
	truck.use_input_actions = false
	var offered := await _drive_into(truck, ex, p)
	var text : String = DialogueBox.current(get_tree()).dialogue.current.text if offered else ""
	check(offered and text.contains("Tamsui") and text.contains("by car"), "in the truck: the journey north is offered ('%s')" % text.substr(0, 60))
	if !offered:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var ts := await wait_for_scene("TamsuiRegion", 120.0)
	await frames(30)
	check(ts != null and RegionManager.current_id == &"tamsui", "Tamsui loads")
	if ts == null:
		return
	pop = PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	p = StoryKit.player(get_tree())
	var fwd := -p.global_transform.basis.z
	var on_foot : bool = !p.has_meta(&"in_vehicle") or p.get_meta(&"in_vehicle") == null
	check(p.global_position.distance_to(TamsuiRegion.ARRIVAL) < 2.0 and fwd.x < -0.9 and on_foot,
		"arrival at MRT Tamsui Station, on foot, facing west into town (%s)" % p.global_position)
	check(t.truck != null and t.truck.body_kind == &"delivery" and t.truck.locked_text == "" and t.truck.global_position.distance_to(TamsuiRegion.TRUCK_POS) < 1.5,
		"the truck Zhen came in, parked by the road")

	# Built.
	var missing := []
	for l in t.labels + [t.exit.label]:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(t.lots >= 40 and t.open_lots == 6 and t.containers.size() == 16 and t.zones.size() == 8 and t.boat != null and missing.is_empty() and t.labels.size() >= 8 and t.street.used.size() >= 60,
		"built: %d shophouses (%d open), %d containers, %d infected zones, %d sign labels (missing in the font: %s), %d different painted signs, the Golden Harvest"
			% [t.lots, t.open_lots, t.containers.size(), t.zones.size(), t.labels.size(), missing, t.street.used.size()])

	# Solid underfoot.
	space = p.get_world_3d().direct_space_state
	var down := func(x: float, z: float, from_y: float) -> Dictionary:
		var r := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, -6.0, z))
		r.exclude = [p.get_rid(), t.truck.get_rid()]
		return space.intersect_ray(r)
	var probes := [["the old street", 0.0, 0.0, 5.0, 0.0], ["an open shop (the a-gei)", t._lot_centre(-20.0, -1.0), -14.0, 2.5, 0.0],
		["the station plaza", 160.0, -15.0, 5.0, 0.0], ["the ramp's middle", -40.0, -42.0, 9.0, 3.0],
		["the fort's terrace", -40.0, -66.0, 12.0, TamsuiRegion.TERRACE_H], ["Lover's Bridge", -200.0, TamsuiRegion.BRIDGE_Z, 5.0, 0.02],
		["the ferry pier", 40.0, 80.0, 5.0, 0.0], ["the beach", -260.0, 30.0, 5.0, TamsuiRegion.sand_y(-260.0)]]
	var bad := []
	for pr in probes:
		var h := down.call(pr[1], pr[2], pr[3]) as Dictionary
		if h.is_empty() or absf((h.position as Vector3).y - float(pr[4])) > 0.15:
			bad.append("%s %s" % [pr[0], (h.position as Vector3).y if !h.is_empty() else "none"])
	check(bad.is_empty(), "solid underfoot at each level: the street, a shop, the plaza, the ramp, the terrace, the bridge, the pier, the beach %s" % [bad])
	var deck := down.call(TamsuiRegion.BOAT.x - 1.0, TamsuiRegion.BOAT.z, 9.0) as Dictionary
	var basin := down.call(-200.0, 48.0, 5.0) as Dictionary
	check(!deck.is_empty() and t.boat.is_ancestor_of(deck.collider) and (deck.position as Vector3).y > 0.6 and (deck.position as Vector3).y < 2.2
			and !basin.is_empty() and (basin.position as Vector3).y < -3.0,
		"the Golden Harvest's deck is solid (y %.2f); the harbour basin is water to its bed" % [(deck.position as Vector3).y if !deck.is_empty() else -99.0])

	# Closed at its edges.
	var ray := func(a: Vector3, b: Vector3) -> bool:
		var r := PhysicsRayQueryParameters3D.create(a, b)
		r.exclude = [p.get_rid(), t.truck.get_rid()]
		return !space.intersect_ray(r).is_empty()
	var edges := [["the north hoarding", Vector3(0, 1, -100), Vector3(0, 1, -120)], ["the east hoarding", Vector3(185, 1, -30), Vector3(200, 1, -30)],
		["the road's end", Vector3(192, 1, 0), Vector3(206, 1, 0)], ["the breakwater, west", Vector3(-300, 0.2, 0), Vector3(-330, 0.2, 0)],
		["the breakwater, south", Vector3(-280, 0.2, 40), Vector3(-280, 0.2, 70)], ["the bank's railing", Vector3(0, 0.5, 55), Vector3(0, 0.5, 62)],
		["the basin's railing", Vector3(-180, 0.5, 48), Vector3(-190, 0.5, 48)]]
	var open := []
	for e in edges:
		if !ray.call(e[1], e[2]):
			open.append(e[0])
	check(open.is_empty(), "closed at the edges: hoardings, the road's end, the breakwater, the railings %s" % [open])

	# The navigation mesh.
	if !t.navigation.is_baked:
		await t.navigation.navigation_ready
	var map := p.get_world_3d().navigation_map
	# The server takes the baked mesh in on its next sync: wait until a path exists at all (found by the full QA
	# at 0123, where the bake had only just finished).
	await wait_until(func(): return NavigationServer3D.map_get_path(map, Vector3(150.0, 0.0, 0.0), Vector3(120.0, 0.0, 0.0), true).size() > 0, 15.0)
	var reach := []
	for goal in [["the fort's terrace", Vector3(-40.0, TamsuiRegion.TERRACE_H, -68.0)], ["the wharf hall", Vector3(-160.0, 0.0, 24.0)],
			["the beach by the boat", Vector3(-258.0, TamsuiRegion.sand_y(-258.0), -14.0)], ["the ferry pier", Vector3(40.0, 0.0, 84.0)]]:
		var path := NavigationServer3D.map_get_path(map, Vector3(150.0, 0.0, 0.0), goal[1], true)
		var off : float = path[path.size() - 1].distance_to(goal[1]) if path.size() > 0 else 99.0
		if off > 1.5:
			reach.append("%s %.1f m off" % [goal[0], off])
	check(reach.is_empty(), "the navigation mesh runs from the station to the fort's terrace, the wharf, the beach, the pier %s" % [reach])

	# The road back.
	Travel.last_refusal = ""
	p.global_position = t.exit.global_position
	await wait_until(func(): return Travel.last_refusal != "", 3.0)
	check(Travel.last_refusal.contains("need a vehicle"), "the road back on foot: refused")
	p.global_position = t.exit.global_position + Vector3(-14.0, 0, 0)
	await seconds(0.6)
	t.truck.use_input_actions = false
	var back := await _drive_into(t.truck, t.exit, p)
	check(back and DialogueBox.current(get_tree()).dialogue.current.text.contains("New Taipei"), "in the truck: the road back to New Taipei is offered")
	if !back:
		return
	DialogueBox.current(get_tree()).dialogue.choose(0)
	var nt2 := await wait_for_scene("NewTaipeiLanding", 120.0)
	await frames(30)
	p = StoryKit.player(get_tree())
	var f2 := -p.global_transform.basis.z
	check(nt2 != null and RegionManager.current_id == &"new_taipei" and p.global_position.distance_to(Vector3(-152.0, 1.0, 52.0)) < 2.0 and f2.z < -0.9,
		"back in New Taipei at Zhulin Road's north end, facing down it into town (%s)" % p.global_position)
	Travel.force_event = ""
	Damageable.god_mode = false
	GameMode.set_mode(GameMode.Mode.STORY)
