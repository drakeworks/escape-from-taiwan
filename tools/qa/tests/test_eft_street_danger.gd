extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-250 (D-317): danger with a rhythm.
## - **The streets' ground** (StreetNav): it is where nothing solid stands (baked beforehand: run tools/navmesh/bake_taipei_streets.gd again if this fails), all along the roads,
##   only its squares near the player are on the map, and every site has places to walk over to it; an infected gets from a street into a site's lane and back.
## - **The director** (StreetDirector): brings a group of two or three, out of his sight and within the budget, who come to him; then it is quiet for 30 s at least and no
##   zone sends anybody near; nothing in a safehouse, in a vehicle, in a talk, with a menu open, badly hurt, under a roof, or while a raid is on.
## - **The brute** is bent over after its blow and takes more; breath comes back sooner.
const LANE := Vector3(-40.0, 1.2, 142.0)
const ROAD := Vector3(-330.0, 1.2, 75.0)
var p : EFTPlayer
var pop : PopulationManager
var dir : StreetDirector


func _go(at: Vector3, look: Vector3) -> void:
	place_player(p, at, look)
	p.velocity = Vector3.ZERO
	await seconds(1.5)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(RegionManager.get_definition(&"taipei").scene_path)
	await wait_for_scene("TaipeiRegion", 90.0)
	for f in ["a1_fever_done", "a1_done"]:
		MissionManager.set_flag(f, true)
	await seconds(4.0)
	p = find_player() as EFTPlayer
	pop = PopulationManager.find(get_tree())
	dir = p.street_director
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	await _ground()
	await _over()
	await _holds()
	await _brings()
	await _brute()


func _ground() -> void:
	var root := get_tree().current_scene as TaipeiRegion
	var nav := root.streets
	check(nav != null and nav.seams.size() > 200, "the streets have their own ground and places to walk over (%d)" % (nav.seams.size() / 2 if nav else 0))
	await _go(ROAD, ROAD + Vector3(5, 0, 0))
	nav.tick()
	var on := nav._squares.keys().filter(func(k): return nav._squares[k].enabled)
	var far := on.filter(func(k): return Vector2(ROAD.x, ROAD.z).distance_to((Vector2(k) + Vector2(0.5, 0.5)) * nav.SQUARE) > 220.0)
	check(on.size() >= 4 and on.size() < nav._squares.size() / 2 and far.is_empty(), "only the squares near him are on the map (%d of %d)" % [on.size(), nav._squares.size()])
	# Nothing solid on it: a body's room over the middle of a good many of its polygons, and ground under them.
	var space := root.get_world_3d().direct_space_state
	var body := PhysicsShapeQueryParameters3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.25
	c.height = 1.2
	body.shape = c
	body.exclude = [p.get_rid()]
	var looked := 0
	var bad := []
	for k in nav._squares:
		var nm : NavigationMesh = nav._squares[k].navigation_mesh
		var vs := nm.get_vertices()
		for i in range(0, nm.get_polygon_count(), 3):
			var mid := Vector3.ZERO
			var poly := nm.get_polygon(i)
			for v in poly:
				mid += vs[v] / poly.size()
			looked += 1
			body.transform = Transform3D(Basis(), Vector3(mid.x, 1.05, mid.z))
			var hit := space.intersect_shape(body, 4).filter(func(h): return !(h.collider is RigidBody3D) and !(h.collider is CharacterBody3D) and !_thin(h))
			var under := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(mid.x, 1.2, mid.z), Vector3(mid.x, -1.0, mid.z), 1))
			if !hit.is_empty() or under.is_empty():
				bad.append("%s %s" % [mid.snapped(Vector3.ONE * 0.1), hit[0].collider.get_path() if !hit.is_empty() else "no ground"])
	check(looked > 800 and bad.size() <= looked / 100, "nothing stands on the streets' ground (%d of %d places do not fit: %s)" % [bad.size(), looked, bad.slice(0, 4)])
	var sites := {}
	for i in nav.seam_of:
		sites[nav.sites[i]] = int(sites.get(nav.sites[i], 0)) + 1
	var without := ["XinyiSouth/Navigation", "NightMarket/Navigation", "AnheLanes/Navigation", "XinyiHospital/Navigation", "NangangLab/Navigation", "MrtStation/Navigation"].filter(func(s): return !sites.has(s))
	check(without.is_empty(), "every site is reached from the streets (%s)" % sites)
	var gaps := []
	for road in [[Vector2(-680, 75), Vector2(680, 75)], [Vector2(-520, -680), Vector2(-520, 190)], [Vector2(-205, -120), Vector2(-205, 190)], [Vector2(80, -120), Vector2(80, 190)], [Vector2(315, 60), Vector2(315, -100)]]:
		var n := int((road[0] as Vector2).distance_to(road[1]) / 10.0)
		for s in n + 1:
			var at : Vector2 = (road[0] as Vector2).lerp(road[1], float(s) / n)
			var found := false
			for dx in [-6, -3, 0, 3, 6]:
				for dz in [-6, -3, 0, 3, 6]:
					found = found or nav._lies(Vector3(at.x + dx, 0.5, at.y + dz)) > 0
			if !found:
				gaps.append(at)
	check(gaps.size() <= 12, "the roads have ground from end to end but where a site has its own (%d gaps: %s)" % [gaps.size(), gaps.slice(0, 5)])


