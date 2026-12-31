extends "res://tools/qa/test_case.gd"
## WP-078 stage 1: the Temple Watch (Act3Director, mission a3_temple "Incense at the Gate", D-132).
## - Before Act 2 is over: no Watch, no shut gate (the WP-077 ground as it was).
## - After Act 2: the mission starts; Master Wang behind the shut gate (a sheet across the gap: a ray stops at
##   it), two guards, the Watch's people in the camp; the altar outside the gate.
## - At the gate, the infected dealt with: a3_temple.01-03, flag a3_wang_met; a bundle of incense in Fu-long
##   Incense. The altar without incense: nothing. With it: one stick taken, flag a3_incense, the sticks glow;
##   a3_temple.06; the gate slides open (the ray passes), flag a3_gate_open.
## - Inside: Wang walks in to the censer; the plaza; the cot kept for Zhen: resting there saves the game and
##   sets a3_rested; the mission done, flag a3_temple_in. The lines are voiced.
## - On a load (a new director with the flags set): the gate open, Wang by the censer, the cot there.
## - Free roam: no director, the gate's gap open.

const SCENE := "res://game/world/regions/new_taipei/new_taipei_landing.tscn"
const ACT2 := ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home", "a1_kao_pills_done",
	"a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_studio_done", "a2_market_done",
	"a2_hospital_done", "a2_lab_done", "a2_lin_decided", "a2_lin_home", "a2_done"]


