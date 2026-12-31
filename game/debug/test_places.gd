class_name TestPlaces
## WP-233: the known places of every region ([TaipeiPOIs] and each region's POIS, the same the map knows), for the test menu and the console: go there at once, or by loading
## the region they are in.

## Taipei's own places as the menu shows them: [id in [TaipeiPOIs] or a new one, label] or [id, label, eye point, look, floors to build first].
static func _city() -> Array:
	var st := AnheLanes.STUDIO.get_center()
	var ys : float = AnheLanes.walkup_levels(4)[3]
	return [["safehouse", "Zhen's flat, the balcony"], ["lane_a", "The lane below the flat"], ["xinyi_rd", "Xinyi Road"], ["famiway", "FamiWay on Xinyi Road", Vector3(-50.0, 1.15, 106.0), Vector3(-50.0, 1.15, 116.0), []],
		["clinic", "The clinic on Xinyi Road", Vector3(-82.5, 1.15, 100.0), Vector3(-82.5, 1.15, 110.0), []], ["anhe_lanes", "Anhe: Lane 78"], ["anhe_station", "Anhe: the station's exit 2"],
		["studio", "Anhe: Lulu's studio", Vector3(st.x, ys + 0.95, st.y - 1.0), Vector3(st.x, ys + 0.95, st.y + 4.0), []], ["tunnel", "The MRT tunnel, the maintenance room", Vector3(-343.2, -12.0, 80.5), Vector3(-343.2, -12.0, 70.0), []],
		["night_market", "Linjiang night market, the gate"], ["market_camp", "Linjiang night market, the camp"], ["hospital", "Xinyi General, the entrance"], ["hospital_8f", "Xinyi General, the 8F ward"],
		["lab_gate", "Nangang lab, the main gate"], ["lab_breach", "Nangang lab, the gap in the wall"], ["lab_dock", "Nangang lab, the loading dock"]]


static func _tower() -> Array:
	var y1 := T101Spec.elevation(1)
	var y33 := T101Spec.elevation(33)
	var y88 := T101Spec.elevation(88)
	var gp := T101Access.GENERATOR_POS + Vector3(0, T101Spec.elevation(T101Access.GENERATOR_FLOOR) + 0.95, 0)
	return [["plaza", "The plaza"], ["mall", "The mall"], ["lobby_1", "1F, the lobby", Vector3(20.0, y1 + 0.95, 12.0), Vector3(0.0, y1 + 0.95, 12.0), ["T:1"]], ["generator_b2", "B2, the generator", gp + Vector3(3.0, 0, 3.0), gp, ["K:-2"]],
		["parking_b3", "B3, the car park"], ["penglai_33", "33F, Penglai's offices", Vector3(17.0, y33 + 0.95, -11.0), Vector3(17.0, y33 + 0.95, -20.0), ["T:33"]], ["sky_lobby_35", "35F, the sky lobby"],
		["damper_88", "88F, the damper", Vector3(-12.0, y88 + 0.95, 9.0), Vector3(0.0, y88 + 0.95, 0.0), ["T:88", "T:89"]], ["observatory_89", "89F, the observatory"], ["deck_91", "91F, the open deck"], ["floor_101", "101F"], ["skyline_460", "The roof"]]


## [param rows] filled up from what [TaipeiPOIs] knows.
static func _named(rows: Array) -> Array:
	return rows.map(func(r: Array) -> Dictionary:
		if r.size() > 2:
			return {"id": r[0], "label": r[1], "pos": r[2], "look": r[3], "keys": r[4]}
		var p := TaipeiPOIs.get_poi(r[0])
		return {"id": r[0], "label": r[1], "pos": p.pos, "look": p.look, "keys": p.keys})


static var _all := []


## [[region, its name, [places]], ...]: a place: id, label, pos, look, keys (Taipei 101's floors to build first).
static func regions() -> Array:
	if _all.is_empty():
		_all = [[&"taipei", "Taipei", _named(_city())], [&"taipei", "Taipei 101", _named(_tower())], [&"new_taipei", "New Taipei", _of(YongheTown.POIS + ZhongheIndustrial.POIS + ZhongheSouth.POIS)], [&"tamsui", "Tamsui", _of(TamsuiRegion.POIS)],
			[&"keelung", "Keelung", _of(KeelungRegion.POIS)], [&"songshan", "Songshan Airport", _of(SongshanRegion.POIS)]]
		for r : Array in _all:          # the region's name stands over them already
			for p : Dictionary in r[2]:
				var l := String(p.label)
				for cut in [r[1] + " – ", "Songshan – ", "Zhonghe – ", "Yonghe – "]:
					l = l.trim_prefix(cut)
				p.label = l.left(1).to_upper() + l.substr(1)
	return _all


static func _of(pois: Array) -> Array:
	return pois.map(func(p: Array) -> Dictionary: return {"id": p[0], "label": p[1], "pos": p[2], "look": p[3], "keys": []})


## [region, place], or [] when there is none of that name.
static func find(id: String) -> Array:
	for r : Array in regions():
		for p : Dictionary in r[2]:
			if p.id == id:
				return [r[0], p]
	return []


static func go(tree: SceneTree, id: String) -> String:
	var f := find(id)
	if f.is_empty():
		return "error: no place called '%s'" % id
	var rm := tree.root.get_node_or_null(^"RegionManager")
	var in_world := tree.get_first_node_in_group(&"Player") != null
	if in_world and rm and rm.current_id == f[0]:
		return put(tree, f[1])
	DevTools.pending_place = id
	if in_world and rm and rm.current_id != &"":
		if !rm.travel_to(f[0]):
			DevTools.pending_place = ""
			return "error: no way to " + String(f[0])
	else:                             # from the title (or the prologue's store): a game of its own there
		StoryChapters.own_slots(tree)
		GameMode.set_mode(GameMode.Mode.STORY)
		CogitoSceneManager.start_new_game(rm.get_definition(f[0]).scene_path)
	return "on the way to " + String(f[1].label)


## Zhen at [param place], on what is under it.
static func put(tree: SceneTree, place: Dictionary) -> String:
	var p := tree.get_first_node_in_group(&"Player") as CharacterBody3D
	if p == null:
		return "error: no player"
	for st in tree.get_nodes_in_group(&"t101_streamer"):
		(st as T101FloorStreamer).load_now(place.get("keys", []))
	p.velocity = Vector3.ZERO
	p.global_position = place.pos
	var to : Vector3 = place.get("look", place.pos + Vector3.FORWARD)
	to.y = p.global_position.y
	if to.distance_to(p.global_position) > 0.2:
		p.look_at(to, Vector3.UP)
	return String(place.label)
