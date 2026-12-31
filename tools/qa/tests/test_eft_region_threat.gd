extends "res://tools/qa/test_case.gd"
## WP-068 (D-186): regional threat (RegionThreat, RegionManager).
## - A new story: each region at its authored threat (Taipei 1.0 Moderate, Keelung 1.4 High).
## - The story moves it: Act 2 over fills Taipei (+0.15) and New Taipei (+0.1); the Temple Watch's night held calms
##   New Taipei (-0.2); the last night makes Keelung Extreme (+0.4), and after it less so (-0.25).
## - Spawns follow it: Taipei's infected budget after Act 2 is 1.15 times the new story's.
## - Kills thin a region out: 10 infected killed in Taipei take 0.04 off its threat, never more than 0.25; the
##   tally is saved and restored.
## - Missions: one that needs Keelung's threat below High is blocked at High and free at Moderate.
## - The travel offer names the danger where the road goes.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _budget() -> int:
	var pop := PopulationManager.find(get_tree())
	return pop.global_budget if pop else -1


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	var rm := get_node("/root/RegionManager")
	var mm := get_node("/root/MissionManager")
	var t0 : float = rm.threat()
	var k0 : float = rm.threat_of(&"keelung")
	var budget0 := _budget()
	check(is_equal_approx(t0, 1.0) and is_equal_approx(k0, 1.4) and RegionThreat.word(t0) == "Moderate" and RegionThreat.word(k0) == "High",
		"a new story: Taipei %.2f (%s), Keelung %.2f (%s)" % [t0, RegionThreat.word(t0), k0, RegionThreat.word(k0)])

	# The story.
	mm.set_flag("a2_done", true)
	var t1 : float = rm.threat()
	var n1 : float = rm.threat_of(&"new_taipei")
	mm.set_flag("a3_night_held", true)
	var n2 : float = rm.threat_of(&"new_taipei")
	mm.set_flag("a4_last_night_started", true)
	var k1 : float = rm.threat_of(&"keelung")
	mm.set_flag("a4_last_night_done", true)
	var k2 : float = rm.threat_of(&"keelung")
	check(is_equal_approx(t1, 1.15) and is_equal_approx(n1, 1.3) and is_equal_approx(n2, 1.1) and is_equal_approx(k1, 1.8) and RegionThreat.word(k1) == "Extreme"
		and is_equal_approx(k2, 1.55),
		"the story moves it: Taipei %.2f, New Taipei %.2f then %.2f, Keelung %.2f (%s) then %.2f" % [t1, n1, n2, k1, RegionThreat.word(k1), k2])

	# Spawns: Taipei loaded again after Act 2 (the budget is read as the region loads).
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.transition_to_scene(TAIPEI, "")
	await wait_until(func(): return _scene_id() != before and get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion", 60.0)
	await frames(20)
	var budget1 := _budget()
	check(budget0 > 0 and absi(budget1 - roundi(budget0 * 1.15)) <= 1, "Taipei's infected budget after Act 2: %d (a new story's %d x 1.15)" % [budget1, budget0])

	# Kills.
	var base : float = rm.threat()
	for i in 10:
		rm.note_kill()
	var after10 : float = rm.threat()
	rm.kills[&"taipei"] = 1000
	var capped : float = rm.threat()
	var saved : Dictionary = rm.get_save_data()
	rm.kills.clear()
	rm.apply_save_data(saved)
	check(is_equal_approx(base - after10, 0.04) and is_equal_approx(base - capped, RegionThreat.CULL_MAX) and int(rm.kills.get(&"taipei", 0)) == 1000,
		"kills thin Taipei out: 10 take %.3f off, never more than %.2f; the tally is saved and restored" % [base - after10, base - capped])

	# Missions.
	var def := MissionDefinition.new()
	def.id = &"qa_threat_gate"
	def.title = "QA"
	def.required_threat_below = {"keelung": "High"}
	mm.register(def)
	mm.set_flag("a4_last_night_started", false)
	mm.set_flag("a4_last_night_done", false)
	var at_high : String = mm.blocked_reason(&"qa_threat_gate")
	mm.set_flag("a4_runway_cleared", true)   # (Songshan's; Keelung unchanged)
	var still : String = mm.blocked_reason(&"qa_threat_gate")
	rm.kills[&"keelung"] = 1000          # thinned out: 1.4 - 0.25 = 1.15, Moderate
	var free : String = mm.blocked_reason(&"qa_threat_gate")
	check(at_high.contains("threat below High") and still != "" and free == "",
		"a mission needing Keelung below High: blocked at High ('%s'), free at Moderate" % at_high)

	# The travel offer.
	var west : TravelExit = get_tree().current_scene.get_node("ExitWestXinyiRd")
	var p := find_player()
	p.global_position = west.global_position + Vector3(0, -0.5, 0)
	var up := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 3.0)
	var box := DialogueBox.current(get_tree())
	var text : String = box.dialogue.current.text if box else ""
	var want := "Danger there: %s." % RegionThreat.word(rm.threat_of(&"new_taipei"))
	check(up and text.contains(want), "the travel offer names the danger where the road goes: '%s'" % text)
	if box:
		box.dialogue.choose(1)
