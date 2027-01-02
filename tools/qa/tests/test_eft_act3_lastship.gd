extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 480
## Act 3 ends (Act3LastShip, mission a3_lastship; WP-082 stage 1, D-146; "The Blue Line" since WP-212).
## - Keelung, both missions done: the harbour speakers call the blue bands to the front; Zhen knows what they are; the desk, the
##   terminal's radio and the berth offer what can be done; no route may be chosen yet.
## - **Colonel Ho told:** two hundred and twelve; the terminal shut; what does one do with them? Act 3 is over.
## - **The whole island told:** Lulu; the lines scatter; two waves turn in the hall, bands on their wrists; Colonel Ho in the
##   door. A load in the middle of it begins the fight again.
## - **Nobody told:** they go aboard, and Mr. Wu waves, if he was told nothing either.
## - Boss Fei: told about his brother he owes Zhen a cabin; not told, the price is double.
## - The others' needs are said when Zhen next meets them: Captain Chen, Amy Lo. A save from before, with those heard and act 3
##   not over, still ends it. A load after: nothing said again.

const KEELUNG := "res://game/world/regions/keelung/keelung_region.tscn"
const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const KEELUNG_DONE := ["a1_done", "a2_done", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached",
	"a3_ho_met", "a3_ho_pass", "a3_wu_met", "a3_wu_nothing", "a3_berth_seen", "a3_authority_done", "a3_fei_met", "a3_victor_met", "a3_victor_escaped", "a3_crew_done"]
const TAMSUI_DONE := ["a1_done", "a2_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat", "a3_done"]

var mm : Node
var k : Act3Keelung
var p : Node3D


