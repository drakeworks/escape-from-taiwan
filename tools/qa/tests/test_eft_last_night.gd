extends "res://tools/qa/test_case.gd"
## WP-082 stage 5a: the last night (LastNight, mission a4_last_night; D-152). At Tamsui, story mode, the boat chosen.
## - The chosen route not ready: nothing. Ready: "One way out" (a4_last_night.01) once; by day, no strike.
## - At night: Commander Ko and four guards 28-42 m away on the navigation mesh, blue bands on their wrists, their fire held (WP-212);
##   "The Last Night" begun; no route leaves before it is over.
## - They walk up and stop; Ko speaks first (.02-.03); without a band to show it is a fight (.04). A third of his health left: .05;
##   dead: a4_ko_down; Victor steps out and the team holds its fire; the night is not over until Victor's fate (test_eft_victor).
## - With A-Ming's band: asked how long he has worn his, Ko fights all the same (a4_ko.02); with the trial schedule too he asks
##   Victor, counts, and takes his men away (a4_ko_left): Victor alone. A load then: Victor alone. A shot during the talk: a fight.
## - A load mid-strike: it comes again the next night. Free roam: never.

const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const FLAGS := ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_industrial_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done",
	"a3_chen_joined", "a3_route_boat", "a3_authority_done", "a3_fei_met", "a3_done", "a4_papers_done", "a4_freighter_done", "a4_plane_done", "a4_stay_done", "a4_mum_called"]

var mm : Node
var ln : Node
var routes : Node


