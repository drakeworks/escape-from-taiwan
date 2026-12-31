extends "res://tools/qa/test_case.gd"
## WP-076 stage 6: Dr. Lin's fate and the end of Act 2. After the lab: "Commander Ko's Offer"; at the studio
## Ko on the emergency band (a2_lin_lead, a2_lin_choice.01-03); the choice on screen (closing it only puts it
## off); Zhen's answer, Dr. Lin's reply, the aftermath; home; night: the bridges close (a2_bridges.01-03);
## "End of Act 2"; a2_done. This script takes PICK = "protect" (Dr. Lin follows Zhen home past Penglai's
## squad in Lane A; Maya's "good"); test_eft_act2_lin_witness and _give_up take the other two answers.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
	"a1_kao_pills_done", "a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_broadcast",
	"a2_studio_done", "a2_studio_met", "a2_market_lead", "a2_maya_met", "a2_raid_won", "a2_maya_joined", "a2_market_done",
	"a2_hosp_met", "a2_jun_found", "a2_jun_alive", "a2_evidence_2", "a2_evidence_found_said", "a2_hospital_out", "a2_hospital_done",
	"a2_lab_lead", "a2_lab_in", "a2_evidence_3", "a2_victor_seen", "a2_pb7c_seen", "a2_lab_said_schedule", "a2_lab_said_victor",
	"a2_lab_said_pb7c", "a2_lab_said_escape", "a2_lab_out", "a2_lab_done"]
const CHOICES := ["protect", "witness", "give_up"]
const FLAGS := {"protect": "a2_lin_protect", "witness": "a2_lin_witness", "give_up": "a2_lin_given"}
const AFTER := {"protect": ["a2_lin_after.protect_1"], "witness": ["a2_lin_after.witness_1", "a2_lin_after.witness_2", "a2_lin_leaves.01", "a2_lin_leaves.02", "a2_lin_leaves.03", "a2_lin_leaves.04"], "give_up": ["a2_lin_after.give_up_1"]}

