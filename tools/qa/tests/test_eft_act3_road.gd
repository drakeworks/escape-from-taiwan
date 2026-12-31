extends "res://tools/qa/test_case.gd"
## WP-080 stage 1: the road to Keelung (Act3Keelung; D-138).
## - Story mode, Act 2 over: mission a3_road begun on arrival; a3_road.01 on the freeway.
## - Out of the tunnel's east mouth: the tunnel objective, a3_road.03. At the plaza: the mission done
##   (a3_road_done, a3_keelung_reached).
## - The lines are voiced. On a load: after the first line, nothing said again until the tunnel; done, nothing.
##   Before Act 2 is over: nothing. Free roam: no director.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"


func _load(flags: Array) -> Node:
	CogitoSceneManager.start_new_game(SCENE)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	var root := await wait_for_scene("KeelungRegion", 90.0)
	if root == null:
		return null
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	var mm := get_node("/root/MissionManager")
	for f in flags:
		mm.set_flag(f, true)
	return root


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var mm := get_node("/root/MissionManager")
	var root := await _load([])
	check(root != null, "Keelung loads in story mode")
	if root == null:
		return
	var d0 := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d0.evaluate()
	await seconds(1.5)
	check(d0.stage == "" and !mm.is_active(Act3Keelung.MISSION) and d0.spoken.is_empty(), "before Act 2 is over: nothing")

	await _load(["a1_done", "a2_done"])
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	var p := StoryKit.player(get_tree())
	d.evaluate()
	await wait_until(func(): return d.spoken.has("a3_road.01"), 10.0)
	check(mm.is_active(Act3Keelung.MISSION) and d.spoken == ["a3_road.01"] and d.stage == "road",
		"on the freeway: 'The Road to Keelung' begun; 'Every car in Taipei tried to leave on the same day.' (a3_road.01)")
	p.global_position = Act3Keelung.TUNNEL_AREA + Vector3(0, 1.0, 0)
	await wait_until(func(): return mm.get_flag("a3_road_harbour", false), 10.0)
	check(mm.is_objective_done(Act3Keelung.MISSION, &"tunnel") and d.spoken == ["a3_road.01", "a3_road.03"] and mm.get_flag("a3_road_harbour", false),
		"out of the tunnel's east mouth: 'Keelung. Lit up like a fortress.' (a3_road.03)")
	p.global_position = Act3Keelung.HARBOUR_AREA + Vector3(0, 1.0, 0)
	await wait_until(func(): return mm.is_completed(Act3Keelung.MISSION), 10.0)   # then on to the Port Authority (WP-081)
	check(mm.is_completed(Act3Keelung.MISSION) and mm.get_flag("a3_road_done", false) and mm.get_flag("a3_keelung_reached", false),
		"at the harbour's plaza: 'The Road to Keelung' done")
	check(VoiceLibrary.stream("a3_road.01") != null and VoiceLibrary.stream("a3_road.03") != null, "Zhen's two lines are voiced")

	await _load(["a1_done", "a2_done", "a3_road_seen"])
	var d2 := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d2.evaluate()
	await wait_until(func(): return d2.stage == "road", 10.0)
	await seconds(1.0)
	check(d2.stage == "road" and d2.spoken.is_empty() and mm.is_active(Act3Keelung.MISSION), "a load after the first line: nothing said again, the mission on")

	await _load(["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached"])
	var d3 := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d3.evaluate()
	await wait_until(func(): return d3.stage.begins_with("authority"), 10.0)
	check(d3.stage.begins_with("authority") and d3.spoken.is_empty() and !mm.is_active(Act3Keelung.MISSION), "a load after the road: nothing said, the road done (on to the Port Authority, test_eft_act3_authority)")

	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await _load([])
	check(get_tree().get_first_node_in_group(&"act3_keelung") == null, "free roam: no director")
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	StorySequence.fast = false
