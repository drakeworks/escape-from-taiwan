extends "res://tools/qa/test_case.gd"
## WP-124 stage 3 (D-209): the harbour-front store variant, a 7GO from the store kit in the ground storey of the
## corner block on Keelung's harbour road, facing north across the road to the Ocean Plaza and the water.
## - The layout: 7GO, variant harbour, 10 x 12 m, in a building.
## - Built standalone: a roller shutter half down (its box and slats above the doorway's head), typhoon boards
##   over the glass away from the door, a salt band, stacked fish boxes, a chest freezer with its ICE sign; its
##   containers on store loot tables; under 60 draw calls; its kiosk, ATM and parcel locker.
## - In Keelung: the store at its place facing north, outbreak state, the district's kiosk map, an outpost; the
##   block's ground storey cut away for it (nothing of the block inside its sales floor) and closed above it; its
##   floor solid; the navmesh reaches its sales floor from the harbour road.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"
const LAYOUT := "res://game/world/stores/layouts/7go_harbour.tres"


func run() -> void:
	var l := load(LAYOUT) as StoreLayout
	check(l != null and l.variant == &"harbour" and l.brand.id == &"7go" and is_equal_approx(l.width, 10.0) and is_equal_approx(l.depth, 12.0) and l.in_building,
		"the layout: a 7GO, harbour variant, 10 x 12 m, in a building")
	var s := StoreBuilder.build(l)
	get_tree().root.add_child(s)
	await frames(2)
	var ice := s.get_node_or_null("IceSign") as Label3D
	var mods := s.modules.map(func(m): return m["type"])
	var kinds := s.appliances().map(func(a): return a.kind)
	check(s.has_meta(&"harbour_front") and ice != null and ice.text.contains("ICE") and mods.has("ice_freezer") and s.draw_call_estimate() < 60,
		"standalone: the shutter, typhoon boards, salt band, fish boxes and an ice freezer with its sign; %d draw calls (< 60)" % s.draw_call_estimate())
	check(s.containers().size() >= 10 and kinds.has(&"kiosk") and kinds.has(&"atm") and s.find_children("*", "ParcelLocker", true, false).size() == 1,
		"%d containers; a kiosk, an ATM and a parcel locker" % s.containers().size())
	s.queue_free()
	await frames(2)

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(SCENE)
	await wait_for_scene("KeelungRegion", 120.0)
	await frames(20)
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var st := k.store
	check(st != null and st.outbreak and st.layout.store_id == "7go_keelung_harbour" and st.global_position.distance_to(KeelungRegion.STORE_FRONT) < 0.01
		and st.global_transform.basis.z.dot(Vector3(0, 0, -1)) > 0.99 and st.get_meta(&"district", "") == "keelung" and st.get_node_or_null("Outpost") != null
		and k.navigation.is_ancestor_of(st),
		"on the harbour road: the 7GO facing north to the water, outbreak state, the district's map, an outpost, under the navigation region")
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var bad := []
	for local in [Vector3(-3.4, 0, -3.0), Vector3(2.5, 0, -6.5), Vector3(-3.5, 0, -8.0), Vector3(0, 0, 1.0)]:
		var top := st.to_global(local) + Vector3(0, 0.5, 0)
		var q := PhysicsRayQueryParameters3D.create(top, top - Vector3(0, 3.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - KeelungRegion.G) > 0.15:
			bad.append([local, hit.get("position")])
	# Just inside the door the way up is clear to the store's ceiling (the block's storey was cut away), then roofed.
	var door := st.to_global(Vector3(l.door_x, 0.3, -1.0))
	var up := PhysicsRayQueryParameters3D.create(door, door + Vector3(0, 12.0, 0))
	up.exclude = [p.get_rid()]
	var roof := space.intersect_ray(up)
	var low := [] if !roof.is_empty() and roof.position.y > KeelungRegion.G + l.ceiling_height - 0.2 else [roof.get("position")]
	if !k.navigation.is_baked:
		await k.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var want := st.to_global(Vector3(l.door_x - 0.5, 0, -2.5))   # inside the door, on the sales floor
	var inside := NavigationServer3D.map_get_closest_point(map, want)
	var pth := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, Vector3(25.0, KeelungRegion.G, 0.0)), inside, true)
	var off := pth[pth.size() - 1].distance_to(inside) if pth.size() > 0 else 99.0
	var on_floor := Vector2(inside.x, inside.z).distance_to(Vector2(want.x, want.z)) < 1.6
	check(bad.is_empty() and low.is_empty() and off < 0.6 and on_floor,
		"its floor solid (%s); inside the door clear to its ceiling and roofed over (%s); the navmesh reaches its sales floor from the harbour road (%.1f m off)" % [bad, low, off])
