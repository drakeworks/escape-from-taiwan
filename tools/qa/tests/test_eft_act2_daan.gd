extends "res://tools/qa/test_case.gd"
## WP-076 stage 1: Act 2 opens, through the tunnels to Daan.
## - Beyond Songshou's flood gates the tubes run on to a roof fall; an emergency door, a corridor and the
##   escape stair climb to Xinyi Anhe's exit 2 in the Anhe lanes. Solid underfoot all the way.
## - The gates are shut bodies the navigation mesh runs under; the mesh reaches beyond them and up the stair.
##   Exit 2's shutter is shut, and the lanes' mesh does not join the stair's until it is up.
## - The winch: without its handle, a hint; with it (the maintenance cabinet holds it), turning it lifts the
##   gates and lets out what was shut in beyond them.
## - The shutter's chain lifts it and joins the meshes.
## - The story: after Act 1, Lulu on the radio, mission a2_daan, Dr. Lin following; it ends at No. 9.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true   # what comes under the gates goes for the player at the winch
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var st := region.find_child("MrtStation", true, false) as MrtStation
	var a := region.anhe
	var p := StoryKit.player(get_tree())
	var space := p.get_world_3d().direct_space_state
	var mm := get_node("/root/MissionManager")

	var bad : Array[String] = []
	var probes := [["beyond the gates", Vector3(-540.0, MrtStation.TRACK_BED, 84.0)], ["the south walkway at the door", Vector3(-552.0, MrtStation.ESC_FLOOR, 86.4)],
		["the corridor", Vector3(-552.0, MrtStation.ESC_FLOOR, 97.0)]]
	var lv := MrtStation.escape_levels()
	for k in lv.size():
		probes.append(["the escape stair's landing %d" % k, Vector3(-552.0, lv[k], 107.3)])
	for f in probes:
		var at : Vector3 = f[1]
		var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.5, 0), at - Vector3(0, 1.0, 0))
		q.exclude = [p.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - at.y) > 0.12:
			bad.append("%s (%s)" % [f[0], "nothing" if hit.is_empty() else "%.2f" % hit.position.y])
	check(bad.is_empty(), "solid underfoot beyond the gates, along the corridor and on every landing up to the pavement: %s" % [bad])
	var gq := PhysicsRayQueryParameters3D.create(Vector3(-512.0, MrtStation.TRACK_BED + 1.5, 84.0), Vector3(-530.0, MrtStation.TRACK_BED + 1.5, 84.0))
	gq.exclude = [p.get_rid()]
	var gh := space.intersect_ray(gq)
	check(st.gates.size() == 2 and !gh.is_empty() and absf(gh.position.x - (MrtStation.WEST_END + 0.6)) < 0.3,
		"the flood gates stand shut across the tubes (hit at %s)" % [gh.get("position")])

	if !st.navigation.is_baked:
		await st.navigation.navigation_ready
	if !a.navigation.is_baked:
		await a.navigation.navigation_ready
	await frames(5)
	var map := p.get_world_3d().navigation_map
	var plat := Vector3(-235.0, MrtStation.PLAT_FLOOR, 75.0)
	var top := Vector3(-552.0, MrtStation.PAVE, 107.6)
	var plaza := Vector3(-552.0, AnheLanes.G, 103.0)
	var off := func(f: Vector3, t: Vector3) -> float:
		var pth := NavigationServer3D.map_get_path(map, f, t, true)
		return pth[pth.size() - 1].distance_to(t) if pth.size() > 0 else 99.0
	var beyond_off : float = off.call(plat, Vector3(-545.0, MrtStation.TRACK_BED, 84.0))
	var top_off : float = off.call(plat, top)
	var shut_off : float = off.call(plaza, top)
	check(beyond_off < 1.5 and top_off < 1.5 and shut_off > 1.5,
		"the navigation mesh runs from the platform under the gates (%.1f m off) and up the escape stair (%.1f); the lanes' mesh stays apart while the shutter is down (%.1f)" % [beyond_off, top_off, shut_off])

	# The winch.
	var winch : Node = null
	for pr in st.props:
		if pr.name == "GateWinch":
			winch = pr
	winch.interact(null)
	await frames(5)
	check(mm.get_flag("mrt_winch_seen", false) and st.gate_amount == 0.0 and !st.cranking, "without its handle the winch does nothing (a hint)")
	var cab : LootContainer = null
	for c in st.containers:
		if c.container_id == "mrt/service_cabinet":
			cab = c
	check(cab != null and cab.guaranteed_items.has(MrtStation.WINCH_HANDLE) and ItemDatabase.get_item(MrtStation.WINCH_HANDLE) != null,
		"the maintenance cabinet holds the crank handle")
	StoryKit.give(get_tree(), MrtStation.WINCH_HANDLE)
	p.global_position = Vector3(MrtStation.WINCH.x - 0.3, MrtStation.TRACK_BED + MrtStation.WALKWAY_H + 1.0, 86.2)
	await frames(20)
	winch.interact(null)
	await wait_until(func(): return mm.get_flag("mrt_gate_open", false), MrtStation.CRANK_TIME + 10.0)
	var released := 0
	for n in st.get_children():
		if n is CharacterBody3D:
			released += 1
	check(mm.get_flag("mrt_gate_open", false) and absf(st.gates[0].position.y - MrtStation.GATE_RISE) < 0.01 and released == MrtStation.GATE_BEYOND.size(),
		"turning the winch lifts the gates (%.2f) and lets out what was shut in beyond them (%d)" % [st.gate_amount, released])

	# Exit 2's shutter, from inside.
	p.global_position = Vector3(-552.0, MrtStation.PAVE + 1.0, 107.5)
	await frames(10)
	a.exit_chain.interact(null)
	await wait_until(func(): return a.exit_shutter.position.y > 2.6, 6.0)
	var open_off : float = off.call(plaza, top)
	check(mm.get_flag("anhe_exit_open", false) and a.exit_link.enabled and open_off < 1.5,
		"the chain lifts exit 2's shutter and joins the lanes to the stair (%.1f m off)" % open_off)

	# The story, from the end of Act 1 (the flags it leaves).
	for f in ["mrt_gate_open", "anhe_exit_open", "mrt_winch_seen", "mrt_gate_cranking", "mrt_gate_beyond"]:
		mm.set_flag(f, false)
	for f in ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
			"a1_kao_pills_done", "a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done"]:
		mm.set_flag(f, true)
	mm.set_flag("mrt_gate_open", true)   # done above
	mm.set_flag("anhe_exit_open", true)
	p.global_position = Vector3(-552.0, AnheLanes.G + 1.0, 100.0)
	await frames(10)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.spoken.has("a2_tunnel.02"), 30.0)
	check(d.stage == "tunnels" and mm.is_active(Act2Director.MISSION_DAAN) and d.dr_lin != null and String(d.dr_lin.get("follow_mode") if "follow_mode" in d.dr_lin else &"Follow") != "",
		"after Act 1: Lulu on the radio, 'Through the Tunnels', Dr. Lin with Zhen (%s)" % [d.spoken])
	await wait_until(func(): return mm.get_flag("a2_handle", false) and d.spoken.has("a2_tunnel.08"), 20.0)
	check(mm.get_flag("a2_handle", false) and d.spoken.has("a2_tunnel.06") and d.spoken.has("a2_tunnel.08"),
		"a gate already open and the shutter up carry the mission on (%s)" % [d.spoken])
	p.global_position = Act2Director.NO9_GATE + Vector3(0, 1.0, 0)
	await wait_until(func(): return mm.get_flag("a2_daan_done", false) and d.stage == "daan", 20.0)
	check(mm.is_completed(Act2Director.MISSION_DAAN) and mm.get_flag("a2_daan_done", false) and d.spoken.has("a2_tunnel.09") and d.dr_lin != null,
		"at No. 9 the mission is done; Dr. Lin waits in its hall (%s)" % [d.stage])
	var lines_ok := true
	for i in range(1, 10):
		if VoiceLibrary.stream("a2_tunnel.%02d" % i) == null:
			lines_ok = false
	check(lines_ok, "the nine lines are voiced")
	Damageable.god_mode = false
	StorySequence.fast = false