func _gate_shut(p: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(Vector3(-183.0, 1.2, 48.0), Vector3(-190.0, 1.2, 48.0))
	q.exclude = [p.get_rid()]
	var hit := p.get_world_3d().direct_space_state.intersect_ray(q)
	return !hit.is_empty() and hit.collider is StaticBody3D and (hit.collider as Node).name == "WatchGate"


## Resting on the cot saves: into this test's own slot, never the default "A" (a save left in "A" made
## test_eft_death, next in the full QA, find a save to load; found by the full QA at 0120).
var SLOT := "qa_eft_act3_%d" % OS.get_process_id()


func run() -> void:
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	CogitoSceneManager.start_new_game(SCENE)
	var root := await wait_for_scene("NewTaipeiLanding", 90.0)
	check(root != null, "New Taipei loads")
	if root == null:
		return
	await frames(20)
	var mm := get_node("/root/MissionManager")
	var p := StoryKit.player(get_tree())
	var d := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	check(d != null, "the Act 3 director is in New Taipei (story mode)")
	if d == null:
		return
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)

	# Before Act 2 is over: nothing.
	d.evaluate()
	await seconds(2.0)
	check(d.stage == "" and d.gate == null and d.wang == null and !mm.is_active(Act3Director.MISSION_TEMPLE) and !_gate_shut(p),
		"before Act 2 is over: no Watch, no shut gate (the ground as WP-077 built it)")

	# After Act 2: the mission, the shut gate, Wang, the guards, the people, the altar.
	for f in ACT2:
		mm.set_flag(f, true)
	await wait_until(func(): return d.stage == "arrival", 10.0)
	await frames(5)
	check(d.stage == "arrival" and mm.is_active(Act3Director.MISSION_TEMPLE) and _gate_shut(p) and d.wang != null
			and d.wang.global_position.distance_to(Act3Director.WANG_GATE) < 1.0 and d.watch.size() == 6 and d.altar != null,
		"after Act 2: 'Incense at the Gate'; the gate shut; Master Wang behind it, two guards, four of the Watch in the compound; the altar")

	# At the gate: Wang speaks.
	p.global_position = Act3Director.GATE_AREA + Vector3(3.0, 1.0, 0.0)
	await wait_until(func(): return mm.get_flag("a3_wang_met", false), 20.0)
	check(d.spoken.slice(0, 9) == ["a3_temple.01", "a3_temple.02", "a3_gate.wang_1", "a3_gate.zhen_1", "a3_gate.ming_1", "a3_gate.ting_1", "a3_gate.wang_2", "a3_gate.ting_2", "a3_temple.03"]
			and d.night.ming != null and d.night.ting != null and mm.get_flag("a3_wang_met", false),
		"at the gate: 'Stop there. This is the Temple Watch.' One arm; the other is sprained, and Ting, who saw it, says so too ... 'Light some incense. Then we talk.' (%s)" % [d.spoken])
	await wait_until(func(): return d.incense_pickup != null, 5.0)
	check(d.incense_pickup != null and is_instance_valid(d.incense_pickup) and d.incense_pickup.global_position.distance_to(Act3Director.INCENSE_SPOT) < 1.5,
		"a bundle of incense lies in Fu-long Incense")

	# The altar: without incense nothing; with it, the stick, the flag, the glow, line .06, the gate opens.
	d.altar.interact(null)
	await frames(3)
	check(!mm.get_flag("a3_incense", false), "the altar without incense: nothing happens")
	StoryKit.give(get_tree(), Act3Director.INCENSE, 3)
	await wait_until(func(): return mm.get_flag("a3_has_incense", false), 5.0)
	d.altar.interact(null)
	await wait_until(func(): return mm.get_flag("a3_gate_open", false), 15.0)
	await frames(5)
	check(mm.get_flag("a3_incense", false) and StoryKit.count(get_tree(), Act3Director.INCENSE) == 2 and d.altar.get_node_or_null(^"Lit") != null
			and d.spoken.has("a3_temple.06") and mm.get_flag("a3_gate_open", false) and !_gate_shut(p),
		"with incense: one stick lit (2 left), the sticks glow; 'The gods are watching'; the gate slides open")

	# Inside: Wang to the censer, the plaza, the cot.
	p.global_position = Act3Director.PLAZA_AREA + Vector3(0, 1.0, 0)
	await wait_until(func(): return d.stage == "inside", 10.0)
	await wait_until(func(): return d.wang.global_position.distance_to(Act3Director.WANG_PLAZA) < 2.0, 60.0)
	check(d.stage == "inside" and d.cot != null and d.wang.global_position.distance_to(Act3Director.WANG_PLAZA) < 2.0,
		"inside: the plaza; Wang has walked in to the censer (%s); the cot kept for Zhen" % [d.wang.global_position])
	# A-Ming and Ting, once each, when Zhen comes near (WP-212).
	await wait_until(func(): return d.night.ting.global_position.distance_to(TempleNight.TING_HIVES) < 1.5, 60.0)
	p.global_position = TempleNight.MING_GATE + Vector3(-1.8, 1.0, -0.6)
	await wait_until(func(): return d.spoken.has("a3_ming.03"), 12.0)
	p.global_position = d.night.ting.global_position + Vector3(1.6, 0.8, -1.0)
	await wait_until(func(): return d.spoken.has("a3_ting.04"), 12.0)
	check(d.spoken.has("a3_ming.02") and mm.get_flag("a3_ming_met", false) and d.spoken.has("a3_ting.03") and mm.get_flag("a3_ting_met", false),
		"A-Ming by the gate: the blue band, the last shot in the van; Ting by the hives: 'Then tell them that. Not me. Them.'")
	d.cot.interact(null)
	# Once in, the director goes on to stage 3 (the fireworks night, 0121): waiting for dusk, or at dusk.
	await wait_until(func(): return d.stage in ["temple_in", "dusk_wait", "dusk"], 10.0)
	check(mm.get_flag("a3_rested", false) and mm.is_completed(Act3Director.MISSION_TEMPLE) and mm.get_flag("a3_temple_in", false) and d.stage in ["temple_in", "dusk_wait", "dusk"],
		"resting on the cot: 'Incense at the Gate' is done (flag a3_temple_in)")
	var voiced := true
	for id in d.spoken:
		if VoiceLibrary.stream(id) == null:
			voiced = false
	check(voiced, "all %d lines are voiced" % d.spoken.size())

	# On a load: a new director with the flags set.
	var flags := {}
	for f in ACT2 + ["a3_wang_met", "a3_has_incense", "a3_incense", "a3_gate_open", "a3_rested", "a3_temple_in"]:
		flags[f] = true
	CogitoSceneManager.start_new_game(SCENE)
	var root_id := root.get_instance_id()
	await wait_until(func(): return _scene_id() != root_id, 90.0)
	var root2 := await wait_for_scene("NewTaipeiLanding", 90.0)
	await frames(20)
	for f in flags:
		mm.set_flag(f, true)
	var d2 := get_tree().get_first_node_in_group(&"act3_director") as Act3Director
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(10.0)   # by day: Wang stays by the censer
	d2.evaluate()
	await wait_until(func(): return d2.stage == "dusk_wait", 10.0)
	await frames(5)
	var p2 := StoryKit.player(get_tree())
	check(root2 != null and d2.stage == "dusk_wait" and !_gate_shut(p2) and d2.wang.global_position.distance_to(Act3Director.WANG_PLAZA) < 1.0
			and d2.cot != null and d2.altar.get_node_or_null(^"Lit") != null and d2.spoken.is_empty(),
		"on a load: the gate open, Wang by the censer, the cot there, the incense burning, nothing said again")

	# Free roam: no director, the gap open.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(SCENE)
	var root2_id := root2.get_instance_id()
	await wait_until(func(): return _scene_id() != root2_id, 90.0)
	await wait_for_scene("NewTaipeiLanding", 90.0)
	await frames(20)
	check(get_tree().get_first_node_in_group(&"act3_director") == null and !_gate_shut(StoryKit.player(get_tree())),
		"free roam: no Act 3 director, the gate's gap open")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = false
	CogitoSceneManager.delete_save_slot(SLOT)