## Lamp posts, trunks and bins were left out on purpose.
func _thin(h: Dictionary) -> bool:
	var body := h.collider as CollisionObject3D
	var s := body.shape_owner_get_shape(body.shape_find_owner(h.shape), 0)
	return (s is CylinderShape3D and s.radius < 0.38) or (s is CapsuleShape3D and s.radius < 0.38) or (s is BoxShape3D and maxf(s.size.x, s.size.z) < 0.75)


## From the street into a lane, and out of it.
func _over() -> void:
	Damageable.god_mode = true
	for c in [["from Xinyi Road into the lane", Vector3(-40, 1.2, 118), Vector3(-40, 0.3, 82)], ["out of the arcade on to the road", Vector3(-57.3, 1.0, 86), Vector3(-70, 0.3, 97)],
			["from Keelung Road into Anhe's lane", Vector3(-560, 1.2, 153), Vector3(-524, 0.3, 150)]]:
		await _go(c[1], c[2])
		var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, c[2]))
		await frames(3)
		for k in 20:
			inf.perception.knows(p.global_position)
			if await wait_until(func(): return inf.global_position.distance_to(p.global_position) < 2.4, 1.0):
				break
		check(inf.global_position.distance_to(p.global_position) < 2.5, "an infected gets to him %s (%.1f m off)" % [c[0], inf.global_position.distance_to(p.global_position)])
		pop.kill_all()
		await seconds(0.2)
	Damageable.god_mode = false


func _holds() -> void:
	await _go(ROAD, ROAD + Vector3(5, 0, 0))
	dir._scene = 0.0
	StreetDirector.auto_run = true
	pop.auto_spawn = true
	check(dir.on() and !dir.held(p), "on foot on Xinyi Road it may bring somebody")
	var h := p.get_attribute("health")
	h.set_attribute(30.0, 100.0)
	check(dir.held(p), "not while he is badly hurt")
	h.set_attribute(100.0, 100.0)
	p.set_meta(&"in_vehicle", true)
	check(dir.held(p), "not while he drives")
	p.remove_meta(&"in_vehicle")
	p.set_meta(SafeZone.META, true)
	check(dir.held(p), "not in a safehouse")
	p.remove_meta(SafeZone.META)
	var s := StorySequence.play(self, [3.0], {})
	await frames(3)
	check(dir.held(p), "not while a scene is on")
	s.stop()
	s.queue_free()
	await frames(3)
	check(dir.held(p), "nor right after it")
	dir._scene = 0.0
	var raid := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, ROAD + Vector3(40, 0, 0)))
	await frames(3)
	raid.perception.knows(p.global_position)
	check(dir.held(p), "not while the story has sent somebody itself")
	pop.send_away(raid)
	pop.hush(true)
	check(dir.held(p), "not while a scene wants the street to itself")
	pop.hush(false)
	await frames(2)
	check(!dir.held(p), "and then it may again")
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	check(!dir.on(), "never in free roam")
	GameMode.set_mode(GameMode.Mode.STORY)
	await _go(Vector3(-150, 1.3, 222), Vector3(-150, 1.3, 230))      # Xinyi General's ground floor
	check(!dir.outdoors(p), "a building is not the street")
	await _go(Vector3(-76, 1.3, 97), Vector3(-76, 1.3, 90))            # under 7GO's arcade
	check(dir.outdoors(p), "an arcade's pavement is")


