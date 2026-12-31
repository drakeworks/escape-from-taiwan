extends "res://tools/qa/test_case.gd"
## WP-071 stage 3: the end of Act 1, played through with short lines (StorySequence.fast) from the flags
## the first day leaves: Dr. Lin's doses (lobby note, power, 33F, cold room, payment record), DJ Lulu on
## the 89F radio, the raid and the escape west along Xinyi Road, "End of Act 1".

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	for f in ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
			"a1_kao_pills_done", "a1_rage_done"]:
		mm.set_flag(f, true)
	var director := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	var p := StoryKit.player(get_tree())
	director.evaluate()
	await wait_until(func(): return director.spoken.has("a1_tower.01"), 20.0)
	check(director.stage == "tower" and mm.is_active(&"a1_tower") and director.spoken.has("a1_tower.01"),
		"after the first day: 'Dr. Lin's Doses' starts with her call")

	# 33F in the tower: the cold room and the payment record.
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	var pop := region.get("floor_population") as T101FloorPopulation
	if streamer and pop:
		streamer.load_now(["T:33"])
		await wait_until(func(): return pop.is_ready("T:33"), 90.0)
	var loot := T101FloorLoot.find(get_tree())
	var cold : LootContainer = null
	var record_found := false
	if loot:
		for c in loot.containers_of("T:33"):
			if is_instance_valid(c) and c.get("inventory_name") == "Penglai cold room":
				cold = c
	if streamer and streamer.loaded.has("T:33"):
		record_found = streamer.loaded["T:33"].find_child("PaymentRecord", true, false) != null
	var guaranteed := 0
	if cold:
		for g in cold.get("guaranteed_items"):
			if g == &"suppressant":
				guaranteed += 1
	check(cold != null and guaranteed == 4 and record_found,
		"33F holds Penglai's cold room (4 doses) and the payment record (cold room %s, doses %d, record %s)" % [cold != null, guaranteed, record_found])

	mm.set_flag("t101_note_read", true)
	await wait_until(func(): return director.spoken.has("a1_tower.03"), 20.0)
	T101Access.find(get_tree()).set_power(true)
	await wait_until(func(): return director.spoken.has("a1_tower.04"), 20.0)
	p.set_physics_process(false)
	p.global_position = Vector3(20.0, T101Spec.elevation(33) + 1.0, 8.0)
	await wait_until(func(): return director.spoken.has("a1_tower.06"), 20.0)
	check(mm.get_flag("a1_power", false) and mm.get_flag("a1_33f", false) and _in_order(director.spoken, ["a1_tower.02", "a1_tower.03", "a1_lu.01", "a1_tower.04", "a1_tower.05", "a1_tower.06"]),
		"Dr. Lin talks Zhen through the lobby note, the power and 33F [%s %s %s %s %s floor %d]" % [mm.get_flag("a1_power", false), mm.get_flag("a1_33f", false), director.spoken, director.stage, p.global_position, T101Spec.floor_at_height(p.global_position.y - 1.0)])
	if cold:
		cold.search_finished.emit(cold)
	else:
		mm.set_flag("a1_doses", true)
	director.on_evidence()
	await wait_until(func(): return director.stage == "radio", 30.0)
	check(mm.get_flag("a1_doses", false) and mm.is_completed(&"a1_tower") and _in_order(director.spoken, ["a1_tower.07", "a1_tower.10"]),
		"the doses from the cold room; the payment record (evidence 1); 'Dr. Lin's Doses' completes")

	# The 89F radio.
	await wait_until(func(): return mm.is_active(&"t101_radio"), 10.0)
	mm.complete(&"t101_radio", true)
	await wait_until(func(): return director.stage == "raid_wait", 30.0)
	check(mm.get_flag("a1_radio_done", false) and _in_order(director.spoken, ["a1_radio89.01", "a1_radio89.02", "a1_radio89.05"]),
		"on the 89F radio, DJ Lulu answers")

	# The raid.
	var sh := director.xinyi.safehouse
	p.global_position = sh.flat_point(3.0, 3.0, 0.3)
	p.set_physics_process(true)
	await wait_until(func(): return director.stage == "escape", 30.0)
	var ray := PhysicsRayQueryParameters3D.create(Act1Director.ESCAPE + Vector3(0, 2.0, 0), Act1Director.ESCAPE - Vector3(0, 2.0, 0))
	ray.exclude = [p.get_rid()]
	var hit := p.get_world_3d().direct_space_state.intersect_ray(ray)
	var ground_gap := absf(hit.position.y - Act1Director.ESCAPE.y) if !hit.is_empty() else 99.0
	check(mm.is_active(&"a1_raid") and mm.is_objective_active(&"a1_raid", &"escape") and director.raid_infected.size() == 4
			and is_instance_valid(director.dr_lin) and director.dr_lin.mode == &"Follow"
			and is_instance_valid(director.escape_area) and ground_gap < 0.3
			and _in_order(director.spoken, ["a1_raid.01", "a1_raid.03", "a1_raid.05"]),
		"home with Dr. Lin: Penglai on the loudhailer; she follows Zhen out; the escape point is the MRT entrance on the pavement (ground %.2f m off)" % ground_gap)
	p.global_position = Act1Director.ESCAPE + Vector3(0, 0.6, 0)
	await wait_until(func(): return director.stage == "act1_done", 40.0)
	check(mm.get_flag("a1_done", false) and mm.is_completed(&"a1_raid") and _in_order(director.spoken, ["a1_raid.10", "a1_raid.11"])
			and !is_instance_valid(director.end_card) and !is_instance_valid(director.dr_lin),
		"out of Xinyi South: 'Anywhere they're not.' End of Act 1; Dr. Lin stays with Zhen (Act 2's director has her now) [%s %s %s %s %s %s]" % [director.stage, mm.get_flag("a1_done", false), mm.is_completed(&"a1_raid"), director.spoken.slice(-3), is_instance_valid(director.end_card), director.dr_lin.mode if is_instance_valid(director.dr_lin) else "none"])
	StorySequence.fast = false


func _in_order(spoken: Array, ids: Array) -> bool:
	var i := 0
	for s in spoken:
		if i < ids.size() and s == ids[i]:
			i += 1
	return i == ids.size()
