extends "res://tools/qa/test_case.gd"
## WP-076 stage 4: Xinyi General, too late. After more than JUN_HOURS game hours: the X-ray room open and
## empty, Jun's badge on the floor; picking it up: 'Auntie. I'm sorry. It's his badge.' (.07-.08).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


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
	var h := region.hospital
	for f in load("res://tools/qa/tests/test_eft_act2_hospital.gd").BEFORE + ["a2_hosp_met"]:
		mm.set_flag(f, true)
	mm.set_flag("a2_hosp_hours", Act2Director.JUN_HOURS + 6.0)   # slept through a night on the way
	(get_tree().get_first_node_in_group(&"act1_director") as Act1Director).evaluate()
	await frames(30)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.stage == "jun", 20.0)
	p.global_position = h.get_node("HospitalRadiology").global_position + Vector3(0, 1.0, 0)
	await wait_until(func(): return h.jun_state != &"", 10.0)
	check(h.jun_state == &"gone" and !h.doors["xray"].is_locked and is_instance_valid(h.jun_badge) and h.jun == null,
		"too late: the X-ray room open and empty, Jun's badge on the floor")
	StoryKit.give(get_tree(), &"jun_badge")
	await wait_until(func(): return mm.get_flag("a2_jun_found", false), 20.0)
	check(mm.get_flag("a2_jun_gone", false) and d.spoken.has("a2_hospital.07") and d.spoken.has("a2_hospital.08") and !d.spoken.has("a2_hospital.04"),
		"the badge picked up: Zhen tells Ah-Hui (%s)" % [d.spoken])
	check(d.spoken.slice(-8) == ["a2_hospital.08", "a2_arm.02", "a2_arm.03", "a2_arm.04", "a2_arm.05", "a2_arm.06", "a2_arm.07", "a2_arm.09"] and mm.get_flag("a2_hui_knows", false),
		"WP-213: she does not let go of his hand: \"I'm not going home with none.\" (%s)" % [d.spoken.slice(-8)])
	check(d.spoken.has("a2_power.06") and mm.get_flag("a2_power_out", false) and h.dark and h.lights.all(func(l): return !l.visible), "the power has failed: Lulu says so, and the hospital is dark")
	Damageable.god_mode = false
	StorySequence.fast = false