func _brings() -> void:
	# The zones are quiet here: what comes is the director's.
	for z in pop.zones:
		z.max_count = 0
	pop.kill_all()
	var groups := 0
	var sizes := []
	var seen := 0
	var most := 0
	var arrived := 0
	var sides := 0
	var slow := 0
	for round_ in 4:
		await _go(ROAD, ROAD + Vector3(5, 0, 0))
		dir._coming.clear()
		dir._heading = Vector3(1, 0, 0)
		dir.now = StreetDirector.Now.WAITING
		dir._scene = 0.0
		var t0 := Time.get_ticks_usec()
		var n : int = await dir._group(p)
		slow = maxi(slow, Time.get_ticks_usec() - t0)
		if n == 0:
			continue
		groups += 1
		sizes.append(n)
		var who := pop.managed.filter(func(i): return is_instance_valid(i) and !i.is_dead and StringName(i.get_meta(&"spawn_zone", &"")) == StreetDirector.ZONE)
		seen += who.filter(func(i): return pop._seen(i.global_position + Vector3(0, 1.3, 0))).size()
		most = maxi(most, pop.alive_total)
		var angles := who.map(func(i): return atan2(i.global_position.x - p.global_position.x, i.global_position.z - p.global_position.z))
		if angles.any(func(a): return angles.any(func(b): return absf(wrapf(a - b, -PI, PI)) > deg_to_rad(60.0))):
			sides += 1
		Damageable.god_mode = true
		if await wait_until(func(): return who.any(func(i): return is_instance_valid(i) and i.global_position.distance_to(p.global_position) < 2.5), 25.0):
			arrived += 1
		pop.kill_all()
		Damageable.god_mode = false
		await seconds(0.3)
	check(groups >= 3, "a group finds a place to come from on the wide road (%d of 4, %s strong)" % [groups, sizes])
	check(sizes.all(func(n): return n >= 2 and n <= 3), "two or three of them in Act 2 (%s)" % [sizes])
	check(seen == 0 and most <= pop.global_budget, "nobody appears before his eyes, and never more than the budget (%d seen, %d of %d)" % [seen, most, pop.global_budget])
	check(arrived == groups, "each group gets to him (%d of %d)" % [arrived, groups])
	check(sides >= 1, "some come from two sides (%d of %d)" % [sides, groups])

	# A full house: who is far off makes room, nobody is added.
	await _go(ROAD, ROAD + Vector3(5, 0, 0))
	var map := p.get_world_3d().navigation_map
	for k in pop.global_budget:
		pop.spawn_at(NavigationServer3D.map_get_closest_point(map, ROAD + Vector3(-45 - 3 * k, 0, 4 * (k % 3) - 4)), &"st_xinyi_w1")
	await frames(3)
	dir._scene = 0.0
	dir._heading = Vector3(1, 0, 0)
	var came : int = await dir._group(p)
	check(came > 0 and pop.alive_total <= pop.global_budget, "with the street full somebody far off goes for them (%d came, %d of %d about)" % [came, pop.alive_total, pop.global_budget])
	pop.kill_all()
	await seconds(0.3)

	# The clock: an encounter, then at least half a minute of quiet.
	Damageable.god_mode = true
	await wait_until(func(): return !dir._busy_placing, 10.0)
	pop.kill_all()
	await _go(ROAD, ROAD + Vector3(5, 0, 0))
	dir._coming.clear()
	dir._since = 100.0
	dir.due = 0.5
	dir.now = StreetDirector.Now.WAITING
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, ROAD + Vector3(9, 0, 0)), StreetDirector.ZONE)
	await frames(3)
	inf.perception.knows(p.global_position)
	check(await wait_until(func(): return dir.now == StreetDirector.Now.MET, 4.0), "somebody after him is an encounter")
	check(dir.due >= 40.0, "the clock starts anew from there, whoever it was (%.0f s)" % dir.due)
	pop.kill_all()
	check(await wait_until(func(): return dir.now == StreetDirector.Now.RESTING, 5.0), "three seconds after the last of them it is quiet")
	await seconds(0.6)
	check(dir.rest >= 25.0 and dir.rest <= 45.0, "for 30 to 45 s (%.0f s to go)" % dir.rest)
	check(pop.keep_off == StreetDirector.REST_RADIUS and Perception.at_rest < 1.0, "no zone sends anybody near meanwhile, and nobody notices him so easily")
	var got := []
	dir.happened.connect(func(what, n): got.append([what, n]))
	dir.due = 0.0
	dir.rest = 2.0
	await seconds(1.0)
	check(pop.alive_total == 0, "nothing is brought during the quiet, due or not")
	check(await wait_until(func(): return dir.now == StreetDirector.Now.WAITING, 4.0) and pop.keep_off == 0.0 and Perception.at_rest == 1.0, "then it is as before")
	dir._scene = 0.0
	check(await wait_until(func(): return !got.is_empty(), 25.0), "and what is due happens (%s)" % [got])
	check(dir.due >= 45.0, "the next one in a minute or more (%.0f s)" % dir.due)
	StreetDirector.auto_run = false
	pop.auto_spawn = false
	await seconds(0.5)
	Damageable.god_mode = false
	check(Perception.at_rest == 1.0 and pop.keep_off == 0.0, "switched off it leaves nothing behind")
	pop.kill_all()


