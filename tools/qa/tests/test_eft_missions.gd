extends "res://tools/qa/test_case.gd"
## WP-038: mission framework. Definitions load from resources; prerequisites (missions, flags, items)
## gate the start; FLAG and MANUAL objectives complete a mission (optional ones do not block); rewards
## (items, flags) are granted; failure by flag, time limit and death; repeatable missions restart;
## state survives save/load mid-mission; a new game resets it.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const FIXTURES := "res://tools/qa/fixtures/missions"
var SLOT := "qa_eft_missions_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var mm : Node


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	mm = get_node("/root/MissionManager")
	p.get_node("SurvivalNeeds").enabled = false
	mm._scan(FIXTURES)
	check(mm.definition(&"qa_intro") is MissionDefinition and mm.definition(&"qa_intro").objectives.size() == 3 and mm.definition(&"qa_followup") != null and mm.definition(&"qa_timed") != null,
		"mission definitions load from .tres resources (3 fixtures)")

	# Prerequisites.
	var M = mm.Status
	var fresh_locked : bool = mm.status(&"qa_followup") == M.LOCKED and !mm.start(&"qa_followup") and mm.blocked_reason(&"qa_followup") == "needs mission qa_intro"
	check(mm.status(&"qa_intro") == M.AVAILABLE and fresh_locked, "a mission without prerequisites is available; the follow-up is locked (%s)" % mm.blocked_reason(&"qa_followup"))

	# Objectives: flag + counted + optional.
	var events := []
	mm.objective_completed.connect(func(id, o): events.append("%s.%s" % [id, o]))
	mm.mission_completed.connect(func(id): events.append("done:%s" % id))
	mm.mission_failed.connect(func(id, why): events.append("fail:%s:%s" % [id, why]))
	var b0 := _count(&"bandage")
	check(mm.start(&"qa_intro") and mm.is_active(&"qa_intro") and !mm.start(&"qa_intro"), "starting a mission makes it active (once)")
	mm.update_objective(&"qa_intro", &"collect", 2)
	mm.set_flag("qa_door_opened")
	var mid_active : bool = mm.is_active(&"qa_intro") and mm.progress(&"qa_intro", &"collect") == 2 and mm.is_objective_done(&"qa_intro", &"open_door")
	mm.update_objective(&"qa_intro", &"collect", 1)
	check(mid_active and mm.status(&"qa_intro") == M.COMPLETED and events == ["qa_intro.open_door", "qa_intro.collect", "done:qa_intro"] and !mm.is_objective_done(&"qa_intro", &"bonus"),
		"setting the flag and collecting 3 completes it; the optional objective does not block %s" % [events])
	check(_count(&"bandage") == b0 + 2 and mm.has_flag("qa_intro_done"), "rewards: 2 bandages in the inventory and the flag qa_intro_done")
	check(!mm.start(&"qa_intro") and mm.blocked_reason(&"qa_intro") == "already completed", "a completed non-repeatable mission cannot start again")

	# Follow-up: flag and item prerequisites.
	var r1 : String = mm.blocked_reason(&"qa_followup")
	mm.set_flag("qa_radio")
	var r2 : String = mm.blocked_reason(&"qa_followup")
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 1))
	check(r1 == "needs flag qa_radio" and r2 == "needs 1 x bottled_water" and mm.status(&"qa_followup") == M.AVAILABLE and mm.start(&"qa_followup"),
		"the follow-up needs the flag, then the item, then it starts (%s; %s)" % [r1, r2])

	# Save mid-mission and load.
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	mm.update_objective(&"qa_followup", &"deliver", 1)   # completes after the save
	var after_save_done : bool = mm.is_completed(&"qa_followup")
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return mm.is_active(&"qa_followup"), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	p = find_player() as EFTPlayer
	check(after_save_done and mm.is_active(&"qa_followup") and mm.is_completed(&"qa_intro") and mm.has_flag("qa_radio") and mm.progress(&"qa_followup", &"deliver") == 0,
		"loading the save mid-mission restores it active, with the earlier mission and flags")

	# Failure by flag.
	events.clear()
	mm.set_flag("qa_ally_dead")
	check(mm.status(&"qa_followup") == M.FAILED and events == ["fail:qa_followup:flag qa_ally_dead"], "a failure flag fails the active mission %s" % [events])

	# Time limit, death, repeatable.
	events.clear()
	mm.start(&"qa_timed")
	mm.advance_time(59.0)
	var still : bool = mm.is_active(&"qa_timed")
	mm.advance_time(2.0)
	check(still and mm.status(&"qa_timed") == M.AVAILABLE and events == ["fail:qa_timed:time limit"], "the time limit fails it after 1 minute; being repeatable it is available again")
	mm.start(&"qa_timed")
	events.clear()
	p.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BLUNT))
	await frames(2)
	check(events == ["fail:qa_timed:player died"], "the player's death fails a fail-on-death mission %s" % [events])
	p.get_attribute("health").set_attribute(100, 100)
	p.damageable.revive()
	mm.start(&"qa_timed")
	mm.update_objective(&"qa_timed", &"reach", 1)
	check(mm.completions(&"qa_timed") == 1 and mm.status(&"qa_timed") == M.AVAILABLE and mm.start(&"qa_timed"), "a repeatable mission can be completed and started again (%d completion)" % mm.completions(&"qa_timed"))

	# New game resets missions and flags.
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return mm.state.is_empty(), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	check(mm.state.is_empty() and !mm.has_flag("qa_intro_done") and mm.status(&"qa_intro") == M.AVAILABLE, "a new game resets mission state and flags")
