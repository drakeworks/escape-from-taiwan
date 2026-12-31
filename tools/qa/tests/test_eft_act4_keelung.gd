extends "res://tools/qa/test_case.gd"
## WP-082 stage 2: the Keelung routes' needs (Act3Keelung; D-147).
## - Act 3 over: "Papers for the Ship" and "Passage on the Orient Star" begun; Ho's desk asks about papers; Fei's
##   table and the searchlight's switch in place.
## - Papers: Colonel Ho sends Zhen to the infirmary (WP-212: test_eft_act4_night).
## - Fei's price: without it, refused; with two suppressants, paid with them.
## - The searchlight: not by day; at night, unseen: out (the passage done, +10 with the Crew); seen by an Authority
##   guard: out, but -15 with the Authority.
## - The freighter then sails only at night. A load after: the light stays out, nothing begun again.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"
const DONE := ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached",
	"a3_ho_met", "a3_ho_pass", "a3_berth_seen", "a3_authority_done", "a3_fei_met", "a3_victor_met", "a3_victor_escaped", "a3_crew_done",
	"a3_ho_announce", "a3_fei_price", "a3_chen_pump", "a3_amy_runway", "a3_done"]

var mm : Node
var f : Node


func _load(flags: Array) -> Act3Keelung:
	CogitoSceneManager.start_new_game(SCENE)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("KeelungRegion", 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for fl in flags:
		mm.set_flag(fl, true)
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d.evaluate()
	await wait_until(func(): return d.stage != "", 15.0)
	await seconds(1.0)
	return d


func _pick(d: Act3Keelung, action: Callable, choice: int) -> void:
	action.call()
	await frames(5)
	var b := DialogueBox.current(get_tree())
	if b:
		b.dialogue.choose(choice)
	await frames(10)


func run() -> void:
	LastNight.auto = false   # WP-082 stage 5a: no strike in this test
	mm = get_node("/root/MissionManager")
	f = get_node("/root/Factions")
	var routes := get_node("/root/Routes")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var d := await _load(DONE)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	env.set_time_of_day(12.0)
	check(mm.is_active(Act3Keelung.PAPERS_MISSION) and mm.is_active(Act3Keelung.FREIGHTER_MISSION) and String(d.desk.get("interaction_text")).contains("papers")
			and is_instance_valid(d.fei_table) and is_instance_valid(d.switch_box),
		"Act 3 over: 'Papers for the Ship' and 'Passage on the Orient Star' begun; Ho's desk, Fei's table, the searchlight's switch")

	# Papers: Colonel Ho sends him to the infirmary (test_eft_act4_night plays what happens there).
	d.check()
	await wait_until(func(): return mm.get_flag("a4_ho_asked", false), 10.0)
	check(mm.get_flag("a4_ho_asked", false) and !mm.get_flag("a4_ship_papers", false) and d.spoken.has("a4_night.ho_2") and is_instance_valid(d.night)
			and is_instance_valid(d.night.maya) and mm.is_objective_done(Act3Keelung.PAPERS_MISSION, &"ask"), "papers: Ho has no list any more: be of use until morning")

	# Boss Fei's price.
	await _pick(d, d.pay_fei, 0)
	var refused : bool = !mm.get_flag("a4_fei_paid", false)
	StoryKit.give(get_tree(), &"suppressant", 2)
	await _pick(d, d.pay_fei, 2)
	check(refused and mm.get_flag("a4_fei_paid", false) and StoryKit.count(get_tree(), &"suppressant") == 0, "Fei's price: refused without it; two suppressant doses paid")

	# The searchlight.
	d.switch_off()
	var by_day : bool = !mm.get_flag("a4_port_night_way", false)
	env.set_time_of_day(23.0)
	var k := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	var p := StoryKit.player(get_tree()) as Node3D
	place_player(p, Act3Keelung.SWITCH + Vector3(1.2, 0.4, 0.6), Act3Keelung.SWITCH)
	await seconds(0.5)
	var c0 : int = f.standing(&"harbour_crew")
	var a0 : int = f.standing(&"port_authority")
	var unseen : bool = !d.seen_by_authority()
	d.switch_off()
	await frames(5)
	check(by_day and unseen and mm.get_flag("a4_port_night_way", false) and !k.searchlight.visible and mm.is_completed(Act3Keelung.FREIGHTER_MISSION)
			and f.standing(&"harbour_crew") == c0 + 10 and f.standing(&"port_authority") == a0
			and String(d.switch_box.get("interaction_text")).contains("switch: off"),
		"the searchlight: not by day; at night, unseen, out; the passage done, +10 with the Crew, the Authority none the wiser")

	# The freighter sails at night.
	routes.commit(&"freighter")
	mm.set_flag("a4_last_night_done", true)   # WP-082 stage 5a: the last night (test_eft_last_night) taken as over
	env.set_time_of_day(12.0)
	var noon : String = routes.departure_gap(&"freighter")
	env.set_time_of_day(23.0)
	var night : String = routes.departure_gap(&"freighter")
	check(noon.contains("night") and night == "", "the Orient Star: not at noon (\"%s\"), at night ready to leave" % noon)
	routes.reset()

	# Seen doing it.
	var d2 := await _load(DONE)
	var env2 := get_tree().get_first_node_in_group(&"environment_controller")
	env2.set_time_of_day(23.0)
	p = StoryKit.player(get_tree()) as Node3D
	var g : PenglaiGuard = null
	for x in d2.guards:
		if x.save_id == "kl_pa_fort":
			g = x
	g.global_position = Act3Keelung.SWITCH + Vector3(0, -0.6, 6.0)
	g.post = g.global_position   # its post here, or it walks back to its own and turns away
	g.post_facing = Vector3(0, 0, -1)
	g.perception.light_override = 1.0
	place_player(p, Act3Keelung.SWITCH + Vector3(1.2, 0.4, 0.6), Act3Keelung.SWITCH)
	await seconds(1.5)
	var a1 : int = f.standing(&"port_authority")
	d2.switch_off()
	check(mm.get_flag("a4_port_night_way", false) and f.standing(&"port_authority") == a1 - 15, "seen by an Authority guard: the light out, -15 with the Authority (%d to %d)" % [a1, f.standing(&"port_authority")])

	var d3 := await _load(DONE + ["a4_ho_medicine", "a4_ho_fuel", "a4_ship_papers", "a4_papers_done", "a4_fei_paid", "a4_port_night_way", "a4_freighter_done"])
	var k3 := get_tree().get_first_node_in_group(&"keelung_region") as KeelungRegion
	check(!k3.searchlight.visible and !mm.is_active(Act3Keelung.PAPERS_MISSION) and !mm.is_active(Act3Keelung.FREIGHTER_MISSION) and d3.spoken.is_empty(),
		"a load after: the searchlight still out, nothing begun again, nothing said")
	Damageable.god_mode = false
	StorySequence.fast = false
	LastNight.auto = true
