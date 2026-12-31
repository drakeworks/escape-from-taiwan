extends "res://tools/qa/test_case.gd"
## WP-092 stage 1: ambience and spaces (AmbienceDirector, the buses, the beds; D-175).
## - The buses: Ambience and World send to SFX (the SFX slider sets them), AmbienceMuffled to Ambience through a
##   low-pass, World carries a reverb; the nine beds load as looping Ogg Vorbis of 24 s.
## - What each place sounds like (evaluate): Taipei's street by day is the city bed outdoors, at night with the
##   insects; a store is the interior bed with the city muffled outside, an interior space; the MRT below the street
##   is the tunnel bed and space, nothing heard from outside; Xinyi General and the Nangang lab indoors have their
##   own beds; the night market's street its own; New Taipei the city, Tamsui and Keelung the harbour, Songshan the
##   airport.
## - Live: on the street the city bed plays at its level; stepping into the store cross-fades to the room, the city
##   keeps on muffled and the World bus's reverb turns to a room's; back on a menu everything fades out.

var ad : Node


func _bus(name: String) -> int:
	return AudioServer.get_bus_index(name)


func _reverb() -> AudioEffectReverb:
	var i := _bus("World")
	for k in AudioServer.get_bus_effect_count(i):
		if AudioServer.get_bus_effect(i, k) is AudioEffectReverb:
			return AudioServer.get_bus_effect(i, k)
	return null


func _region(id: StringName) -> Node:
	var def : RegionDefinition = get_node("/root/RegionManager").get_definition(id)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(def.scene_path)
	await wait_until(func(): return _scene_id() != before and get_tree().current_scene != null and get_tree().current_scene.scene_file_path == def.scene_path and find_player() != null, 120.0)
	await frames(20)
	return get_tree().current_scene


func _markers_of(site_class: String) -> Array:
	var out := []
	for m in get_tree().get_nodes_in_group(&"objective_marker"):
		var n : Node = m
		while n:
			if AmbienceDirector._site_class(n) == site_class:
				out.append(m.marker_position() if m.has_method("marker_position") else (m as Node3D).global_position)
				break
			n = n.get_parent()
	return out


func _set_hour(h: float) -> void:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(h)


