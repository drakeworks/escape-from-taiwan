extends "res://tools/qa/test_case.gd"
## WP-089 stage 3: the evidence to DJ Lulu (Broadcast, Act2Director, mission a4_broadcast; D-156). Taipei, story mode.
## - Three pieces: no mission; Victor's orders taken (LastNight): all four, "Midnight Taipei" begun.
## - Far from Lulu: nothing; at her desk: she takes them (a4_evidence_lulu), the mission done.
## - The endings: Penglai exposed, Lulu's broadcast first; staying can now end well.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const DONE := ["a1_done", "a2_done", "a2_daan_done", "a2_studio_in", "a2_studio_met", "a2_studio_done", "a2_market_lead", "a1_hui_met", "a1_hui_home",
	"a2_jun_found", "a2_jun_alive", "a1_kao", "a1_kao_pills_done", "a2_lin_decided", "a2_lin_protect", "a2_lin_home", "a2_lab_done"]

var mm : Node


func run() -> void:
	mm = get_node("/root/MissionManager")
	StorySequence.fast = true
	Damageable.god_mode = true
	LastNight.auto = false
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAIPEI)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("TaipeiRegion", 120.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in DONE + ["a1_evidence_1", "a2_evidence_2", "a2_evidence_3"]:
		mm.set_flag(f, true)
	(get_tree().get_first_node_in_group(&"act1_director") as Act1Director).evaluate()   # Act 1 seen as over (as test_eft_act2_lab)
	await frames(5)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.lulu != null and is_instance_valid(d.lulu), 30.0)
	await seconds(1.5)
	var three : bool = is_instance_valid(d.lulu) and !mm.is_active(Broadcast.MISSION) and Broadcast.count(get_tree()) == 3
	var ln := get_node("/root/LastNight")
	ln._take_orders()   # Victor's orders, taken on the last night
	check(three and mm.get_flag("a4_evidence_4", false) and mm.is_active(Broadcast.MISSION), "three pieces: no mission; Victor's orders taken: all four, 'Midnight Taipei' begun")

	await seconds(1.5)
	var far : bool = !mm.get_flag("a4_evidence_lulu", false)
	var p := StoryKit.player(get_tree()) as Node3D
	place_player(p, d.lulu.global_position + Vector3(-1.6, 0.4, 0.0), d.lulu.global_position + Vector3(0, 1.5, 0))
	await wait_until(func(): return mm.get_flag("a4_evidence_lulu", false), 6.0)
	await frames(5)
	check(far and mm.get_flag("a4_evidence_lulu", false) and mm.is_completed(Broadcast.MISSION), "far from Lulu: nothing; at her desk: she takes them, the mission done")

	var e := Ending.evaluate(get_tree(), &"stay")
	check(e.exposed and e.good and e.lines[0] == "a4_endings.evidence_1" and e.reasons.has("+2 Penglai exposed"),
		"the endings: Penglai exposed, Lulu's broadcast first; staying ends well (%s)" % [e.reasons])
	LastNight.auto = true
	Damageable.god_mode = false
	StorySequence.fast = false
