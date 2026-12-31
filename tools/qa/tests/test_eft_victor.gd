extends "res://tools/qa/test_case.gd"
## WP-082 stage 5b: Victor's offer and his fate (LastNight; D-153). At Tamsui at night, the boat chosen and ready.
## - Ko dead: Victor by the SUV; far off, no offer; close: his offer (.06), how many days he has (WP-212: Dr. Lin on the phone, or
##   from his car if Zhen gave her up), and four choices.
## - The deal: .deal, a4_victor_deal, Victor and the SUV gone, no evidence 4; the night over, the mission done.
## - Kill him: Victor dead, evidence 4.
## - Leave him: .left, three infected come for him, evidence 4.
## - Colonel Ho: refused without the evidence (offered again on return); with it: .arrest, Ho's .arrest_ho, evidence 4.
## - No answer in LastNight.TURN_AFTER seconds: he breaks off, falls, and gets up as something else (a4_victor_turned); his orders in the car.
##   Handed over, he is given a dose of Zhen's.
## - Walking away from the box: offered again (without the counting). A load before the choice: Victor comes again the next night, without Ko.
## - After any fate the boat no longer waits on the night.

const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const FLAGS := ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_industrial_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done",
	"a3_chen_joined", "a3_route_boat", "a3_authority_done", "a3_fei_met", "a3_done", "a4_papers_done", "a4_freighter_done", "a4_plane_done", "a4_stay_done",
	"a4_way_out", "a4_mum_called"]

var mm : Node
var ln : Node
var routes : Node


