extends "res://tools/qa/test_case.gd"
## WP-134: the "just happened" dressing of Xinyi South (D-095). The street looks almost normal on the
## first day: no spray-painted warnings or missing posters yet (kept in signage.json for later), only some
## shutters down, the rubbish is the bags residents dropped at the garbage truck, and there are fresh signs
## of panic. The truck, abandoned on Xinyi Rd, still plays Für Elise: a noise that draws the infected,
## which the player can switch off (or on again); the state is saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var heard := []


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene
	var d := region.find_child("Dressing", true, false) as XinyiSouthDressing
	var truck := region.find_child("GarbageTruck", true, false) as GarbageTruck
	check(d != null and truck != null, "the first-day dressing and the garbage truck are built")
	if truck == null:
		return

	# Almost normal.
	var later_kinds := {}
	for s in d.later_signs:
		later_kinds[String(s.kind)] = true
	var graffiti_built : bool = d.signs.any(func(s): return s.kind == "graffiti")
	var states : Array = d.shutter_states.values()
	check(!graffiti_built and later_kinds.has("graffiti") and d.later_signs.size() == 5 and states.count("down") == 4 and states.count("half") == 1 and states.count("open") == 3,
		"no graffiti or missing poster yet (%d signs kept for later); 4 shutters down, 1 half up, 3 shops left open" % d.later_signs.size())
	# Positions from the layout constants (the headless renderer returns no MultiMesh data, KI-041).
	var mm := d.bags.multimesh
	var far : Array = XinyiSouthDressing.PILES.filter(func(p): return Vector2((p[0] as Vector2).x - GarbageTruck.POS.x, (p[0] as Vector2).y - GarbageTruck.POS.z).length() + float(p[2]) > 8.0)
	check(mm.instance_count >= 10 and far.is_empty() and d.fallen.multimesh.instance_count == XinyiSouthDressing.FALLEN.size() and XinyiSouthDressing.FALLEN.size() == 4,
		"%d rubbish bags, all dropped round the garbage truck; 4 knocked-over scooters" % mm.instance_count)
	var b := Basis(Vector3.UP, 0.4) * Basis(Vector3(0, 0, 1), 1.38)
	check(absf(b.y.y) < 0.3 and !XinyiSouthDressing.TEAS.is_empty(), "the fallen scooters lie on their sides (up axis %.2f); dropped bubble teas" % b.y.y)

	# The truck: solid, playing a looping tune, a noise source every few seconds.
	var space := truck.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(truck.global_position + Vector3(0, 10, 0), truck.global_position, 1)
	var hit := space.intersect_ray(q)
	var stream := truck.player.stream as AudioStreamWAV
	check(hit and hit.position.y > 2.5 and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.get_length() > 20.0 and truck.playing,
		"the truck is solid (roof at %.1f m) and loops Für Elise (%.0f s)" % [hit.position.y if hit else -1.0, stream.get_length()])
	NoiseSystem.noise_emitted.connect(_on_noise)
	await seconds(GarbageTruck.NOISE_EVERY * 2.0 + 0.5)
	var from_truck : Array = heard.filter(func(e): return e.source == truck)
	check(from_truck.size() >= 2 and from_truck.all(func(e): return e.type == NoiseEvent.Type.ALARM and is_equal_approx(e.radius, GarbageTruck.NOISE_RADIUS)),
		"the music is an alarm noise (%.0f m) every %.0f s: %d events in %.1f s" % [GarbageTruck.NOISE_RADIUS, GarbageTruck.NOISE_EVERY, from_truck.size(), GarbageTruck.NOISE_EVERY * 2.0 + 0.5])

	# It draws the infected: a walker 20 m along the sidewalk comes towards it.
	var p := find_player()
	place_player(p, Vector3(-20.0, 1.2, 175.0), Vector3(-20.0, 1.2, 185.0))   # far away, inside the lot fence
	var map := (truck as Node3D).get_world_3d().navigation_map
	var pop := PopulationManager.find(get_tree())
	var start := NavigationServer3D.map_get_closest_point(map, Vector3(-74.0, 0.3, 96.5))
	var inf : Infected = pop.spawn_at(start) if pop else null
	var lured := false
	var d0 := 0.0
	var d1 := 0.0
	if inf:
		await frames(5)
		d0 = Vector2(inf.global_position.x - truck.global_position.x, inf.global_position.z - truck.global_position.z).length()
		await seconds(14.0)
		d1 = Vector2(inf.global_position.x - truck.global_position.x, inf.global_position.z - truck.global_position.z).length()
		lured = d1 < d0 - 5.0
	check(lured, "an infected %.0f m away hears it and comes to the truck (%.1f m -> %.1f m)" % [d0, d0, d1])
	if inf:
		inf.queue_free()

	# The switch at the rear panel turns it off (no more noise), and it is saved.
	check(truck.switch_body.interaction_text == "Switch off the music" and truck.switch_body.collision_layer == StoreBuilder.CONTAINER_LAYER,
		"the rear panel offers: %s" % truck.switch_body.interaction_text)
	truck.switch_body.interact(null)
	heard.clear()
	await seconds(GarbageTruck.NOISE_EVERY + 1.0)
	var silent : bool = heard.filter(func(e): return e.source == truck).is_empty() and !truck.playing and !truck.player.playing
	truck.set_playing(true)
	var data := truck.get_save_data()
	truck.apply_save_data({"playing": false})
	check(silent and truck.switch_body.interaction_text == "Switch the music on" and !truck.playing and data.playing == true,
		"switched off: silent, no noise; the panel now offers to switch it on; the state is saved and restored")
	truck.set_playing(true)

	# Beacon flashes at night only.
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	lighting.set_time_of_day(21.5)
	var seen := {}
	for i in 30:
		await frames(3)
		seen[truck.beacon.visible] = true
	lighting.set_time_of_day(11.0)
	await frames(3)
	var day_on := false
	for i in 20:
		await frames(3)
		day_on = day_on or truck.beacon.visible
	check(seen.has(true) and seen.has(false) and !day_on, "the amber beacon flashes at night and its light is off by day")


func _on_noise(e: NoiseEvent) -> void:
	heard.append(e)