var pick := "protect"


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
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	(get_tree().get_first_node_in_group(&"act1_director") as Act1Director).evaluate()
	await frames(30)
	region.get_node("Lighting").call("set_time_of_day", 15.0)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.stage == "lin_lead", 20.0)
	check(mm.is_active(Act2Director.MISSION_LIN) and d.dr_lin != null, "after the lab: 'Commander Ko's Offer'; Dr. Lin at the studio")

	var st := AnheLanes.STUDIO
	p.global_position = Act2Director._studio_floor(Vector3(st.get_center().x, 0, st.get_center().y)) + Vector3(0, 1.0, 0)
	var box_up := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 30.0)
	var said := ["a2_lin_lead.01", "a2_lin_lead.02", "a2_lin_choice.01", "a2_lin_choice.02", "a2_lin_choice.03"]
	var box := DialogueBox.current(get_tree())
	check(box_up and d.spoken.slice(0, 5) == said and box.choice_texts().size() == 3,
		"at the studio: Ko on the emergency band, Dr. Lin's 'do it'; the offer on screen with three answers: %s" % [box.choice_texts() if box else []])

	var box_id := box.get_instance_id()
	box.dialogue.end()   # Escape: not an answer
	await frames(5)
	var again := await wait_until(func(): return DialogueBox.current(get_tree()) != null and DialogueBox.current(get_tree()).get_instance_id() != box_id, 6.0)
	check(again and d.stage == "lin_choice" and !mm.get_flag("a2_lin_decided", false), "closing the offer only puts it off: Ko asks again")

	DialogueBox.current(get_tree()).dialogue.choose(CHOICES.find(pick))
	var tail : Array = ["a2_lin_choice." + pick, "a2_lin_choice.%s_reply" % pick] + AFTER[pick]
	await wait_until(func(): return d.stage == "lin_home", 40.0)
	var got := d.spoken.slice(5, 5 + tail.size())
	check(got == tail and mm.get_flag(FLAGS[pick], false) and mm.get_flag("a2_lin_decided", false),
		"Zhen answers (%s): his line, Dr. Lin's reply, the aftermath: %s" % [pick, got])

	var sh := d._safehouse() as SafehouseInterior
	match pick:
		"protect":
			var provoked := d.squad.filter(func(g): return is_instance_valid(g) and g.provoked and !g.territory.has_area())
			check(d.squad.size() == 3 and provoked.size() == 3 and d.dr_lin.mode == &"Follow",
				"she follows Zhen home; Penglai's squad waits in Lane A (%d, provoked)" % provoked.size())
		"witness":
			check(is_instance_valid(d.dr_lin) and AnheLanes.STUDIO.grow(1.0).has_point(Vector2(d.dr_lin.global_position.x, d.dr_lin.global_position.z)) and d.squad.is_empty(),
				"a witness: Dr. Lin waits at the studio for the car at four; no squad")
		"give_up":
			var hour := float(region.get_node("Lighting").get("time_of_day"))
			check(d.dr_lin == null and hour > 5.5 and hour < 7.0 and d.squad.is_empty(), "given up: dawn at the MRT exit (%.1f h); she is gone" % hour)

	p.global_position = sh.flat_point(2.5, 3.0) + Vector3(0, 1.0, 0)
	await wait_until(func(): return mm.get_flag("a2_lin_home", false), 10.0)
	match pick:
		"protect":
			await wait_until(func(): return d.spoken.has("a2_lin_after.protect_2"), 15.0)
			check(d.spoken.has("a2_lin_after.protect_2") and d.dr_lin.global_position.distance_to(p.global_position) < 32.0,
				"home: Maya's 'good'; Dr. Lin kept up with Zhen (%.1f m)" % d.dr_lin.global_position.distance_to(p.global_position))
		"give_up":
			await wait_until(func(): return d.spoken.has("a2_lin_after.give_up_2"), 15.0)
			check(d.spoken.has("a2_lin_after.give_up_2"), "home: Ah-Hui's 'that woman saved your life'")
		"witness":
			check(!d.spoken.has("a2_lin_after.protect_2") and !d.spoken.has("a2_lin_after.give_up_2"), "home: nothing to say")

	await wait_until(func(): return d.spoken.has("a2_bridges.03"), 30.0)
	var hour2 := float(region.get_node("Lighting").get("time_of_day"))
	check(d.spoken.slice(-3) == ["a2_bridges.01", "a2_bridges.02", "a2_bridges.03"] and (hour2 >= 22.5 or hour2 < 4.0),
		"night (%.1f h): Midnight Taipei, the bridges are closing, the last ships leave Keelung in two weeks" % hour2)
	# WP-213: down in the hall, on the way out.
	await wait_until(func(): return d.stage == "lin_kao", 20.0)
	check(d.end_card == null and !mm.is_completed(Act2Director.MISSION_LIN), "not over yet: Uncle Kao has to be told")
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	if pick == "protect":
		mm.set_flag("side_lu_done", true)
	p.global_position = a1.kao.global_position + Vector3(-2.0, 1.0, 0.5)
	await wait_until(func(): return mm.get_flag("a2_kao_asked", false), 20.0)
	var told := d.spoken.slice(-3) == ["a2_kao.01", "a2_bridges.04", "a2_kao.02"] if pick == "protect" else d.spoken.slice(-2) == ["a2_kao.01", "a2_kao.03"]
	check(told and mm.get_flag("a2_kao_left", false) == (pick == "protect") and mm.get_flag("a2_kao_stayed", false) == (pick != "protect"),
		"Uncle Kao %s (%s)" % ["leaves his building: Old Lu's Post is done" if pick == "protect" else "stays at his post", d.spoken.slice(-3)])
	var card := await wait_until(func(): return d.end_card != null, 15.0)
	await wait_until(func(): return d.stage == "done", 30.0)
	check(card and mm.is_completed(Act2Director.MISSION_LIN) and mm.get_flag("a2_done", false) and d.squad.is_empty(),
		"'End of Act 2'; the mission is done; a2_done")

	# After a load: Dr. Lin where her fate put her.
	d.dr_lin = null if d.dr_lin == null else d.dr_lin
	if d.dr_lin:
		d.dr_lin.queue_free()
		d.dr_lin = null
	await frames(2)
	d._place_lin()
	await frames(2)
	var where := "gone" if d.dr_lin == null else ("the flat" if sh.flat_rect().grow(0.5).has_point(Vector2(d.dr_lin.global_position.x, d.dr_lin.global_position.z)) else "the studio")
	check(where == {"protect": "the flat", "witness": "gone", "give_up": "gone"}[pick], "after a load, Dr. Lin is in %s" % where)
	if pick == "give_up":   # WP-213: her list, by the camp bed and on the table at home
		var before := d.spoken.size()
		check(d.lists.size() == 2 and d.lists.all(func(q): return is_instance_valid(q) and q.is_in_group("interactable")), "she left a list, in two places he may look (%d)" % d.lists.size())
		d.lists[1].interact(null)
		await wait_until(func(): return d.spoken.size() >= before + 2, 10.0)
		check(d.spoken.slice(-2) == ["a2_lin_list.01", "a2_lin_list.02"] and mm.get_flag("a2_lin_list_read", false), "read: \"Don't be angry with yourself, it brings the fever up.\"")
	Damageable.god_mode = false
	StorySequence.fast = false
