extends "res://tools/qa/test_case.gd"
## WP-124 stage 2 (D-208): the suburban store variant, a FamiWay from the store kit standing on Yonghe's parking lot
## (New Taipei), its back to the lot's west wall, facing east down the aisle.
## - The layout: FamiWay, variant suburban, 11 x 12 m, freestanding.
## - Built standalone: a forecourt of five bays (lines and wheel stops), bollards along the glass, a pylon sign
##   with the brand's sign on both faces over 5 m up; its containers on store loot tables; under 72 draw calls (twelve of them for its outside, WP-221);
##   its kiosk, ATM and parcel locker.
## - In New Taipei: the store at its place on the lot facing east, outbreak state, the district's kiosk map, an
##   outpost; clear of the lot's rows of cars; two cars in its bays; its floor solid; the navmesh reaches its
##   sales floor from the lot's aisle; the lot's infected zone no longer reaches into it.

const SCENE := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const LAYOUT := "res://game/world/stores/layouts/famiway_suburban.tres"


func run() -> void:
	var l := load(LAYOUT) as StoreLayout
	check(l != null and l.variant == &"suburban" and l.brand.id == &"famiway" and is_equal_approx(l.width, 11.0) and !l.in_building,
		"the layout: a FamiWay, suburban variant, 11 x 12 m, freestanding")

	var s := StoreBuilder.build(l)
	get_tree().root.add_child(s)
	await frames(2)
	var bays : Rect2 = s.areas.get(&"parking", Rect2())
	var pylons := s.find_children("*", "MeshInstance3D", true, false).filter(func(m): return String(m.name).begins_with("Pylon"))
	var kinds := s.appliances().map(func(a): return a.kind)
	check(s.has_meta(&"suburban_front") and bays.size.x >= 5 * StoreBuilder.BAY_W - 0.01 and bays.position.y > l.front_depth and pylons.size() == 2
		and pylons.all(func(q): return q.position.y > 5.0) and s.draw_call_estimate() < 72,
		"standalone: five bays in front (%s), a pylon sign both ways over 5 m up, %d draw calls (< 72)" % [bays, s.draw_call_estimate()])
	check(s.containers().size() >= 10 and kinds.has(&"kiosk") and kinds.has(&"atm") and s.find_children("*", "ParcelLocker", true, false).size() == 1,
		"%d containers; a kiosk, an ATM and a parcel locker" % s.containers().size())
	s.queue_free()
	await frames(2)

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(SCENE)
	await wait_for_scene("NewTaipeiLanding", 90.0)
	await frames(20)
	var landing := get_tree().get_first_node_in_group(&"new_taipei_landing") as NewTaipeiLanding
	var t := landing.town
	var st := t.store
	var facing := st.global_transform.basis.z
	var inner := YongheTown.LOT.grow(-0.3)
	var back := st.to_global(Vector3(0, 0, -l.depth))
	var corners := [st.to_global(Vector3(-l.width * 0.5, 0, 0)), st.to_global(Vector3(l.width * 0.5, 0, 0)), back]
	var on_lot := corners.all(func(c): return inner.has_point(Vector2(c.x, c.z)))
	var clear_of_rows := absf(st.global_position.z - (-52.0)) < 0.01 and l.width * 0.5 < 52.0 - 39.7 - 0.5
	check(st != null and st.outbreak and st.layout.store_id == "famiway_yonghe_lot" and facing.dot(Vector3(1, 0, 0)) > 0.99 and on_lot and clear_of_rows
		and st.get_meta(&"district", "") == "yonghe" and st.get_node_or_null("Outpost") != null and landing.navigation.is_ancestor_of(st),
		"on the lot: the FamiWay facing east down the aisle, clear of the rows of cars, outbreak state, the district's map, an outpost, under the navigation region")
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var bad := []
	for local in [Vector3(-2.0, 0, -3.0), Vector3(2.5, 0, -6.0), Vector3(0, 0, 2.0)]:
		var f := st.to_global(local) + Vector3(0, 3.0, 0)
		var q := PhysicsRayQueryParameters3D.create(f, f - Vector3(0, 6.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - YongheTown.G) > 0.15:
			bad.append(local)
	var cars := 0
	for local in [Vector3(-2.6, 0, 5.5), Vector3(2.6, 0, 5.5)]:
		var f := st.to_global(local) + Vector3(0, 3.0, 0)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(f, f - Vector3(0, 6.0, 0)))
		if !hit.is_empty() and hit.position.y > YongheTown.G + 0.6:   # (one may be a small lorry: its bed)
			cars += 1
	if !landing.navigation.is_baked:
		await landing.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var inside := NavigationServer3D.map_get_closest_point(map, st.to_global(Vector3(-1.0, 0, -3.5)))
	var pth := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, Vector3(-250.0, YongheTown.G, -52.0)), inside, true)
	var off := pth[pth.size() - 1].distance_to(inside) if pth.size() > 0 else 99.0
	var into_floor := Vector2(inside.x, inside.z).distance_to(Vector2(st.to_global(Vector3(-1.0, 0, -3.5)).x, st.to_global(Vector3(-1.0, 0, -3.5)).z)) < 1.6
	var zone_rect : Rect2 = YongheTown.SPAWN_ZONES.filter(func(z): return z[0] == &"yh_parking")[0][1]
	check(bad.is_empty() and cars == 2 and off < 0.6 and into_floor and zone_rect.position.x > st.global_position.x + l.front_depth,
		"its floor and forecourt solid (%s), two cars in its bays (%d), the navmesh reaches its sales floor from the aisle (%.1f m off), the lot's infected zone starts east of it" % [bad, cars, off])
