extends "res://tools/qa/test_case.gd"
## WP-124 stage 1 (D-207): the night-market store variant, a 7GO from the store kit on Linjiang night market's
## south row (where the bare mini-mart room was).
## - The layout: 7GO, variant night_market, 7.5 m wide and 11 m deep.
## - Built standalone: no canopy or awning; the sign under the arcade ceiling (3.6 m); four lit blade-sign faces,
##   banners on the glass, red lanterns; its containers on store loot tables; under 60 draw calls; and it still
##   has its kiosk, ATM and parcel locker.
## - In Taipei: the market's store stands centred on its plot, front on the arcade facing the street, outbreak
##   state, the district's kiosk map, claimable as an outpost; its floor is solid and the navmesh reaches into it
##   from the street; the plot's sign names the 7GO.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const LAYOUT := "res://game/world/stores/layouts/7go_night_market.tres"
const G := NightMarket.G


## Quads named [param n] (Godot renames the second and later ones, "@Blade@2", so match on the name's text).
func _named(s: Node, n: String) -> Array:
	return s.find_children("*", "MeshInstance3D", true, false).filter(func(m): return String(m.name).contains(n))


func run() -> void:
	var l := load(LAYOUT) as StoreLayout
	check(l != null and l.variant == &"night_market" and l.brand.id == &"7go" and is_equal_approx(l.width, 7.5) and is_equal_approx(l.depth, 11.0),
		"the layout: a 7GO, night-market variant, 7.5 x 11 m")

	var s := StoreBuilder.build(l)
	get_tree().root.add_child(s)
	await frames(2)
	var sign := s.get_node("SignFace") as MeshInstance3D
	var blades := _named(s, "Blade").size()
	var banners := _named(s, "Banner").size()
	var tables_ok := s.containers().all(func(c): return c.loot_table.resource_path.get_file().begins_with("store_"))
	var kinds := s.appliances().map(func(a): return a.kind)
	var locker := s.find_children("*", "ParcelLocker", true, false).size()
	check(s.get_node_or_null("Awning") == null and s.has_meta(&"night_market_front") and sign.position.y + 0.25 < NightMarket.GF - G
		and blades == 4 and banners >= 1 and s.draw_call_estimate() < 60,
		"standalone: no canopy or awning, the sign below the arcade ceiling (top %.2f m), 4 blade faces, %d banners, %d draw calls (< 60)" % [sign.position.y + 0.25, banners, s.draw_call_estimate()])
	check(s.containers().size() >= 10 and tables_ok and kinds.has(&"kiosk") and kinds.has(&"atm") and locker == 1,
		"%d containers on store loot tables; a kiosk, an ATM and a parcel locker" % s.containers().size())
	s.queue_free()
	await frames(2)

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var nm := get_tree().current_scene.find_children("*", "NightMarket", true, false)[0] as NightMarket
	var st := nm.store
	var facing := st.global_transform.basis.z
	check(st != null and st.outbreak and st.layout.store_id == "7go_linjiang" and absf(st.global_position.x - (-638.0)) < 0.01
		and absf(st.global_position.z - (-2.5)) < 0.01 and facing.dot(Vector3(0, 0, -1)) > 0.99 and st.get_meta(&"district", "") == "night_market"
		and st.get_node_or_null("Outpost") != null,
		"in the market: the 7GO centred on its plot, front on the arcade, facing the street; outbreak state; the district's map; an outpost to claim")
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var bad := []
	for f in [Vector3(-638.0, 3.0, 1.0), Vector3(-636.0, 3.0, 4.0), Vector3(-639.0, 3.0, -3.5)]:
		var q := PhysicsRayQueryParameters3D.create(f, f - Vector3(0, 6.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - G) > 0.12:
			bad.append(f)
	if !nm.navigation.is_baked:
		await nm.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var inside := NavigationServer3D.map_get_closest_point(map, Vector3(-637.0, G, 2.0))   # the sales floor, between the aisles
	var pth := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, Vector3(-638.0, G, -10.0)), inside, true)
	var off := pth[pth.size() - 1].distance_to(inside) if pth.size() > 0 else 99.0
	var length := 0.0
	for i in range(1, pth.size()):
		length += pth[i - 1].distance_to(pth[i])
	off = maxf(off, Vector2(inside.x + 637.0, inside.z - 2.0).length() - 1.5)   # the nearest walkable point is on the floor
	off = off if length < 25.0 else 99.0                                            # and the way in is the front door
	var sign_ok := nm.street.used.has("market:mart")   # its board on the front (WP-208), painted from market_signage.json
	check(bad.is_empty() and off < 1.5 and sign_ok,
		"the store's floor is solid (%s), the navmesh reaches into it from the street (%.1f m off), the hanging sign names the 7GO" % [bad, off])