func run() -> void:
	ad = get_node("/root/AmbienceDirector")
	# Buses and beds.
	var muffle := AudioServer.get_bus_effect(_bus("AmbienceMuffled"), 0) if _bus("AmbienceMuffled") >= 0 and AudioServer.get_bus_effect_count(_bus("AmbienceMuffled")) > 0 else null
	check(_bus("Ambience") > 0 and AudioServer.get_bus_send(_bus("Ambience")) == &"SFX" and AudioServer.get_bus_send(_bus("World")) == &"SFX"
			and AudioServer.get_bus_send(_bus("AmbienceMuffled")) == &"Ambience" and muffle is AudioEffectLowPassFilter and (muffle as AudioEffectLowPassFilter).cutoff_hz < 1500.0 and _reverb() != null,
		"buses: Ambience and World send to SFX, AmbienceMuffled to Ambience through a low-pass, World has a reverb")
	var beds := [&"city", &"night", &"harbour", &"airport", &"market", &"tunnel", &"interior", &"hospital", &"lab"]
	var bad := beds.filter(func(b):
		var s := ad.stream(b) as AudioStreamOggVorbis
		return s == null or !s.loop or absf(s.get_length() - 24.0) > 0.2)
	check(bad.is_empty(), "the nine beds load as looping Ogg Vorbis of 24 s (bad %s)" % [bad])

	# Taipei.
	GameMode.set_mode(GameMode.Mode.STORY)
	var root := await _region(&"taipei")
	var p := find_player()
	await wait_until(func(): return root.find_children("*", "NavigationAutoBaker", true, false).all(func(b): return b.is_baked), 60.0)
	_set_hour(10.0)
	var street := Vector3(-40.0, 1.6, 150.0)
	var e : Dictionary = ad.evaluate(street, root)
	check(e.region == &"taipei" and e.bed == &"city" and !e.indoors and e.space == &"outdoor" and !e.night and e.outside == &"",
		"Taipei's Lane A by day: %s" % [e])
	_set_hour(22.0)
	var en : Dictionary = ad.evaluate(street, root)
	_set_hour(10.0)
	check(en.bed == &"city" and en.night, "at 22:00 the insects join the city (%s)" % [en.night])
	var store : Node3D = root.find_children("*", "StoreInstance", true, false)[0]
	var inside : Vector3 = store.to_world_floor(Vector2(0.0, -store.layout.depth * 0.5), 1.6)   # the shop floor's middle
	var es : Dictionary = ad.evaluate(inside, root)
	check(es.bed == &"interior" and es.indoors and es.outside == &"city" and es.space == &"interior", "inside %s: %s" % [store.name, es])
	var mrt := _markers_of("MrtStation").filter(func(v): return v.y < -3.0)
	var em : Dictionary = ad.evaluate(mrt[0] + Vector3(0, 0.5, 0), root) if !mrt.is_empty() else {}
	check(!mrt.is_empty() and em.bed == &"tunnel" and em.space == &"tunnel" and em.outside == &"" and em.site == "MrtStation", "the MRT below the street: %s" % [em])
	var found := {}
	for pair in [["XinyiHospital", &"hospital"], ["NangangLab", &"lab"]]:
		for v in _markers_of(pair[0]):
			var ev : Dictionary = ad.evaluate(v + Vector3(0, 0.5, 0), root)
			if ev.bed == pair[1]:
				found[pair[0]] = ev
				break
	var market := root.find_children("*", "NavigationAutoBaker", true, false).filter(func(b): return AmbienceDirector._site_class(b.get_parent()) == "NightMarket")
	if !market.is_empty():
		var mb : AABB = market[0].global_transform * market[0].bake_bounds
		var mid := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, mb.get_center() * Vector3(1, 0, 1) + Vector3(0, 1.0, 0))
		var ek : Dictionary = ad.evaluate(mid + Vector3(0, 1.4, 0), root)
		if ek.bed == &"market":
			found["NightMarket"] = ek
	check(found.size() == 3 and found.XinyiHospital.indoors and found.NangangLab.indoors and !found.NightMarket.indoors,
		"site beds: Xinyi General and the lab indoors, the night market's street (%s)" % [found.keys()])

	# Live, in Taipei: street, then the store, World reverb, then a menu.
	place_player(p, street, street + Vector3(0, 0, -10))
	await seconds(3.5)
	var on_street : bool = ad.bed == &"city" and absf(ad.level("bed") - AmbienceDirector.BED_DB) < 0.5 and ad.playing_stream("bed") == ad.stream(&"city") and ad.level("outside") <= AmbienceDirector.SILENT_DB + 0.5
	var rv := _reverb()
	var wet_out := rv.wet
	place_player(p, inside - Vector3(0, 0.6, 0), store.to_world_floor(Vector2(0.0, -store.layout.depth), 1.0))
	await seconds(3.5)
	var in_store : bool = ad.bed == &"interior" and ad.playing_stream("bed") == ad.stream(&"interior") and absf(ad.level("bed") - AmbienceDirector.BED_DB) < 0.5 and absf(ad.level("outside") - AmbienceDirector.OUTSIDE_DB) < 0.5
	check(on_street and in_store and is_equal_approx(wet_out, AmbienceDirector.SPACES[&"outdoor"][2]) and is_equal_approx(rv.wet, AmbienceDirector.SPACES[&"interior"][2]),
		"live: the city bed on the street (reverb wet %.2f); in the store the room at %.1f dB, the city muffled at %.1f dB, reverb wet %.2f"
			% [wet_out, ad.level("bed"), ad.level("outside"), rv.wet])

	# The other regions.
	var want := {&"new_taipei": &"city", &"tamsui": &"harbour", &"keelung": &"harbour", &"songshan": &"airport"}
	var got := {}
	for id in want:
		var r := await _region(id)
		var c : Node3D = r.get("connectors")[0]
		got[id] = ad.evaluate(c.global_position + Vector3(0, 1.6, 0), r).bed
	check(want.keys().all(func(k): return got[k] == want[k]), "the regions' beds at their arrivals: %s" % [got])

	await open_scene("res://demo/demo_main_menu.tscn")
	await seconds(3.5)
	check(ad.bed == &"" and ad.level("bed") <= AmbienceDirector.SILENT_DB + 0.5 and ad.level("night") <= AmbienceDirector.SILENT_DB + 0.5,
		"on a menu the ambience has faded out")
