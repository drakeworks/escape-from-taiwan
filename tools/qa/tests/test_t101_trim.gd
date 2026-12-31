extends "res://tools/qa/test_case.gd"
## WP-138: the game's Taipei 101 keeps only its story storeys. In the Taipei region (story mode, after the
## outbreak) the floor streamer never builds a sealed storey, the lifts stop only on kept storeys (banks left
## with a single stop are out of service: no cab, no landing doors), the parking ends at B3 behind a closed
## ramp, and nobody strolls round the lobby, the mall or the observatory any more.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_t101_trim_%d" % OS.get_process_id()


func _walkers_in(key: String, streamer: T101FloorStreamer) -> int:
	var root : Node = streamer.loaded.get(key)
	return root.find_children("*", "T101Walkers", true, false).size() if root else -1


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	check(T101Spec.playable_only and !T101Walkers.enabled and streamer != null,
		"Taipei region: only the story storeys are playable and the ambient people are off")

	# Floors.
	var kept := T101Spec.PLAYABLE_FLOORS.all(func(f): return T101Spec.is_playable(f))
	var sealed := [-5, -4, 6, 20, 32, 34, 36, 59, 85, 87, 90, 92, 100].all(func(f): return !T101Spec.is_playable(f))
	check(kept and sealed, "kept: B3-B1, 1F-5F, 33F, 35F, 88F-89F, 91F, 101F, the roof; sealed: the rest")

	# Lifts.
	var stops := func(id: String) -> Array: return T101LiftPlan.shaft(id).get("stops", [])
	var out_of_service := ["M1", "M4", "H1", "H4", "S2", "R1"].all(func(id): return T101Elevators.get_lift(id) == null and (stops.call(id) as Array).is_empty())
	var serving := T101Elevators.get_lift("L1") != null and T101Elevators.get_lift("S1") != null and T101Elevators.get_lift("O1") != null and T101Elevators.get_lift("U1") != null
	check(stops.call("L1") == [1, 33] and stops.call("S1") == [1, 35] and stops.call("O1") == [5, 89] and stops.call("U1") == [89, 91, 101]
			and (stops.call("P1") as Array).min() == -3 and out_of_service and serving,
		"lifts: low zone 1F-33F, shuttle 1F-35F, observatory 5F-89F, upper 89F-91F-101F, mall B3-5F; the mid, high, 59F shuttle and restaurant banks are out of service (L1 %s, S1 %s, O1 %s, U1 %s, P1 %s, out %s, serving %s)" % [stops.call("L1"), stops.call("S1"), stops.call("O1"), stops.call("U1"), stops.call("P1"), out_of_service, serving])

	# Streaming: a sealed storey is never built, even when asked for.
	p.set_physics_process(false)
	p.global_position = Vector3(20.0, T101Spec.elevation(20) + 1.0, 20.0)
	await frames(2)
	var want := streamer.desired_keys()
	streamer.load_now(["T:20", "T:60", "K:-4"])
	await frames(2)
	check(!want.has("T:20") and !want.has("T:19") and !want.has("T:21") and !streamer.is_loaded("T:20") and !streamer.is_loaded("T:60") and !streamer.is_loaded("K:-4"),
		"a sealed storey is never built: not when the player is at its height, not when asked for (wanted %s)" % [want])

	# Lobby landings: no doors for the banks that are out of service.
	streamer.load_now(["T:1", "P:1", "T:89", "K:-3"])
	await frames(3)
	var lobby : Node = streamer.loaded.get("T:1")
	var landings := lobby.find_children("Landing_*", "T101Landing", true, false).map(func(l): return String(l.name)) if lobby else []
	check(landings.any(func(n): return n.begins_with("Landing_L1_")) and landings.any(func(n): return n.begins_with("Landing_S1_"))
			and !landings.any(func(n): return n.begins_with("Landing_S2_") or n.begins_with("Landing_R1_")),
		"the lobby has landings for the low zone and the 35F shuttle, none for the 59F shuttle or the restaurant lift (%d landings)" % landings.size())

	# No ambient people inside.
	var w := [_walkers_in("T:1", streamer), _walkers_in("P:1", streamer), _walkers_in("T:89", streamer)]
	check(w == [0, 0, 0], "no ambient people in the lobby, the mall or the 89F observatory (%s)" % [w])

	# B3: the down ramp is closed and the slab is whole over its lane.
	var b3 : Node = streamer.loaded.get("K:-3")
	var closed := false
	if b3:
		for l in b3.find_children("*", "Label3D", true, false):
			if "CLOSED" in (l as Label3D).text:
				closed = true
	var lane := T101Parking.down_lane(-3)
	var space := p.get_world_3d().direct_space_state
	var y3 := T101Spec.elevation(-3)
	var q := PhysicsRayQueryParameters3D.create(Vector3(lane.get_center().x, y3 + 1.0, lane.get_center().y), Vector3(lane.get_center().x, y3 - 1.0, lane.get_center().y))
	var hit := space.intersect_ray(q)
	check(T101Parking.lowest_level() == -3 and closed and !hit.is_empty() and absf((hit.position as Vector3).y - y3) < 0.2,
		"parking ends at B3: its down ramp is closed off and its slab is whole over the ramp lane")
	p.set_physics_process(true)
	CogitoSceneManager.delete_save_slot(SLOT)
