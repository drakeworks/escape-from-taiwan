extends "res://tools/qa/test_case.gd"
## WP-076 stage 4: Xinyi General, in time. After the night market: 'Where It Began'; Ah-Hui at the
## entrance (.01-.03); in radiology soon enough Jun is alive behind the X-ray room's door (.04-.06); evidence
## 2 (.09-.11); Penglai Security's team on 1F (WP-144); out of the building: done; Ah-Hui and Jun home.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_fever_done", "a1_morning_done", "a1_hui_met", "a1_hui_home",
	"a1_kao_pills_done", "a1_rage_done", "a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_broadcast",
	"a2_studio_done", "a2_studio_met", "a2_market_lead", "a2_maya_met", "a2_raid_won", "a2_maya_joined", "a2_market_done"]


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
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	(get_tree().get_first_node_in_group(&"act1_director") as Act1Director).evaluate()
	await frames(30)
	region.get_node("Lighting").call("set_time_of_day", 9.0)
	var d := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	d.evaluate()
	await wait_until(func(): return d.stage == "hospital", 20.0)
	check(d.spoken.slice(0, 3) == ["a2_power.01", "a2_power.02", "a2_power.03"] and mm.get_flag("a2_power_heard", false), "WP-213: Lulu on the hospital's power, Ah-Hui is going (%s)" % [d.spoken.slice(0, 3)])
	await wait_until(func(): return MissionTracker.clock_text != "", 5.0)
	check(MissionTracker.clock_text.begins_with("The hospital's power: "), "the clock is on the screen: \"%s\"" % MissionTracker.clock_text)
	var hui := d._hui()
	await wait_until(func(): return hui.global_position.distance_to(Act2Director.HUI_HOSPITAL) < 1.0, 10.0)
	check(mm.is_active(Act2Director.MISSION_HOSPITAL) and hui != null and hui.global_position.distance_to(Act2Director.HUI_HOSPITAL) < 1.0,
		"after the night market: 'Where It Began'; Ah-Hui at the hospital's entrance")
	p.global_position = Act2Director.HUI_HOSPITAL + Vector3(2.0, 1.0, 0)
	await wait_until(func(): return mm.get_flag("a2_hosp_met", false), 20.0)
	check(d.spoken.slice(3, 6) == ["a2_hospital.01", "a2_hospital.02", "a2_hospital.03"], "at the entrance: Zhen, Dr. Lin by phone, Ah-Hui (%s)" % [d.spoken])
	await seconds(1.0)
	TimeSkip.skip(get_tree(), 2.0)   # two hours on the way in: counted
	await seconds(1.5)
	check(MissionTracker.clock_text.begins_with("The hospital's power: 7 h") or MissionTracker.clock_text.ends_with("8 h 00 m"), "two hours gone: \"%s\"" % MissionTracker.clock_text)
	TimeSkip.skip(get_tree(), 3.2)
	await wait_until(func(): return d.spoken.has("a2_power.04"), 6.0)
	check(d.spoken.has("a2_power.04") and !d.spoken.has("a2_power.05"), "under five hours left: Lulu says so")
	p.global_position = h.get_node("HospitalRadiology").global_position + Vector3(0, 1.0, 0)
	await wait_until(func(): return h.jun_state != &"", 10.0)
	var hrs := float(mm.get_flag("a2_hosp_hours", 0.0))
	check(h.jun_state == &"alive" and h.doors["xray"].is_locked and hrs > 5.0 and hrs < Act2Director.JUN_HOURS,
		"in radiology in time (%.1f game hours): Jun alive, the X-ray room still locked" % float(mm.get_flag("a2_hosp_hours", 0.0)))
	p.global_position = h.get_node("HospitalXray").global_position + Vector3(2.0, 1.0, -1.5)
	await wait_until(func(): return mm.get_flag("a2_jun_found", false), 20.0)
	check(mm.get_flag("a2_jun_alive", false) and !h.doors["xray"].is_locked and d.spoken.has("a2_hospital.06"),
		"'Ma? Ma, is that you?': the door opens, the reunion")
	var arm := ["a2_arm.01", "a2_arm.02", "a2_arm.03", "a2_arm.04", "a2_arm.05", "a2_arm.06", "a2_arm.07", "a2_arm.08"]
	check(d.spoken.slice(-8) == arm and mm.get_flag("a2_hui_knows", false) and MissionTracker.clock_text == "", "WP-213: Ah-Hui sees the arm; the clock is gone from the screen (%s)" % [d.spoken.slice(-8)])
	await seconds(1.0)
	d._lift_panel(null)
	await wait_until(func(): return d.spoken.has("a2_lift.01"), 5.0)
	check(d.spoken.has("a2_lift.01") and h.get_node_or_null(^"LiftPanel") != null, "the lift's buttons: one, two, three, five (panel %s, found %s, seen %s, %s)" % [h.get_node_or_null(^"LiftPanel"), mm.get_flag("a2_jun_found", false), mm.get_flag("a2_lift_seen", false), d.spoken.slice(-2)])
	mm.set_flag("a2_evidence_2", true)
	await wait_until(func(): return d.stage == "penglai", 20.0)
	var alive_guards := 0
	for g in d.hospital_guards:
		if is_instance_valid(g) and EntityRegistry.is_registered(g, &"penglai"):
			alive_guards += 1
	check(d.spoken.has("a2_hospital.11") and alive_guards == 3, "evidence 2 read (.09-.11); Penglai Security's team on 1F (%d guards)" % alive_guards)
	p.global_position = Vector3(-157.0, XinyiHospital.G + 1.0, 203.0)
	await wait_until(func(): return d.stage == "hospital_done", 20.0)
	var sh = d._safehouse()
	check(mm.is_completed(Act2Director.MISSION_HOSPITAL) and mm.get_flag("a2_hospital_done", false)
			and hui.global_position.distance_to(sh.flat_point(0.95, 4.0)) < 1.0 and h.jun.global_position.distance_to(sh.flat_point(1.6, 2.4)) < 1.0,
		"out of the building: 'Where It Began' is done; Ah-Hui and Jun home in the flat")
	Damageable.god_mode = false
	StorySequence.fast = false
