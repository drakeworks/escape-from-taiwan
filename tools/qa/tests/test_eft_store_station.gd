extends "res://tools/qa/test_case.gd"
## WP-152 stage 1 (D-218): the station store variant, a FamiWay from the store kit in the front of MRT Tamsui
## Station at its west end, facing south across the station's plaza.
## - The layout: FamiWay, variant station, 9 x 12 m, in a building.
## - Built standalone: no canopy or awning and no pavement seating or scooter bays; the band on the header; coin
##   lockers, an umbrella stand, the dark train-times screen, the printed notice and the exit sign; its containers;
##   under 60 draw calls; its kiosk, ATM and parcel locker.
## - In Tamsui: the store at its place facing south, outbreak state, the district's kiosk map, an outpost, under
##   the navigation region; the station's body cut away for it (its floor solid, clear up to its ceiling inside
##   the door and roofed over); the navmesh reaches its sales floor from the plaza.

const SCENE := "res://game/world/regions/tamsui/tamsui_region.tscn"
const LAYOUT := "res://game/world/stores/layouts/famiway_station.tres"


func run() -> void:
	var l := load(LAYOUT) as StoreLayout
	check(l != null and l.variant == &"station" and l.brand.id == &"famiway" and is_equal_approx(l.width, 9.0) and is_equal_approx(l.depth, 12.0) and l.in_building and is_equal_approx(l.door_width, 2.4),
		"the layout: a FamiWay, station variant, 9 x 12 m, in a building, a 2.4 m door")
	var s := StoreBuilder.build(l)
	get_tree().root.add_child(s)
	await frames(2)
	var mods : Array = s.modules.map(func(m): return m["type"])
	var labels := ["TrainTimes", "Notice", "ExitSign"].filter(func(n): return s.get_node_or_null(n) is Label3D)
	var notice := s.get_node_or_null("Notice") as Label3D
	var none := ["Awning", "Pylon1", "Blade1", "IceSign"].filter(func(n): return s.get_node_or_null(n) != null)
	var band := s.get_node_or_null("Band") as MeshInstance3D
	# The exit sign stands clear of the brand's sign box (which spans the middle of the front), on the door's side.
	var ex := s.get_node_or_null("ExitSign") as Label3D
	var clear := ex != null and absf(ex.position.x) - 0.8 > minf(l.width * 0.6, 5.2) * 0.5 and signf(ex.position.x) == signf(l.door_x)
	check(s.has_meta(&"station_front") and mods.has("coin_lockers") and mods.has("umbrella_stand") and labels.size() == 3 and notice.text.contains("SUSPENDED")
		and none.is_empty() and band != null and band.position.z < 0.1 and clear and s.draw_call_estimate() < 60,
		"standalone: coin lockers, an umbrella stand, the train-times screen, the notice and the exit sign beside the brand's sign (%s); no canopy or other variant's signs %s; %d draw calls (< 60)" % [labels, none, s.draw_call_estimate()])
	var glyphs := _missing(["TrainTimes", "Notice", "ExitSign"].map(func(n): return s.get_node_or_null(n)))
	check(glyphs.is_empty(), "every character of its signs is in the signage font (missing: %s)" % [glyphs])
	var kinds := s.appliances().map(func(a): return a.kind)
	check(s.containers().size() >= 10 and kinds.has(&"kiosk") and kinds.has(&"atm") and s.find_children("*", "ParcelLocker", true, false).size() == 1,
		"%d containers; a kiosk, an ATM and a parcel locker" % s.containers().size())
	s.queue_free()
	await frames(2)

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(SCENE)
	await wait_for_scene("TamsuiRegion", 120.0)
	await frames(20)
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	var st := t.store if t else null
	check(st != null and st.outbreak and st.layout.store_id == "famiway_tamsui_station" and st.global_position.distance_to(TamsuiRegion.STORE_FRONT) < 0.01
		and st.global_transform.basis.z.dot(Vector3(0, 0, 1)) > 0.99 and st.get_meta(&"district", "") == "tamsui" and st.get_node_or_null("Outpost") != null
		and t.navigation.is_ancestor_of(st),
		"at MRT Tamsui Station: the FamiWay facing south across the plaza, outbreak state, the district's map, an outpost, under the navigation region")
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
		if hit.is_empty() or absf(hit.position.y - TamsuiRegion.G) > 0.15:
			bad.append([local, hit.get("position")])
	# Inside the door the way up is clear to the store's ceiling (the station's body was cut away), then roofed.
	var door := st.to_global(Vector3(l.door_x, 0.3, -1.0))
	var up := PhysicsRayQueryParameters3D.create(door, door + Vector3(0, 12.0, 0))
	up.exclude = [p.get_rid()]
	var roof := space.intersect_ray(up)
	var low := [] if !roof.is_empty() and roof.position.y > TamsuiRegion.G + l.ceiling_height - 0.2 else [roof.get("position")]
	if !t.navigation.is_baked:
		await t.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var want := st.to_global(Vector3(l.door_x - 0.5, 0, -2.5))   # inside the door, on the sales floor
	var inside := NavigationServer3D.map_get_closest_point(map, want)
	var from := NavigationServer3D.map_get_closest_point(map, Vector3(141.5, TamsuiRegion.G, -15.0))   # the plaza
	var pth := NavigationServer3D.map_get_path(map, from, inside, true)
	var off := pth[pth.size() - 1].distance_to(inside) if pth.size() > 0 else 99.0
	var on_floor := Vector2(inside.x, inside.z).distance_to(Vector2(want.x, want.z)) < 1.6
	check(bad.is_empty() and low.is_empty() and off < 0.6 and on_floor,
		"its floor solid (%s); inside the door clear to its ceiling and roofed over (%s); the navmesh reaches its sales floor from the plaza (%.1f m off)" % [bad, low, off])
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
