extends "res://tools/qa/test_case.gd"
## WP-152 stage 2 (D-220): the service-area store variant, a FamiWay from the store kit on a car park south of
## Keelung's freeway, reached through a gap in the sound barrier near the arrival.
## - The layout: FamiWay, variant service_area, 10 x 12 m, freestanding.
## - Built standalone: vending machines, the toilet block with its sign, a picnic table; no scooter bays; its
##   containers; under 72 draw calls (twelve of them for its outside, WP-221); its kiosk, ATM and parcel locker.
## - In Keelung: the store at its place facing north, outbreak state, the district's map, an outpost, under the
##   navigation region; the slip road open in the barrier, the green sign; its floor solid and roofed; the navmesh
##   reaches its sales floor from the freeway by the arrival, through the slip road.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"
const LAYOUT := "res://game/world/stores/layouts/famiway_service_area.tres"


func run() -> void:
	var l := load(LAYOUT) as StoreLayout
	check(l != null and l.variant == &"service_area" and l.brand.id == &"famiway" and is_equal_approx(l.width, 10.0) and is_equal_approx(l.depth, 12.0) and !l.in_building and is_equal_approx(l.door_width, 2.4),
		"the layout: a FamiWay, service-area variant, 10 x 12 m, freestanding, a 2.4 m door")
	var s := StoreBuilder.build(l)
	get_tree().root.add_child(s)
	await frames(2)
	var mods : Array = s.modules.map(func(m): return m["type"])
	var wc := s.get_node_or_null("RestroomSign") as Label3D
	var none := ["Pylon1", "Blade1", "IceSign", "ExitSign"].filter(func(n): return s.get_node_or_null(n) != null)
	var bays := s.modules.filter(func(m): return m["type"] == "table").size()
	check(s.has_meta(&"service_area_front") and mods.has("vending_machines") and mods.has("restrooms") and wc != null and wc.text.contains("WC")
		and none.is_empty() and bays >= 1 and s.draw_call_estimate() < 72,
		"standalone: vending machines, the toilet block and its sign, a picnic table; no other variant's signs %s; %d draw calls (< 72)" % [none, s.draw_call_estimate()])
	var glyphs := _missing(["RestroomSign"].map(func(n): return s.get_node_or_null(n)))
	check(glyphs.is_empty(), "every character of its signs is in the signage font (missing: %s)" % [glyphs])
	var kinds := s.appliances().map(func(a): return a.kind)
	check(s.containers().size() >= 10 and kinds.has(&"kiosk") and kinds.has(&"atm") and s.find_children("*", "ParcelLocker", true, false).size() == 1,
		"%d containers; a kiosk, an ATM and a parcel locker" % s.containers().size())
	s.queue_free()
	await frames(2)

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(SCENE)
	await wait_for_scene("KeelungRegion", 120.0)
	await frames(20)
	var t := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var st := t.service_store if t else null
	var sign := t.find_child("ServiceAreaSign", true, false) as Label3D if t else null
	check(st != null and st.outbreak and st.layout.store_id == "famiway_keelung_service_area" and st.global_position.distance_to(KeelungRegion.SERVICE_FRONT) < 0.01
		and st.global_transform.basis.z.dot(Vector3(0, 0, -1)) > 0.99 and st.get_meta(&"district", "") == "keelung" and st.get_node_or_null("Outpost") != null
		and t.navigation.is_ancestor_of(st) and sign != null and sign.text.contains("SERVICE AREA") and _missing([sign]).is_empty(),
		"at the service area: the FamiWay facing north across its car park, outbreak state, the district's map, an outpost, under the navigation region; the green sign")
	if st == null:
		return
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var bad := []
	for local in [Vector3(-2.0, 0, -3.0), Vector3(2.0, 0, -6.5), Vector3(-3.0, 0, -8.0), Vector3(0, 0, 1.0)]:
		var top := st.to_global(local) + Vector3(0, 0.5, 0)
		var q := PhysicsRayQueryParameters3D.create(top, top - Vector3(0, 3.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - KeelungRegion.G) > 0.15:
			bad.append([local, hit.get("position")])
	# Inside the door the way up is clear to the store's ceiling, then roofed.
	var door := st.to_global(Vector3(l.door_x, 0.3, -1.0))
	var up := PhysicsRayQueryParameters3D.create(door, door + Vector3(0, 12.0, 0))
	up.exclude = [p.get_rid()]
	var roof := space.intersect_ray(up)
	var low := [] if !roof.is_empty() and roof.position.y > KeelungRegion.G + l.ceiling_height - 0.2 else [roof.get("position")]
	if !t.navigation.is_baked:
		await t.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var want := st.to_global(Vector3(l.door_x - 0.5, 0, -2.5))   # inside the door, on the sales floor
	var inside := NavigationServer3D.map_get_closest_point(map, want)
	var from := NavigationServer3D.map_get_closest_point(map, Vector3(-530.0, KeelungRegion.G, 4.0))   # the freeway by the arrival
	var pth := NavigationServer3D.map_get_path(map, from, inside, true)
	var off := pth[pth.size() - 1].distance_to(inside) if pth.size() > 0 else 99.0
	var on_floor := Vector2(inside.x, inside.z).distance_to(Vector2(want.x, want.z)) < 1.6
	check(bad.is_empty() and low.is_empty() and off < 0.6 and on_floor,
		"its floor solid (%s); inside the door clear to its ceiling and roofed over (%s); the navmesh reaches its sales floor from the freeway through the slip road (%.1f m off)" % [bad, low, off])
	GameMode.set_mode(GameMode.Mode.STORY)


## Characters of [param labels] the labels' own font cannot draw.
func _missing(labels: Array) -> Array:
	var out := []
	for l in labels:
		if l == null:
			continue
		for ch in (l as Label3D).text:
			if ch != " " and ch != "\n" and !(l as Label3D).font.has_char(ch.unicode_at(0)) and !out.has(ch):
				out.append(ch)
	return out
