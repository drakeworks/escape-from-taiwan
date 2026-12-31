extends "res://tools/qa/test_case.gd"
## WP-081 stage 1: the Port Authority (Act3Keelung; D-142).
## - Story mode, the road done: mission a3_authority begun; Colonel Ho at his desk by the gate, the check, six
##   Port Authority guards inside the wall (faction port_authority, their own uniform, the Authority's side as territory, the
##   pass flag).
## - Near Ho: a3_keelung.01; the gate objective done.
## - Before the check: a guard fights the player who comes in; outside the wall, nobody does.
## - The check: refused with a fever; passed with a suppressant (a3_keelung.02); the guards stand down and let
##   the player be in the yard.
## - The berth: the mission done, +10 with the Port Authority.
## - A guard hurt: provoked, -10; killed: -15, and it is not placed again on a load. A load after the mission:
##   nothing said again. The lines are voiced.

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
	await wait_until(func(): return d.stage.begins_with("authority"), 15.0)
	await frames(10)
	return d


func _fighting(guards: Array) -> int:
	return guards.filter(func(g): return is_instance_valid(g) and g.current_mode() == "COMBAT").size()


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
	var g0 : PenglaiGuard = d.guards[0] if d.guards.size() > 0 else null
	check(d.stage == "authority" and mm.is_active(Act3Keelung.AUTH_MISSION) and is_instance_valid(d.ho) and d.ho.global_position.distance_to(Act3Keelung.HO_SPOT) < 1.0
			and is_instance_valid(d.desk) and d.guards.size() == Act3Keelung.PORT_GUARDS.size() and g0 != null and g0.faction == &"port_authority"
			and g0.pass_flag == "a3_ho_pass" and g0.territory == Act3Keelung.AUTHORITY_SIDE and g0.humanoid.catalog_id == &"character.port_guard",
		"'The Check' begun: Colonel Ho at his desk, the check, %d Port Authority guards (their own uniform, the Authority's side, the pass flag)" % d.guards.size())
	for g in d.guards:
		g.perception.light_override = 1.0

	# Outside the wall in sight of the gate: nobody fights. Near Ho: his warning.
	place_player(p, Vector3(-104.0, 1.0, -8.0), Vector3(-104.0, 1.0, -30.0))
	await wait_until(func(): return d.spoken.has("a3_keelung.01"), 10.0)
	await seconds(2.0)
	check(d.spoken == ["a3_keelung.01"] and mm.get_flag("a3_ho_met", false) and mm.is_objective_done(Act3Keelung.AUTH_MISSION, &"gate") and _fighting(d.guards) == 0,
		"at the gate: 'Halt. Port Authority. Everyone goes through the check.' (a3_keelung.01); outside the wall nobody fights (%d)" % _fighting(d.guards))

	# Inside without the check: the gate's guards fight.
	place_player(p, Vector3(-104.0, 1.0, -18.5), Vector3(-104.0, 1.0, -30.0))   # just through the gate, in front of its guards
	var fought := await wait_until(func(): return _fighting(d.guards) > 0, 8.0)
	check(fought, "inside the wall without the check: the guards fight (%d)" % _fighting(d.guards))
	place_player(p, Vector3(-96.0, 1.0, -9.0), Vector3(-94.0, 1.0, -13.0))
	await seconds(1.0)

	# The check: a fever, then a suppressant.
	var inf := p.get_node(^"Infection") as Infection
	inf.add_exposure(60.0)
	var stage_now := inf.stage
	d.check()
	await seconds(0.5)
	var refused : bool = !mm.get_flag("a3_ho_pass", false) and !d.passes_check()
	inf.status_effects().add(&"suppressant", 600.0)
	d.check()
	await wait_until(func(): return d.spoken.has("a3_keelung.02"), 10.0)
	check(stage_now >= 2 and refused and mm.get_flag("a3_ho_pass", false) and d.spoken.has("a3_keelung.02") and mm.is_objective_done(Act3Keelung.AUTH_MISSION, &"check"),
		"the check: refused with a fever (stage %d); passed with a suppressant: 'Places on the ship are limited.' (a3_keelung.02)" % stage_now)
	var calm := await wait_until(func(): return _fighting(d.guards) == 0, 6.0)
	place_player(p, Vector3(-86.0, 1.0, -60.0), Vector3(-86.0, 1.0, -30.0))
	await seconds(4.0)
	check(calm and _fighting(d.guards) == 0, "through the check: the guards stand down (%s) and let him walk the yard (%d fighting)" % [calm, _fighting(d.guards)])

	# WP-212: why he checks; the two lines in the terminal; Mr. Wu.
	await wait_until(func(): return d.spoken.has("a3_ho.02"), 10.0)
	var band : Node = d.line.wu.get_node(^"Model/Humanoid").visual.socket(&"hand_l").get_node_or_null(^"Band") if d.line.wu else null
	check(d.spoken.has("a3_ho.01") and d.line.long_line.size() == BlueLine.LONG.size() and d.line.short_line.size() == BlueLine.SHORT.size() and band != null,
		"two hundred and twelve people on a ferry; a long line and a short one in the terminal, blue bands on the short one's wrists")
	StoryKit.give(get_tree(), &"suppressant", 2)
	place_player(p, BlueLine.WU + Vector3(-2.5, 1.0, 2.0), BlueLine.WU + Vector3(0, 1.0, 0))
	await wait_until(func(): return d.line.box != null and DialogueBox.current(get_tree()) != null, 12.0)
	await frames(4)
	var offered : Array = DialogueBox.current(get_tree()).choice_texts() if DialogueBox.current(get_tree()) else []
	if !offered.is_empty():
		DialogueBox.current(get_tree()).dialogue.choose(0)
	await wait_until(func(): return mm.get_flag("a3_wu_met", false), 12.0)
	check(offered.size() == 3 and mm.get_flag("a3_wu_dose", false) and StoryKit.count(get_tree(), &"suppressant") == 1 and d.spoken.has("a3_wu.05") and mm.is_objective_done(Act3Keelung.AUTH_MISSION, &"queue"),
		"Mr. Wu, cured, eight days ago: Zhen tells him and gives him a dose. 'A week is a lot, when you know it's a week.'")
	await wait_until(func(): return d.line.wu.global_position.distance_to(BlueLine.WU_ASIDE) < 1.5, 20.0)
	check(d.line.wu.global_position.distance_to(BlueLine.WU_ASIDE) < 1.5, "he steps out of the line")

	# The berth.
	var before : int = f.standing(&"port_authority")
	place_player(p, Act3Keelung.BERTH_SPOT + Vector3(0, 1.0, 4.0), Act3Keelung.BERTH_SPOT + Vector3(0, 1.0, -10.0))
	await wait_until(func(): return d.stage == "authority_done", 10.0)
	check(mm.is_completed(Act3Keelung.AUTH_MISSION) and mm.get_flag("a3_authority_done", false) and f.standing(&"port_authority") == before + 10 and d.stage == "authority_done",
		"the berth: 'The Check' done, +10 with the Port Authority (%d to %d)" % [before, f.standing(&"port_authority")])

	# A guard hurt, then killed.
	var g : PenglaiGuard = null
	for x in d.guards:
		if x.save_id == "kl_pa_berth":
			g = x
	var s0 : int = f.standing(&"port_authority")
	g.damageable.apply_damage(DamageInfo.new(5.0, DamageInfo.Type.BULLET, p))
	var provoked := await wait_until(func(): return g.current_mode() == "COMBAT", 5.0)
	var s1 : int = f.standing(&"port_authority")
	g.damageable.apply_damage(DamageInfo.new(500.0, DamageInfo.Type.BULLET, p))
	await frames(5)
	check(provoked and g.provoked and s1 == s0 - 10 and g.is_dead and f.standing(&"port_authority") == s1 - 15 and mm.get_flag("penglai_dead_kl_pa_berth", false),
		"a guard hurt: it fights back, -10 (%d); killed: -15 (%d), remembered" % [s1, f.standing(&"port_authority")])

	var d2 := await _load(ROAD + ["a3_ho_met", "a3_ho_pass", "a3_berth_seen", "a3_authority_done", "a3_wu_met", "a3_wu_dose", "penglai_dead_kl_pa_berth"])
	await seconds(1.0)
	check(d2.stage == "authority_done" and d2.spoken.is_empty() and d2.guards.size() == Act3Keelung.PORT_GUARDS.size() - 1 and is_instance_valid(d2.ho),
		"a load after 'The Check': nothing said, Ho at his desk, the dead guard gone (%d guards)" % d2.guards.size())
	check(VoiceLibrary.stream("a3_keelung.01") != null and VoiceLibrary.stream("a3_keelung.02") != null, "Colonel Ho's two lines are voiced")
	Damageable.god_mode = false
	StorySequence.fast = false
