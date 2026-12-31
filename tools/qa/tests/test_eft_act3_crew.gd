extends "res://tools/qa/test_case.gd"
## WP-081 stage 2: the Harbour Crew and Victor Tsai (Act3Keelung; D-143).
## - Story mode, the road done: mission a3_crew begun beside a3_authority; Boss Fei by the Crew's office; five
##   Crew guards (faction harbour_crew, orange, the stacks and quay as territory, the pass flag); Victor at the
##   Orient Star with three Penglai guards held back.
## - The way in from the broken fence to Fei: nobody fights. Into the stacks before Fei: the Crew's guards do.
## - Near Fei: a3_keelung.03-04; the Crew's guards stand down and let him walk the aisle.
## - Near Victor before Fei: nothing said, his men hold their fire.
## - Near Victor after Fei: a3_keelung.05-08 (Zhen's .07); Victor gone aboard; his men fight; put down, the
##   mission done (+5 with the Harbour Crew), the dead remembered.
## - Getting 60 m clear of his men also ends it. A load after Victor went aboard: the scene over, his men gone
##   with him. A load after the mission: nothing said, no Victor, no escort. The lines are voiced.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"
const ROAD := ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached"]

var mm : Node
var f : Node


func _load(flags: Array) -> Act3Keelung:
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
	for fl in flags:
		mm.set_flag(fl, true)
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d.evaluate()
	await wait_until(func(): return d.crew_stage != "", 15.0)
	await frames(10)
	for g in d.crew_guards + d.escort + d.guards:
		g.perception.light_override = 1.0
	return d


func _fighting(guards: Array) -> int:
	return guards.filter(func(g): return is_instance_valid(g) and !g.is_dead and g.current_mode() == "COMBAT").size()


