extends "res://tools/qa/test_case.gd"
## WP-076 stage 5b: the Nangang lab's story. After Xinyi General: 'The Last Truck'; Lulu's news at the
## studio (a2_lab_lead.01-05); near the compound, "Guards on every door" and Commander Ko on the radio
## (a2_lab.01, a2_lab_ko.01-03), the guards only watching from the road; inside the walls; the props in any
## order (the panel first here: Dr. Lin by phone, .06-.08; then the schedule, .02 and Ko .04; then Victor's
## recording from the laptop, .03-.05); Ko sends every team (.05), the guards follow Zhen past their ground;
## out of the compound: done. Lulu faces Zhen at the studio (StoryKit.face, fixed at 0113).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
	"a1_kao_pills_done", "a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_broadcast",
	"a2_studio_done", "a2_studio_met", "a2_market_lead", "a2_maya_met", "a2_raid_won", "a2_maya_joined", "a2_market_done",
	"a2_hosp_met", "a2_jun_found", "a2_jun_alive", "a2_evidence_2", "a2_evidence_found_said", "a2_hospital_out", "a2_hospital_done"]
const G := NangangLab.G


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var lab := region.lab
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	(get_tree().get_first_node_in_group(&"act1_director") as Act1Director).evaluate()
	await frames(30)
	region.get_node("Lighting").call("set_time_of_day", 10.0)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.stage == "lab_lead", 20.0)
	check(mm.is_active(Act2Director.MISSION_LAB) and d.lab == lab, "after Xinyi General: 'The Last Truck'")

	var st := AnheLanes.STUDIO
	p.global_position = Act2Director._studio_floor(Vector3(st.get_center().x, 0, st.get_center().y)) + Vector3(0, 1.0, 0)
	await wait_until(func(): return mm.get_flag("a2_lab_lead", false), 25.0)
	check(d.spoken.slice(0, 5) == ["a2_lab_lead.01", "a2_lab_lead.02", "a2_lab_lead.03", "a2_lab_lead.04", "a2_lab_lead.05"] and d.stage == "lab_road",
		"at the studio: Lulu's news, Dr. Lin on Commander Ko (%s)" % [d.spoken])
	await seconds(1.0)   # (they turn over a moment, WP-214)
	# StoryKit.face turns the model (the agent's facing node) to look along -z at Zhen (fixed at 0113).
	var fwd := -d.lulu.facing_node.global_transform.basis.z
	var to_p := p.global_position - d.lulu.global_position
	fwd.y = 0.0
	to_p.y = 0.0
	check(fwd.normalized().dot(to_p.normalized()) > 0.95, "Lulu turns to Zhen as she tells him (%.2f)" % fwd.normalized().dot(to_p.normalized()))

	p.global_position = Vector3(322.0, G + 1.0, -25.0)   # Songren Road, across from the main gate
	await wait_until(func(): return d.spoken.has("a2_lab_ko.03"), 25.0)
	await seconds(1.5)
	var fighting := 0
	for g in lab.guards:
		if is_instance_valid(g) and g.current_mode() == "COMBAT":
			fighting += 1
	check(d.spoken.slice(5, 9) == ["a2_lab.01", "a2_lab_ko.01", "a2_lab_ko.02", "a2_lab_ko.03"] and fighting == 0,
		"near the compound: 'Guards on every door', Ko on the radio; the guards only watch the road (%d fighting)" % fighting)

	p.global_position = Vector3(457.0, G + 1.0, -90.0)   # in through the breach
	await wait_until(func(): return d.stage == "lab_in", 10.0)
	check(mm.get_flag("a2_lab_in", false) and mm.current_objective(Act2Director.MISSION_LAB).id == &"schedule", "inside the walls; next, the trial schedule")

	(lab.props[2].get("action") as Callable).call(null)   # the bioreactor panel first
	await wait_until(func(): return d.spoken.has("a2_lab.08") and mm.get_flag("a2_batch14_seen", false), 20.0)
	check(d.spoken.slice(-7) == ["a2_doses.01", "a2_doses.02", "a2_doses.03", "a2_doses.04", "a2_lab.06", "a2_lab.07", "a2_lab.08"] and mm.get_flag("a2_batch14_seen", false) and mm.get_flag("a2_lab_quiet", false) and mm.current_objective(Act2Director.MISSION_LAB).id == &"schedule",
		"the panel found first: Dr. Lin by phone, the cure needs Zhen's blood; the schedule is still the next objective (%s; batch %s, quiet %s, next %s)" % [d.spoken.slice(-7), mm.get_flag("a2_batch14_seen", false), mm.get_flag("a2_lab_quiet", false), mm.current_objective(Act2Director.MISSION_LAB).id])
	(lab.props[0].get("action") as Callable).call(null)
	await wait_until(func(): return d.spoken.has("a2_lab_ko.04"), 20.0)
	check(d.spoken.slice(-2) == ["a2_lab.02", "a2_lab_ko.04"] and mm.get_flag("a2_evidence_3", false), "evidence 3: the trial schedule; Ko: 'a clerk with a folder changes nothing'")
	(lab.props[1].get("action") as Callable).call(null)
	var from_laptop := await wait_until(func(): return d.spoken.has("a2_lab.03") and d.sequence and d.sequence.speakers.get(&"victor_tsai") == lab.props[1], 10.0)
	await wait_until(func(): return d.stage == "lab_escape", 20.0)
	check(from_laptop and d.spoken.has("a2_lab.05") and mm.is_objective_done(Act2Director.MISSION_LAB, &"pb7c"),
		"Victor Tsai's recorded message plays from his laptop (.03-.05); the panel's objective ticks as it comes up")

	await wait_until(func(): return d.spoken.has("a2_lab_ko.05"), 15.0)
	var provoked := 0
	var standing := 0
	for g in lab.guards:
		if is_instance_valid(g) and !g.is_dead:
			standing += 1
			if g.provoked:
				provoked += 1
	check(standing > 0 and provoked == standing, "'All teams': every guard standing hunts Zhen past the walls (%d of %d)" % [provoked, standing])

	p.global_position = Vector3(430.0, G + 1.0, 50.0)   # out by the dock gate, on Xinyi Road
	await wait_until(func(): return d.stage == "lab_done", 20.0)
	check(mm.is_completed(Act2Director.MISSION_LAB) and mm.get_flag("a2_lab_done", false) and mm.get_flag("a2_lab_out", false),
		"out of the compound: 'The Last Truck' is done")
	Damageable.god_mode = false
	StorySequence.fast = false
