extends "res://tools/qa/test_case.gd"
## WP-032: the Xinyi South district in the Taipei region (layout: game/world/regions/taipei/xinyi_south/PLAN.md).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SHOWCASE := "res://taipei101/scenes/taipei101.tscn"
const RESERVED := Rect2(-112, 95, 104, 97)
const G := XinyiSouthBuilder.GROUND


## Walks the player to [param target] (horizontal); returns the remaining distance.
func _walk_to(p: CharacterBody3D, target: Vector3, timeout := -1.0) -> float:
	var flat_t := Vector3(target.x, p.global_position.y, target.z)
	if timeout < 0.0: # walking speed is ~3.8 m/s
		timeout = Vector2(target.x - p.global_position.x, target.z - p.global_position.z).length() / 3.0 + 3.0
	p.look_at(flat_t, Vector3.UP)
	press("forward")
	var t := 0.0
	var last := p.global_position
	var stuck := 0.0
	while t < timeout:
		await get_tree().physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		var d := Vector2(target.x - p.global_position.x, target.z - p.global_position.z).length()
		if d < 0.8:
			break
		# Re-aim (small drift) and detect being stuck.
		p.look_at(Vector3(target.x, p.global_position.y, target.z), Vector3.UP)
		if p.global_position.distance_to(last) < 0.002:
			stuck += 1.0 / Engine.physics_ticks_per_second
			if stuck > 1.0:
				break
		else:
			stuck = 0.0
		last = p.global_position
	release("forward")
	await frames(3)
	return Vector2(target.x - p.global_position.x, target.z - p.global_position.z).length()


func _ray_clear(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, exclude: Array[RID]) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.exclude = exclude
	return space.intersect_ray(q).is_empty()


