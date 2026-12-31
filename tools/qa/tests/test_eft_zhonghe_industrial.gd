extends "res://tools/qa/test_case.gd"
## WP-077 stage 2: the Zhonghe industrial park, west of Yonghe town along Jian 1st Road (ZhongheIndustrial, D-130).
## - Built with the landing and the town, its collision under the landing's navigation region.
## - Solid underfoot on the road, in warehouse A (its aisles, the office), the garage's bays, the depot (the
##   forecourt, inside the bund), the pump house, the truck yard, the open container, the container yard.
## - Warehouse A open (its roll-up door and side door), warehouse B shut; the flood wall, the north and south
##   walls closed; the south lots fenced along the road, their gates open.
## - One navigation mesh from the foot of the bridge through Yonghe to the park: the warehouse's aisles and
##   office, the garage, the depot (through its gate and the bund's gap), the pump house, the truck yard, the
##   open container, the container yard; every loot container in reach; every story point for WP-079 on the
##   ground and in reach.
## - Loot: ids unique, a table each, the pump house's locker holds a fuel can; the zones in the landing's
##   population; every sign's characters in the font; points of interest over solid ground; the skylights cast
##   no shadow. Free roam: nothing spawns.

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
	var z := landing.industrial if landing else null
	check(z != null and z.is_inside_tree() and landing.navigation.is_ancestor_of(z.geo) and z.trucks >= 6 and z.stacked > 20,
		"the industrial park is built with the landing, under its navigation (%d trucks, %d shipping containers)" % [z.trucks if z else 0, z.stacked if z else 0])
	if z == null:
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

	# Solid underfoot.
	var bad : Array[String] = []
	for f in [["Jian 1st Rd", Vector3(-400.0, 0, 0.0), 0.0], ["the gate", Vector3(-300.0, 0, 0.0), 0.0],
			["warehouse A's front aisle", Vector3(-383.0, 0, 24.0), 0.0], ["its main aisle", Vector3(-360.0, 0, 40.0), 0.0],
			["its office", Vector3(-392.0, 0, 56.0), 0.0], ["the garage's bay 3", Vector3(-313.0, 0, 22.0), 0.0],
			["the depot's forecourt", Vector3(-452.0, 0, -14.0), 0.0], ["inside the bund", Vector3(-440.0, 0, -32.0), 0.0],
			["the pump house", Vector3(-431.0, 0, -19.0), 0.0], ["the truck yard", Vector3(-372.0, 0, -36.0), 0.0],
			["the open container", Vector3(-350.0, 0, -30.0), 0.1], ["the container yard", Vector3(-420.0, 0, 76.0), 0.0],
			["the alley between the warehouses", Vector3(-405.0, 0, 40.0), 0.0]]:
		var at : Vector3 = f[1]
		var hit : Dictionary = ray.call(at + Vector3(0, 2.2, 0), at - Vector3(0, 1.0, 0))
		if hit.is_empty() or absf(hit.position.y - f[2]) > 0.12:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "solid underfoot on the road, in the warehouse, the office, the garage, the depot, the pump house, the yard, the containers: %s" % [bad])

	# Walls, doors, fences.
	var shut : Array[String] = []
	var leaks : Array[String] = []
	for e in [["the flood wall", Vector3(-466.0, 1.2, 0.0), Vector3(-480.0, 1.2, 0.0)], ["the north wall", Vector3(-420.0, 1.2, 86.0), Vector3(-420.0, 1.2, 92.0)],
			["the south wall", Vector3(-372.0, 1.2, -66.0), Vector3(-372.0, 1.2, -76.0)], ["warehouse B's front", Vector3(-441.0, 1.2, 12.0), Vector3(-441.0, 1.2, 30.0)],
			["the depot's fence", Vector3(-466.0, 1.2, -5.0), Vector3(-466.0, 1.2, -15.0)], ["the fence between the depot and the yard", Vector3(-412.0, 1.2, -30.0), Vector3(-402.0, 1.2, -30.0)],
			["the factory", Vector3(-317.0, 1.2, -11.0), Vector3(-317.0, 1.2, -20.0)]]:
		if (ray.call(e[1], e[2]) as Dictionary).is_empty():
			leaks.append(e[0])
	for e in [["warehouse A's roll-up door", Vector3(-382.75, 1.2, 14.0), Vector3(-382.75, 1.2, 26.0)], ["its side door", Vector3(-337.0, 1.2, 44.9), Vector3(-344.0, 1.2, 44.9)],
			["the depot's gate", Vector3(-452.0, 1.2, -4.0), Vector3(-452.0, 1.2, -14.0)], ["the yard's gate", Vector3(-374.0, 1.2, -4.0), Vector3(-374.0, 1.2, -20.0)],
			["the bund's gap", Vector3(-442.5, 0.6, -24.0), Vector3(-442.5, 0.6, -32.0)], ["the pump house's door", Vector3(-432.3, 1.2, -12.0), Vector3(-432.3, 1.2, -20.0)],
			["the garage's bay 2", Vector3(-321.0, 1.2, 10.0), Vector3(-321.0, 1.2, 20.0)]]:
		if !(ray.call(e[1], e[2]) as Dictionary).is_empty():
			shut.append(e[0])
	check(leaks.is_empty() and shut.is_empty(), "closed: the walls, warehouse B, the fences, the factory (open: %s); open: the doors and gates (shut: %s)" % [leaks, shut])

	# Navigation.
	if !landing.navigation.is_baked:
		await landing.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var start := Vector3(30.0, 0.0, 0.0)
	var reach := []
	var goals := [["the park's gate", Vector3(-300.0, 0.0, 0.0)], ["the flood wall's jam", Vector3(-458.0, 0.0, 0.0)],
		["warehouse A's main aisle", Vector3(-360.0, 0.0, 40.0)], ["its office", Vector3(-392.0, 0.0, 56.0)],
		["the garage", Vector3(-313.0, 0.0, 22.0)], ["inside the bund", Vector3(-440.0, 0.0, -32.0)],
		["the pump house", Vector3(-431.0, 0.0, -19.0)], ["the truck yard", Vector3(-372.0, 0.0, -36.0)],
		["the open container", Vector3(-349.0, 0.1, -30.0)], ["the container yard", Vector3(-420.0, 0.0, 76.0)],
		["the scrap yard", Vector3(-320.0, 0.0, 72.0)]]
	for k in z.STORY_POINTS:
		goals.append(["story point '%s'" % k, z.STORY_POINTS[k]])
	for g in goals:
		var pth := NavigationServer3D.map_get_path(map, start, g[1], true)
		var off := pth[pth.size() - 1].distance_to(g[1]) if pth.size() > 0 else 99.0
		if off > 1.2:
			reach.append("%s (%.1f m off)" % [g[0], off])
	check(reach.is_empty(), "the navigation mesh runs from the foot of the bridge through Yonghe into the park: the warehouse, the office, the garage, the bund, the pump house, the yard, the containers, the scrap yard, the 4 story points: %s" % [reach])
	var no_way := []
	for c in z.containers:
		var at : Vector3 = c.global_position
		var pth := NavigationServer3D.map_get_path(map, start, at, true)
		if pth.size() == 0 or Vector2(pth[pth.size() - 1].x, pth[pth.size() - 1].z).distance_to(Vector2(at.x, at.z)) > 1.6:
			no_way.append(c.container_id)
	check(no_way.is_empty(), "a way to within reach of each of the %d loot containers (not: %s)" % [z.containers.size(), no_way])
	var floating := []
	for k in z.STORY_POINTS:
		var at : Vector3 = z.STORY_POINTS[k]
		var hit : Dictionary = ray.call(at + Vector3(0, 2.0, 0), at - Vector3(0, 1.0, 0))
		if hit.is_empty() or absf(hit.position.y - at.y) > 0.12:
			floating.append(k)
	check(floating.is_empty() and z.STORY_POINTS.size() == 4, "the 4 story points for WP-079 stand on clear ground (not: %s)" % [floating])

	# Loot, zones, signs, points of interest, skylights.
	var ids := {}
	var no_table := 0
	var fuel := false
	for c in z.containers:
		ids[c.container_id] = true
		if c.loot_table == null:
			no_table += 1
		if c.container_id == "zhonghe/pump_house" and c.guaranteed_items.has(&"fuel_can"):
			fuel = true
	check(z.containers.size() == 16 and ids.size() == 16 and no_table == 0 and fuel,
		"16 loot containers, ids unique, a table each; the pump house's locker holds a fuel can")
	check(z.zones.size() == 6 and z.zones.all(func(q): return q.get_parent() == pop) and landing.zones.size() == 2 and landing.town.zones.size() == 6,
		"6 infected zones in the landing's population, with the landing's 2 and the town's 6")
	var missing := []
	for l in z.labels:
		for ch in l.text:
			if ch != " " and ch != "\n" and !l.font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(z.labels.size() + z.boards * 2 == 22 and z.boards == 6 and missing.is_empty(), "11 signs: %d painted boards, %d labels on plates, every character in the sign font (missing %s)" % [z.boards, z.labels.size(), missing])
	var off_ground := []
	for poi in ZhongheIndustrial.pois():
		var at : Vector3 = poi.pos
		var hit : Dictionary = ray.call(at + Vector3(0, 1.0, 0), at - Vector3(0, 3.0, 0))
		if hit.is_empty() or at.y - hit.position.y > 1.2 or at.y - hit.position.y < 0.5:
			off_ground.append(poi.id)
	check(ZhongheIndustrial.pois().size() == 8 and off_ground.is_empty(), "8 points of interest, each over solid ground (%s)" % [off_ground])
	var sky := z.detail.get_node_or_null(^"Skylights") as GeometryInstance3D
	check(sky != null and sky.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "the skylights let the daylight through (no shadow)")

	# The player stands in the warehouse.
	p.global_position = Vector3(-360.0, 1.5, 40.0)
	await seconds(1.5)
	check(p.global_position.y > -0.2 and p.global_position.y < 1.2 and Vector2(p.global_position.x, p.global_position.z).distance_to(Vector2(-360.0, 40.0)) < 0.5,
		"the player stands in warehouse A (%s)" % [p.global_position])

	# Free roam: nothing spawns.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(SCENE)
	var root_id := root.get_instance_id()
	await wait_until(func(): return _scene_id() != root_id, 90.0)
	var root2 := await wait_for_scene("NewTaipeiLanding", 90.0)
	await seconds(6.0)
	var pop2 := PopulationManager.find(get_tree())
	var z2 := get_tree().get_first_node_in_group(&"zhonghe_industrial") as ZhongheIndustrial
	check(root2 != null and z2 != null and z2.zones.size() == 6 and pop2 != null and pop2.alive_total == 0,
		"free roam: the park is built, nothing spawns (%d alive)" % [pop2.alive_total if pop2 else -1])
	GameMode.set_mode(GameMode.Mode.STORY)