func _load(extra := []) -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAMSUI)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("TamsuiRegion", 120.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in FLAGS + extra:
		mm.set_flag(f, true)
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(22.0)


## The strike (and Ko down unless he is already): Victor waiting.
func _to_victor() -> void:
	for k in 60:
		ln.check()
		if ln.state == "strike" or ln.state == "victor":
			break
		await seconds(0.5)
	if ln.state == "strike" and is_instance_valid(ln.ko):
		ln.ko.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	await wait_until(func(): return ln.state == "victor" and is_instance_valid(ln.victor), 5.0)
	await frames(10)


## Zhen walks up to Victor; the offer is made; [param pick] chosen (or -1: the box closed).
func _offer(pick: int) -> void:
	var p := StoryKit.player(get_tree()) as Node3D
	place_player(p, ln.victor.global_position + Vector3(3.0, 0.5, 0.0), ln.victor.global_position + Vector3(0, 1.5, 0))
	await frames(5)
	ln.check()
	await wait_until(func(): return ln.box != null, 8.0)
	if ln.box == null:
		return
	if pick < 0:
		ln.box.dialogue.end()
	else:
		ln.box.dialogue.choose(pick)
	await seconds(0.5)


func _done() -> bool:
	_env_dawn()
	var ok : bool = mm.get_flag("a4_victor_done", false) and mm.get_flag("a4_last_night_done", false) and ln.state == "done" and mm.is_completed(LastNight.MISSION) \
		and !routes.departure_gap(&"boat").contains("last night")
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(22.0)
	return ok


func _env_dawn() -> void:
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(4.5)


func run() -> void:
	mm = get_node("/root/MissionManager")
	ln = get_node("/root/LastNight")
	routes = get_node("/root/Routes")
	LastNight.auto = false
	StorySequence.fast = true
	Damageable.god_mode = true

	# The deal.
	await _load()
	await _to_victor()
	ln.check()
	var far_quiet : bool = ln.box == null and !ln.spoken.has("a4_last_night.06")
	await _offer(0)
	await wait_until(func(): return ln.state == "done", 5.0)
	await frames(10)
	check(far_quiet and ln.spoken.has("a4_last_night.06") and ln.spoken.has("a4_last_night.deal") and mm.get_flag("a4_victor_deal", false)
			and !mm.get_flag("a4_evidence_4", false) and !is_instance_valid(ln.victor) and !is_instance_valid(ln.vehicle) and _done(),
		"the deal: no offer from afar; close, .06 and the choice; .deal, Victor and the SUV gone, no evidence 4; the night over, the mission done")

	# Kill him; walking away from the box first.
	await _load()
	await _to_victor()
	await _offer(-1)
	var again : bool = ln.state == "victor" and !ln._offering
	await _offer(1)
	await wait_until(func(): return ln.state == "done", 5.0)
	var dead : bool = is_instance_valid(ln.victor) and ln.victor.damageable.is_dead
	check(ln.spoken.count("a4_victor.lin_phone") == 1 and ln.spoken.count("a4_victor.05") == 1 and ln.spoken.count("a4_victor.06") == 2, "he counts once: Dr. Lin on the phone; the second time he only says to be quick")
	check(again and mm.get_flag("a4_victor_killed", false) and dead, "the box closed: offered again; then kill him: Victor dead")
	check(mm.get_flag("a4_evidence_4", false) and !mm.get_flag("a4_victor_deal", false) and _done(), "killed: evidence 4 taken; the night over")

	# Leave him to the infected.
	await _load()
	await _to_victor()
	await _offer(2)
	await wait_until(func(): return ln.state == "done", 8.0)
	check(ln.spoken.has("a4_last_night.left") and mm.get_flag("a4_victor_left", false) and ln.left_infected.size() == 3 and mm.get_flag("a4_evidence_4", false) and _done(),
		"left to the infected: .left, three infected come for him, evidence 4; the night over")

	# Colonel Ho: without the evidence, then with it.
	await _load()
	await _to_victor()
	await _offer(3)
	var refused : bool = ln.state == "victor" and !mm.get_flag("a4_victor_arrested", false)
	StoryKit.give(get_tree(), &"suppressant", 1)
	for f in LastNight.EVIDENCE:
		mm.set_flag(f, true)
	await _offer(3)
	await wait_until(func(): return ln.state == "done", 8.0)
	check(refused and StoryKit.count(get_tree(), &"suppressant") == 0 and ln.spoken.has("a4_last_night.arrest") and ln.spoken.has("a4_last_night.arrest_ho") and mm.get_flag("a4_victor_arrested", false)
			and mm.get_flag("a4_evidence_4", false) and _done(),
		"Colonel Ho: refused without the evidence; with it, .arrest and Ho's .arrest_ho, evidence 4; the night over")

	# Too long.
	await _load(["a2_lin_given"])
	await _to_victor()
	var pl := StoryKit.player(get_tree()) as Node3D
	place_player(pl, ln.victor.global_position + Vector3(3.0, 0.5, 0.0), ln.victor.global_position + Vector3(0, 1.5, 0))
	ln.check()
	await wait_until(func(): return ln.box != null, 8.0)
	var from_car : bool = ln.spoken.has("a4_victor.lin_car") and !ln.spoken.has("a4_victor.lin_phone")
	for k in LastNight.TURN_AFTER + 2:
		ln.check()
	await wait_until(func(): return is_instance_valid(ln.turned), 15.0)
	var up : bool = is_instance_valid(ln.turned) and ln.box == null and ln.victor == null and ln.state == "turning" and !mm.get_flag("a4_victor_done", false)
	if is_instance_valid(ln.turned):
		ln.turned.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	await wait_until(func(): return ln.state == "done", 10.0)
	check(from_car and up and ln.spoken.has("a4_victor.07") and mm.get_flag("a4_victor_turned", false) and mm.get_flag("a4_evidence_4", false) and _done(),
		"Dr. Lin from the back of his car; no answer for a minute: he turns in the middle of a sentence; put down, his orders are in the car, and the night is over")

	# A load before the choice: Victor again, without Ko.
	await _load(["a4_ko_down", "a4_last_night_started", "penglai_dead_ln_ko"])
	await _to_victor()
	check(ln.state == "victor" and is_instance_valid(ln.victor) and ln.ko == null and !mm.get_flag("a4_last_night_done", false),
		"a load before the choice: the SUV and Victor come again the next night, without Ko")
	routes.reset()
	ln.reset()
	LastNight.auto = true
	Damageable.god_mode = false
	StorySequence.fast = false