func _brute() -> void:
	await _go(LANE, LANE + Vector3(0, 0, -10))
	var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, LANE + Vector3(0, -1, -2.0)))
	inf.settings = load("res://game/characters/infected/variants/brute.tres")
	inf.apply_settings()
	Damageable.god_mode = true
	var struck := [false]
	inf.attack_landed.connect(func(_a, _b): struck[0] = true)
	inf.attack_missed.connect(func(): struck[0] = true)
	await frames(3)
	inf.perception.knows(p.global_position)
	var fresh := inf.damageable.compute(DamageInfo.new(20.0, DamageInfo.Type.BLUNT, p))
	check(await wait_until(func(): return struck[0], 12.0), "the brute strikes")
	await frames(2)
	var spent := inf.damageable.compute(DamageInfo.new(20.0, DamageInfo.Type.BLUNT, p))
	check(inf.is_spent() and spent > fresh * 1.2, "right after its blow it is weak: 20 does %.0f, before %.0f" % [spent, fresh])
	await seconds(0.5)
	check(inf.humanoid.jolt != null and inf.humanoid.jolt._bowed > 0.15, "and bent over")
	check(await wait_until(func(): return !inf.is_spent(), 2.5), "not for long")
	Damageable.god_mode = false
	pop.kill_all()
	var st := p.get_attribute("stamina")
	st.set_attribute(0.0, 30.0)
	var t := 0.0
	while st.value_current < 10.0 and t < 12.0:
		await get_tree().physics_frame
		t += 1.0 / 60.0
	check(t < 6.0, "his breath for two heavy blows is back in %.1f s (it was 7)" % t)
