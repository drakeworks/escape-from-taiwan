extends "res://tools/qa/test_case.gd"
## WP-240: Taipei's navigation map holds only the links near the player (NearLinks) and the escalators next to his level (T101FloorPopulation): each link made
## every change of the map 1 ms slower, 110 ms frames on the way into Taipei 101. A door's own say over its link stays; everything is back when he is near again;
## the infected are made ready while loading; the fire's and the blast's materials are in the warm-up.

func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	await wait_for_scene("TaipeiRegion", 60.0)
	await seconds(1.0)
	var region := get_tree().current_scene as Node3D
	var p := find_player()
	p.set_physics_process(false)
	var near := region.get_node("NearLinks") as NearLinks
	var map := region.get_world_3d().navigation_map
	var pop := PopulationManager.find(get_tree())
	check(pop.pool.total_count() >= 16, "%d infected are ready before they are needed" % pop.pool.total_count())
	await seconds(1.0)
	var links := region.find_children("*", "NavigationLink3D", true, false)
	var on := func() -> Array: return NavigationServer3D.map_get_links(map).map(func(r): return instance_from_id(NavigationServer3D.link_get_owner_id(r))).filter(func(n): return n != null)
	var far : Array = on.call().filter(func(n): return NearLinks._far(n, p.global_position) > NearLinks.OFF + 5.0)
	check(far.is_empty() and near.away.size() > 0, "no far link is on the map (%d on it, %d kept off, %d in the city)" % [on.call().size(), near.away.size(), links.size()])
	# to one that is kept off: it is back; its owner's no stays a no
	var l : NavigationLink3D = null
	for r in near.away:
		var n := instance_from_id(near.away[r]) as NavigationLink3D
		if n and n.enabled:
			l = n
			break
	check(l != null, "one to visit")
	if l:
		p.global_position = l.to_global(l.start_position) + Vector3(3, 1, 0)
		await seconds(1.0)
		check(on.call().has(l), "going there puts it back on the map")
		l.enabled = false
		await seconds(1.0)
		var usable := func() -> bool: return on.call().has(l) and NavigationServer3D.link_get_enabled(l.get_rid())
		var shut : bool = !usable.call()
		p.global_position = Vector3(-40, 1.2, 150)
		await seconds(1.0)
		p.global_position = l.to_global(l.start_position) + Vector3(3, 1, 0)
		await seconds(1.0)
		check(shut and !usable.call(), "one its owner has shut stays off, going and coming")
		l.enabled = true
		await seconds(0.8)
		check(usable.call(), "and is there again when he opens it")
	# the mall: the escalators of his level and the next ones
	p.global_position = Vector3(T101Mall.EAST_LINK.end.x - 12.0, 1.2, T101Mall.EAST_LINK.get_center().y)
	var fp := region.find_child("FloorPopulation", true, false) as T101FloorPopulation
	await wait_until(func(): return fp.is_ready("P:5") and fp.is_ready("P:1") and fp.floors["P:1"].has("links"), 60.0)
	await seconds(0.8)
	var have := fp.floors.keys().filter(func(k): return fp.floors[k].has("links") and !fp.floors[k].links.is_empty())
	check(have.has("P:1") and !have.has("P:4") and !have.has("P:5"), "from the ground floor only the escalators near it are joined (%s)" % str(have))