func _load(story := true) -> void:
	GameMode.set_mode(GameMode.Mode.STORY if story else GameMode.Mode.FREE_ROAM)
	CogitoSceneManager.start_new_game(TAMSUI)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("TamsuiRegion", 120.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in FLAGS:
		mm.set_flag(f, true)


## Checks as the autoload would, once a second, until the strike comes (the navigation mesh may still be baking).
func _until_strike() -> void:
	for k in 60:
		ln.check()
		if ln.state == "strike":
			return
		await seconds(0.5)


func _env() -> Node:
	return get_tree().get_first_node_in_group(&"environment_controller")


## A fresh night with [param extra] flags.
func _again(extra: Array) -> void:
	await _load()
	ln.reset()
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	for f in extra + ["a4_way_out"]:
		mm.set_flag(f, true)
	_env().set_time_of_day(22.0)


func _stand_before_ko() -> void:
	place_player(StoryKit.player(get_tree()), ln.ko.global_position + Vector3(6.0, 0.5, 0.0), ln.ko.global_position + Vector3(0, 1.5, 0))


## Up to Ko's question with [param extra] flags, and [param pick] for an answer. False if he never asked.
func _parley(extra: Array, pick: int) -> bool:
	await _again(extra)
	await _until_strike()
	await frames(10)
	_stand_before_ko()
	ln.check()
	await wait_until(func(): return ln.box != null, 8.0)
	if ln.box == null:
		return false
	ln.box.dialogue.choose(pick)
	await wait_until(func(): return !ln.parley, 8.0)
	return true


func run() -> void:
	mm = get_node("/root/MissionManager")
	ln = get_node("/root/LastNight")
	routes = get_node("/root/Routes")
	LastNight.auto = false
	StorySequence.fast = true
	Damageable.god_mode = true

	await _load()
	_env().set_time_of_day(12.0)
	routes.commit(&"boat")
	ln.check()
	var not_ready : bool = !mm.get_flag("a4_way_out", false) and ln.state == ""
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	ln.check()
	await frames(5)
	ln.check()
	ln.check()
	await frames(5)
	check(not_ready and mm.get_flag("a4_way_out", false) and ln.spoken.count("a4_last_night.01") == 1 and ln.state == "" and ln.ko == null,
		"the boat not ready: nothing; ready: 'One way out' once; by day, no strike")

	_env().set_time_of_day(22.0)
	await _until_strike()
	await frames(10)
	var p := StoryKit.player(get_tree()) as Node3D
	var d : float = ln.ko.global_position.distance_to(p.global_position) if is_instance_valid(ln.ko) else -1.0
	var hostile := 0
	for g in [ln.ko] + ln.team:
		if is_instance_valid(g) and g.faction == &"penglai" and g.hold_fire and !g.provoked and g.humanoid.visual.socket(&"hand_l").get_node_or_null(^"Band") != null:
			hostile += 1
	_env().set_time_of_day(4.5)   # the tide in, still night: only the last night holds the boat
	var gap : String = routes.departure_gap(&"boat")
	_env().set_time_of_day(22.0)
	await seconds(2.0)   # they have stood up and set off: none thrown about by the SUV
	var on_ground := 0
	for g in [ln.ko] + ln.team:
		if is_instance_valid(g) and absf(g.global_position.y - p.global_position.y) < 3.0:
			on_ground += 1
	check(ln.state == "strike" and is_instance_valid(ln.ko) and ln.team.size() == 4 and hostile == 5 and on_ground == 5 and is_instance_valid(ln.vehicle) and d >= LastNight.SPAWN_MIN - 1.0 and d <= LastNight.SPAWN_MAX + 1.0
			and mm.is_active(LastNight.MISSION) and gap.contains("last night"),
		"at night: Ko and four guards %.0f m away, their fire held, a band on every wrist, on their feet beside their SUV; 'The Last Night' begun; the boat waits on it (\"%s\")" % [d, gap])

	place_player(p, ln.ko.global_position + Vector3(6.0, 0.5, 0.0), ln.ko.global_position + Vector3(0, 1.5, 0))
	await frames(5)
	ln.check()
	await wait_until(func(): return !ln.parley, 8.0)
	var fights := 0
	for g in [ln.ko] + ln.team:
		if is_instance_valid(g) and g.provoked and !g.hold_fire:
			fights += 1
	var talk : bool = ln.spoken.has("a4_last_night.02") and ln.spoken.has("a4_last_night.03") and ln.spoken.has("a4_last_night.04") and fights == 5
	ln.ko.damageable.apply_damage(DamageInfo.new(ln.ko.health.value_max * 0.75, DamageInfo.Type.ENVIRONMENTAL))
	ln.check()
	await seconds(0.5)
	var hurt : bool = ln.spoken.has("a4_last_night.05")
	ln.ko.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	await frames(10)
	_env().set_time_of_day(4.5)
	var gap2 : String = routes.departure_gap(&"boat")
	var holding := 0
	for g in ln.team:
		if is_instance_valid(g) and g.hold_fire:
			holding += 1
	check(talk and hurt and mm.get_flag("a4_ko_down", false) and ln.state == "victor" and is_instance_valid(ln.victor) and holding == ln.team.size()
			and !mm.get_flag("a4_last_night_done", false) and gap2.contains("last night"),
		"Ko close: his words; a third of his health: .05; dead: Victor steps out, his men hold their fire; the night not over yet (stage 5b, test_eft_victor)")

	# A load mid-strike.
	await _load()
	_env().set_time_of_day(22.0)
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	await _until_strike()
	await frames(10)
	var first : bool = ln.state == "strike" and is_instance_valid(ln.ko)
	await _load()
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	mm.set_flag("a4_way_out", true)
	_env().set_time_of_day(22.0)
	ln.check()
	var gone_state : String = ln.state
	await _until_strike()
	await frames(10)
	check(first and is_instance_valid(ln.ko) and ln.state == "strike" and !mm.get_flag("a4_ko_down", false),
		"a load mid-strike: the strike gone with its scene, it comes again the next night (first check after the load: '%s')" % gone_state)

	# What was being said when the load came must not go on after it (0257: Ko's men, on their way out of the night before, took the new Ko with them).
	var went := [false, false]
	var words := func(i: int): await ln._say_wait([0.2]); went[i] = true
	words.call(0)
	await seconds(1.5)
	words.call(1)
	await get_tree().process_frame
	ln._scene = null   # (as after a load: another scene than the one it knew)
	ln.check()
	await seconds(2.5)
	check(went[0] and !went[1], "a wait that outlives its scene never comes back (%s)" % [went])

	# What Zhen can show him.
	var got := await _parley(["a3_blue_band"], 0)
	check(got and ln.spoken.has("a4_ko.02") and !ln.parley and ln.state == "strike" and !mm.get_flag("a4_ko_left", false) and ln.ko.provoked, "A-Ming's band alone: 'that proves he is dead', and a fight")
	got = await _parley(["a3_blue_band", "a2_evidence_3"], 1)
	check(got and ln.spoken.has("a4_last_night.04") and !ln.spoken.has("a4_ko.01") and ln.ko.provoked, "nothing said: a fight")
	got = await _parley(["a3_blue_band", "a2_evidence_3"], 0)
	var men : Array = ln.team.duplicate()
	await wait_until(func(): return ln.state == "victor", 8.0)
	check(got and ln.spoken.has("a4_ko.03") and ln.spoken.has("a4_ko.victor_1") and ln.spoken.has("a4_ko.06") and mm.get_flag("a4_ko_left", false) and mm.get_flag("a4_ko_down", false)
			and mm.is_objective_done(LastNight.MISSION, &"ko") and ln.state == "victor" and is_instance_valid(ln.victor) and ln.ko == null and !mm.get_flag("penglai_dead_ln_ko", false),
		"the band and the schedule: Ko asks what happens on day ten, and the rifles go down; Victor alone")
	await wait_until(func(): return men.all(func(g): return !is_instance_valid(g)), 70.0)
	check(men.size() == 4 and men.all(func(g): return !is_instance_valid(g)), "they have walked off")
	await _again(["a4_ko_left", "a4_ko_down", "a4_last_night_started"])
	await wait_until(func(): ln.check(); return ln.state == "victor", 40.0)
	check(ln.state == "victor" and ln.ko == null and ln.team.is_empty() and is_instance_valid(ln.vehicle), "a load then: Victor comes, and nobody with him")
	await _again(["a3_blue_band", "a2_evidence_3"])
	await _until_strike()
	await frames(10)
	_stand_before_ko()
	ln.check()
	await wait_until(func(): return ln.box != null, 8.0)
	var asked : bool = ln.box != null
	ln.team[0].damageable.apply_damage(DamageInfo.new(5.0, DamageInfo.Type.BULLET))
	ln.check()
	await seconds(0.5)
	check(asked and !ln.parley and ln.box == null and ln.ko.provoked and !mm.get_flag("a4_ko_left", false), "a shot while he waits for the answer is the answer")

	await _load(false)
	_env().set_time_of_day(22.0)
	ln.reset()
	ln.check()
	check(ln.state == "" and ln.ko == null, "free roam: no strike")
	routes.reset()
	ln.reset()
	LastNight.auto = true
	Damageable.god_mode = false
	StorySequence.fast = false
	GameMode.set_mode(GameMode.Mode.STORY)