func _load(scene: String, root_name: String, flags: Array) -> void:
	CogitoSceneManager.start_new_game(scene)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene(root_name, 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in flags:
		mm.set_flag(f, true)
	p = StoryKit.player(get_tree()) as Node3D


## Keelung with the speakers just heard.
func _called(more := []) -> void:
	await _load(KEELUNG, "KeelungRegion", KEELUNG_DONE + more)
	k = get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	k.evaluate()
	await wait_until(func(): return k.line != null and k.line.open(), 25.0)


func run() -> void:
	mm = get_node("/root/MissionManager")
	var routes := get_node("/root/Routes")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true

	# Colonel Ho.
	await _called()
	check(mm.is_active(Act3LastShip.MISSION) and k.spoken == ["a3_lastship.01", "a3_line.pa", "a3_line.zhen_1"] and !routes.can_choose() and k.desk.interaction_text.begins_with("Tell Colonel Ho")
			and k.line.radio.interaction_text.begins_with("Call Lulu") and k.line.bollard.interaction_text.begins_with("Say nothing"),
		"'Blue bands to the front of the line.' Zhen knows; the desk, the radio and the berth each offer something; no route chosen yet")
	k.check()
	await wait_until(func(): return mm.get_flag("a3_done", false), 15.0)
	check(mm.get_flag("a3_line_ho", false) and k.spoken.has("a3_line.ho_2") and k.spoken.has("a3_line.ho_4") and k.spoken.has("a3_line.ho_5") and mm.is_completed(Act3LastShip.MISSION) and routes.can_choose()
			and !k.line.open() and !k.line.radio.interaction_text.begins_with("Call"),
		"Colonel Ho told: 'Two hundred and twelve.' He shuts them in: 'What does one do with them?' Act 3 is over, the route choice open")
	place_player(p, Act3Keelung.FEI_SPOT + Vector3(-3.0, 1.0, 0), Act3Keelung.FEI_SPOT + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_fei_price", false), 12.0)
	check(k.spoken.has("a3_lastship.02"), "Boss Fei, next time: 'The price just went up.' (.02)")

	# The whole island.
	await _called(["a3_fei_price", "a3_kuan_told"])
	place_player(p, BlueLine.RADIO + Vector3(0, -0.3, 2.0), BlueLine.RADIO)
	k.line.use_radio()
	await wait_until(func(): return k.line.wave == 0 and k.line.turned.size() == 4, 25.0)
	var banded := k.line.turned.all(func(i): return i.get_node(^"Model/Humanoid").visual.socket(&"hand_l").get_node_or_null(^"Band") != null)
	check(mm.get_flag("a3_line_island", false) and k.spoken.has("a3_line.lulu_2") and k.spoken.has("a3_line.zhen_3") and banded and !mm.get_flag("a3_done", false),
		"the whole island told, over the terminal's radio; four of them turn in the hall, bands on their wrists")
	await _put_down(0)
	await wait_until(func(): return k.line.wave == 1 and k.line.turned.size() == 10, 10.0)
	check(k.line.turned.size() == 10, "and six more")
	await _put_down(1)
	await wait_until(func(): return is_instance_valid(k.ho) and k.ho.global_position.distance_to(Vector3(-110.0, 0, -123.5)) < 2.0, 20.0)
	place_player(p, k.ho.global_position + Vector3(0, 1.0, -3.0), k.ho.global_position + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_done", false), 15.0)
	check(k.spoken.has("a3_line.ho_7") and mm.get_flag("a3_line_done", false) and mm.get_flag("a3_done", false), "Colonel Ho in the door: 'I would have asked you to wait until morning.' Act 3 is over")
	await seconds(0.5)
	k.pay_fei()
	await seconds(0.4)
	check(mm.get_flag("a4_fei_paid", false) and k.spoken.has("a4_freighter.told"), "Boss Fei, told about his brother: the cabin is paid for")

	# A load in the middle of the fight.
	await _load(KEELUNG, "KeelungRegion", KEELUNG_DONE + ["a3_ho_announce", "a3_line_decided", "a3_line_island"])
	place_player(p, Vector3(-110.0, 1.0, -140.0), Vector3(-90.0, 1.0, -150.0))
	k = get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	k.evaluate()
	await wait_until(func(): return k.line != null and k.line.wave == 0 and k.line.turned.size() == 4, 20.0)
	check(k.line.turned.size() == 4 and k.spoken.is_empty() and k.line.long_line.is_empty(), "a load in the middle of it: the hall is empty but for them")

	# Nobody.
	await _called(["a3_kuan_untold"])
	k.line.use_berth()
	await wait_until(func(): return mm.get_flag("a3_done", false), 20.0)
	check(mm.get_flag("a3_line_nobody", false) and k.spoken.has("a3_line.wu_wave") and k.spoken.has("a3_line.zhen_5") and k.line.short_line.is_empty() and k.line.wu == null,
		"nobody told: they go aboard. 'See you in Okinawa, Zhen!'")
	place_player(p, Act3Keelung.FEI_SPOT + Vector3(-3.0, 1.0, 0), Act3Keelung.FEI_SPOT + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_fei_price", false), 12.0)
	StoryKit.give(get_tree(), &"suppressant", 3)
	k.pay_fei()
	await wait_until(func(): return k.box != null, 8.0)
	await frames(4)
	k.box.dialogue.choose(2)
	await seconds(0.6)
	var three : bool = !mm.get_flag("a4_fei_paid", false) and StoryKit.count(get_tree(), &"suppressant") == 3
	StoryKit.give(get_tree(), &"suppressant", 1)
	k.pay_fei()
	await wait_until(func(): return k.box != null, 8.0)
	await frames(4)
	k.box.dialogue.choose(2)
	await seconds(0.6)
	check(k.spoken.has("a4_freighter.untold") and three and mm.get_flag("a4_fei_paid", false) and StoryKit.count(get_tree(), &"suppressant") == 0, "Boss Fei, not told: 'You looked at his wrist, that day.' Four doses, not two")

	# The others, when he next meets them.
	await _load(TAMSUI, "TamsuiRegion", TAMSUI_DONE)
	var t := get_tree().get_first_node_in_group(&"act3_tamsui") as Act3Tamsui
	t.evaluate()
	await wait_until(func(): return t.stage == "done", 15.0)
	place_player(p, t.chen.global_position + Vector3(2.5, 1.0, 1.0), t.chen.global_position + Vector3(0, 1.0, 0))
	await wait_until(func(): return mm.get_flag("a3_chen_pump", false), 12.0)
	check(t.spoken == ["a3_lastship.03"], "Captain Chen, after act 3: 'One more part. The fuel pump.' (%s)" % [t.spoken])

	# A save from before WP-212: the four half heard, act 3 not over.
	await _called(["a3_fei_price", "a3_chen_pump"])
	k.line.tell_ho()
	await wait_until(func(): return mm.get_flag("a3_done", false), 15.0)
	check(mm.get_flag("a3_done", false), "an older save in the middle of it ends act 3 the new way")
	# KI-138: Routes begins "Papers for the Ship" too, and when it came before the harbour's own look there was no infirmary until the next load.
	mm.start(Act3Keelung.PAPERS_MISSION)
	await seconds(2.0)
	check(mm.is_active(Act3Keelung.PAPERS_MISSION) and is_instance_valid(k.night) and is_instance_valid(k.night.maya) and String(k.desk.interaction_text).contains("papers"),
		"whoever begins 'Papers for the Ship' first: Maya and her nine beds are there, and the Colonel can be asked")

	# A load after: nothing again.
	await _load(KEELUNG, "KeelungRegion", KEELUNG_DONE + ["a3_ho_announce", "a3_line_decided", "a3_line_ho", "a3_line_done", "a3_fei_price", "a3_chen_pump", "a3_amy_runway", "a3_done"])
	var k2 := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	k2.evaluate()
	await seconds(3.0)
	check(k2.spoken.is_empty() and !mm.is_active(Act3LastShip.MISSION), "a load after act 3: nothing said again")
	Damageable.god_mode = false
	StorySequence.fast = false


func _put_down(w: int) -> void:
	var t0 := Time.get_ticks_msec()
	while k.line.wave == w and k.line.turned.any(func(i): return is_instance_valid(i) and !i.is_dead) and Time.get_ticks_msec() - t0 < 20000:
		for i in k.line.turned:
			if is_instance_valid(i) and !i.is_dead:
				i.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
		await frames(5)