## True if the first thing hit is a COGITO door and the ray is clear beyond it.
func _only_door(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, exclude: Array[RID]) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.exclude = exclude
	var hit := space.intersect_ray(q)
	if hit.is_empty() or !hit.collider.has_method("open_door"):
		return false
	var more : Array[RID] = exclude.duplicate()
	more.append(hit.collider.get_rid())
	return _ray_clear(space, a, b, more)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 60.0) as TaipeiRegion
	await frames(20)
	var xs := region.get_node_or_null("XinyiSouth") as XinyiSouth
	check(xs != null and xs.builder != null, "Xinyi South district loads with the region")
	if xs == null:
		return

	# No generic building inside the district.
	var nb := region.find_children("Neighbours", "", true, false)[0] as T101NeighboursBuilder
	var overlap := 0
	for s in nb.generic_solids:
		var c : Vector3 = s[0]
		var sz : Vector3 = s[1]
		if Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z).intersects(RESERVED):
			overlap += 1
	check(overlap == 0, "no generic building overlaps the district (%d)" % overlap)

	# Navmesh covers the lanes, the alley, the arcade and the parking lot.
	await wait_until(func(): return xs.navigation.is_baked, 30.0)
	check(xs.navigation.is_baked, "district navmesh baked")
	var map := xs.navigation.get_navigation_map()
	await frames(5)
	var missing := []
	for pt in [Vector3(-40, G, 110), Vector3(-40, G, 182), Vector3(-100, G, 150), Vector3(-20, G, 150),
			Vector3(-80.5, G, 120), Vector3(-95, G, 100.8), Vector3(-25, G, 125)]:
		var cp := NavigationServer3D.map_get_closest_point(map, pt)
		if Vector2(cp.x - pt.x, cp.z - pt.z).length() > 0.6 or absf(cp.y - pt.y) > 0.4:
			missing.append(pt)
	check(missing.is_empty(), "navmesh covers lanes, alley, arcade and lot (missing %s)" % [missing])
	var path := NavigationServer3D.map_get_path(map, Vector3(-100, G, 150), Vector3(-80.5, G, 101), true)
	check(path.size() > 1 and path[path.size() - 1].distance_to(Vector3(-80.5, G, 101)) < 1.0, "navmesh path from Lane B through Alley C to the arcade")

	# Walk the main route.
	var p := find_player() as CharacterBody3D
	place_player(p, Vector3(-40, G + 1.0, 150), Vector3(-40, G + 1.0, 100))
	await wait_until(func(): return p.is_on_floor(), 2.0)
	var route := [Vector3(-40, 0, 104), Vector3(-40, 0, 97.3), Vector3(-40, 0, 100.8), Vector3(-60, 0, 100.8), Vector3(-80.5, 0, 100.8),
		Vector3(-80.5, 0, 146.0), Vector3(-80.5, 0, 150.0), Vector3(-100, 0, 150), Vector3(-20, 0, 150),
		Vector3(-38, 0, 150), Vector3(-38, 0, 160), Vector3(-34.9, 0, 160)]
	var ok := true
	var where := ""
	for wp in route:
		var left := await _walk_to(p, wp)
		if left > 1.0 or p.global_position.y < G - 0.2:
			ok = false
			where = "stopped %.1f m short of %s at %s" % [left, wp, p.global_position]
			break
	check(ok, "player walks the main route without getting stuck or falling %s" % where)

	# Door openings: a ray at waist height through each door centre passes; 2 m to the side it hits wall.
	var space := region.get_world_3d().direct_space_state
	var bad := []
	for key in xs.builder.door_points:
		var parts := String(key).split(":")
		var b : Dictionary = XinyiSouthBuilder.BUILDINGS[parts[0]]
		var d : Dictionary = b.doors[int(parts[1])]
		var inward := {"n": Vector3(0, 0, 1), "s": Vector3(0, 0, -1), "w": Vector3(1, 0, 0), "e": Vector3(-1, 0, 0)}[d.side] as Vector3
		var side_dir := Vector3(-inward.z, 0, inward.x)
		var dp : Vector3 = xs.builder.door_points[key] + Vector3(0, 1.1, 0)
		# An opening counts as passable when nothing blocks it, or only an openable door does (the apartment's
		# street gate, WP-034a).
		var through := _ray_clear(space, dp, dp + inward * 1.5, [p.get_rid()]) or _only_door(space, dp, dp + inward * 1.5, [p.get_rid()])
		var wall_dp : Vector3 = dp + side_dir * (float(d.w) * 0.5 + 1.0)
		var walled := !_ray_clear(space, wall_dp, wall_dp + inward * 1.5, [p.get_rid()])
		if !(through and walled):
			bad.append("%s (open %s, wall %s)" % [key, through, walled])
	check(bad.is_empty(), "every door opening is passable and set in a wall %s" % [bad])

	# Safehouse roof: Taipei 101 in view.
	var sh : Dictionary = XinyiSouthBuilder.BUILDINGS["safehouse"]
	var roof_y : float = G + sh.storeys * sh.storey_h + 0.3
	var eye := Vector3((sh.rect as Rect2).get_center().x, roof_y + 1.7, (sh.rect as Rect2).get_center().y)
	var q := PhysicsRayQueryParameters3D.create(eye, Vector3(0, 300, 0))
	var hit := space.intersect_ray(q)
	check(!hit.is_empty() and Vector2(hit.position.x, hit.position.z).length() < 40.0, "Taipei 101 visible from the safehouse roof (first hit %s)" % [hit.get("position")])

	# Story boundary on Xinyi Rd (west end).
	check(region.story_boundary != null, "story boundary present in story mode")
	place_player(p, Vector3(-186, 1.0, 75), Vector3(-230, 1.0, 75))
	await wait_until(func(): return p.is_on_floor(), 2.0)
	await _walk_to(p, Vector3(-230, 0, 75), 4.0)
	check(p.global_position.x > -193.5, "story boundary stops the player at the west end of Xinyi Rd (x %.1f)" % p.global_position.x)

	# Free roam: no boundary.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var old_id := region.get_instance_id()   # a lambda must not capture a node that gets freed
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return !is_instance_id_valid(old_id) and get_tree().current_scene is TaipeiRegion, 60.0)
	region = get_tree().current_scene as TaipeiRegion
	await frames(20)
	check(region.story_boundary == null, "free roam has no story boundary")
	p = find_player() as CharacterBody3D
	place_player(p, Vector3(-186, 1.0, 75), Vector3(-230, 1.0, 75))
	await wait_until(func(): return p.is_on_floor(), 2.0)
	await _walk_to(p, Vector3(-230, 0, 75), 4.0)
	check(p.global_position.x < -195.0, "free roam walks past the story boundary (x %.1f)" % p.global_position.x)
	GameMode.set_mode(GameMode.Mode.STORY)

	# The showcase keeps its own plain blocks (the game's streets are CityFabric's: test_eft_city_fabric).
	await open_scene(SHOWCASE)
	await frames(10)
	var snb := get_tree().root.find_children("Neighbours", "", true, false)[0] as T101NeighboursBuilder
	check(snb.generic_solids.size() > 200 and get_tree().root.find_children("CityFabric", "", true, false).is_empty() and T101SiteBuilder.inner_key == "concrete",
		"the showcase keeps its generic city (%d buildings) and its plain ground" % snb.generic_solids.size())