func run() -> void:
	mm = get_node("/root/MissionManager")
	f = get_node("/root/Factions")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var d := await _load(ROAD)
	check(d != null, "Keelung loads in story mode with the road done")
	if d == null:
		return
	var p := StoryKit.player(get_tree()) as Node3D
	var c0 : PenglaiGuard = d.crew_guards[0] if d.crew_guards.size() > 0 else null
	check(mm.is_active(Act3Keelung.CREW_MISSION) and mm.is_active(Act3Keelung.AUTH_MISSION) and is_instance_valid(d.fei) and d.fei.global_position.distance_to(Act3Keelung.FEI_SPOT) < 1.0
			and d.crew_guards.size() == Act3Keelung.CREW_GUARDS.size() and c0.faction == &"harbour_crew" and c0.pass_flag == "a3_fei_met" and c0.territory == Act3Keelung.CREW_SIDE
			and c0.humanoid.catalog_id == &"character.crew_guard" and is_instance_valid(d.victor) and d.escort.size() == 3
			and d.escort.all(func(g): return g.faction == &"penglai" and g.hold_fire),
		"'The Orient Star' begun beside 'The Check': Boss Fei, %d Crew guards (orange, the stacks and quay, the pass flag); Victor with %d Penglai men held back" % [d.crew_guards.size(), d.escort.size()])

	# From the broken fence towards the office: nobody fights. Near Victor before Fei: nothing said, no fire.
	place_player(p, Vector3(116.0, 1.0, -40.0), Vector3(121.0, 1.0, -66.0))
	await seconds(3.0)
	var calm_way := _fighting(d.crew_guards)
	place_player(p, Vector3(72.0, 1.0, -236.0), Act3Keelung.VICTOR_SPOT + Vector3(0, 1.0, 0))
	await seconds(3.0)
	var held := _fighting(d.escort)
	place_player(p, Vector3(64.0, 1.0, -216.0), Vector3(64.0, 1.0, -205.0))   # 11 m in front of the Crew's quay guard
	await wait_until(func(): return _fighting(d.crew_guards) > 0, 6.0)
	var crew_at_quay := _fighting(d.crew_guards)
	check(calm_way == 0 and held == 0 and d.spoken.is_empty() and crew_at_quay > 0,
		"the way in to the office: nobody fights (%d); at Victor before Fei: nothing said, his men hold fire (%d); the Crew's guards fight a stranger on their quay (%d)" % [calm_way, held, crew_at_quay])

	# Boss Fei.
	place_player(p, Act3Keelung.FEI_SPOT + Vector3(-4.0, 1.0, 0), Act3Keelung.FEI_SPOT + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_fei_met", false), 12.0)
	var calm := await wait_until(func(): return _fighting(d.crew_guards) == 0, 6.0)
	place_player(p, Vector3(104.0, 1.0, -60.0), Vector3(104.0, 1.0, -120.0))
	await seconds(4.0)
	check(d.spoken == ["a3_keelung.03", "a3_keelung.04"] and mm.is_objective_done(Act3Keelung.CREW_MISSION, &"fei") and calm and _fighting(d.crew_guards) == 0,
		"Boss Fei: 'Everybody wants the Orient Star... I care what you pay.' (.03-.04); the Crew's guards stand down (%s) and let him walk the aisle (%d)" % [calm, _fighting(d.crew_guards)])

	# Victor.
	place_player(p, Vector3(72.0, 1.0, -236.0), Act3Keelung.VICTOR_SPOT + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_victor_met", false), 15.0)
	var lines := d.spoken.slice(d.spoken.find("a3_keelung.05"))
	var loose := await wait_until(func(): return _fighting(d.escort) > 0, 6.0)
	check(lines == ["a3_keelung.05", "a3_keelung.06", "a3_victor.01", "a3_keelung.07", "a3_keelung.08"] and !is_instance_valid(d.victor) and loose and d.crew_stage == "victor" and d.escort.all(func(g): return !g.hold_fire),
		"Victor: 'Mr. Su. At last.' ... 'You killed this city.' ... 'The city didn't cooperate.' (%s); he goes aboard (%s), his men fight (%s, stage %s, %s)"
			% [lines, !is_instance_valid(d.victor), loose, d.crew_stage, d.escort.map(func(g): return g.hold_fire)])
	var s0 : int = f.standing(&"harbour_crew")
	for g in d.escort:
		g.damageable.apply_damage(DamageInfo.new(500.0, DamageInfo.Type.BULLET, p))
	await wait_until(func(): return d.crew_stage == "crew_done", 10.0)
	check(mm.is_completed(Act3Keelung.CREW_MISSION) and mm.get_flag("a3_crew_done", false) and f.standing(&"harbour_crew") == s0 + 5 and mm.get_flag("penglai_dead_kl_vic_a", false),
		"Victor's men put down: 'The Orient Star' done, +5 with the Harbour Crew (%d to %d), the dead remembered" % [s0, f.standing(&"harbour_crew")])

	# A load after Victor went aboard, his men not yet dealt with: they are still there (WP-197; they went with him
	# until then, and a save and a load won the fight). Getting clear of them still counts.
	var d2 := await _load(ROAD + ["a3_fei_met", "a3_victor_met"])
	await seconds(2.0)
	check(d2.escort.size() == 3 and !is_instance_valid(d2.victor) and d2.spoken.is_empty(),
		"a load after Victor went aboard: his men still there (%d), nothing said (test_eft_campaign_finds: and after Zhen)" % d2.escort.size())
	place_player(find_player(), Vector3(0.0, 1.0, -22.0), Vector3(0.0, 1.0, -60.0))
	await wait_until(func(): return mm.is_completed(Act3Keelung.CREW_MISSION), 10.0)
	check(mm.is_completed(Act3Keelung.CREW_MISSION), "clear of them, the mission is done")

	# Getting clear instead: Victor's men alive, the player 60 m away.
	var d4 := await _load(ROAD + ["a3_fei_met"])
	p = StoryKit.player(get_tree()) as Node3D
	place_player(p, Vector3(72.0, 1.0, -236.0), Act3Keelung.VICTOR_SPOT + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_victor_met", false), 15.0)
	place_player(p, Act3Keelung.VICTOR_SPOT + Vector3(40.0, 1.0, 60.0), Act3Keelung.VICTOR_SPOT + Vector3(40.0, 1.0, 100.0))   # 72 m away
	await wait_until(func(): return mm.is_completed(Act3Keelung.CREW_MISSION), 10.0)
	var alive := d4.escort.filter(func(g): return is_instance_valid(g) and !g.is_dead).size()
	check(mm.is_completed(Act3Keelung.CREW_MISSION) and alive == 3, "or get clear: 60 m from Victor's men (%d alive), the mission done" % alive)

	var d3 := await _load(ROAD + ["a3_fei_met", "a3_victor_met", "a3_victor_escaped", "a3_crew_done"])
	await seconds(1.0)
	check(d3.crew_stage == "crew_done" and d3.spoken.is_empty() and !is_instance_valid(d3.victor) and d3.escort.is_empty() and d3.crew_guards.size() == Act3Keelung.CREW_GUARDS.size() and is_instance_valid(d3.fei),
		"a load after 'The Orient Star': nothing said, Fei and his guards there, no Victor, no escort")
	var voiced := ["a3_keelung.03", "a3_keelung.04", "a3_keelung.05", "a3_keelung.06", "a3_keelung.07", "a3_keelung.08"].filter(func(l): return VoiceLibrary.stream(l) == null)
	check(voiced.is_empty(), "Boss Fei's, Victor's and Zhen's lines are voiced %s" % [voiced])
	Damageable.god_mode = false
	StorySequence.fast = false
