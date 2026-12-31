extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-213: the short scenes between the big ones ([SmallScenes]) and what they leave at home ([HomeThings]).
## - Act 1: the cup with the tape, the green oil (Uncle Kao comes up for it, and goes down again unseen), the sleeves, the broken stool ("Somebody
##   passed."), another stool. After the hospital: whose shift it was, the red thread (Jun alive); the day without a kitchen, Jun's place (Jun dead).
##   Dr. Lin washes up.
## - None while a big scene runs or somebody is after Zhen; walked away from, a scene is played again; a big scene cuts it short; each once.
## - Uncle Kao: silent since the raid until he has said it; not "Nobody passes!" again before Old Lu's Post; what one can ask of him; beside Zhen in
##   another region once he can leave.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const ACT1 := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done"]
const ACT2 := ["a1_tower_done", "a1_radio_done", "a1_done", "a2_daan_done", "a2_studio_met", "a2_studio_done", "a2_maya_met", "a2_raid_won", "a2_maya_joined", "a2_bea_known", "a2_market_done", "a2_hospital_done"]

var mm : Node
var region : TaipeiRegion
var s : SmallScenes
var p : Node3D
var sh : SafehouseInterior


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


## Looks round until [param id] has been played (or [param seconds] have gone by).
func _until(id: StringName, seconds_ := 25.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !s.played.has(id) and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(2.0)
		await frames(3)
	return s.played.has(id)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	region = await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null and region.small != null, "Taipei loads, with its small scenes")
	if region == null:
		return
	await frames(20)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	sh = region.find_child("XinyiSouth", true, false).get("safehouse")
	for f in ACT1:
		mm.set_flag(f, true)
	mm.complete(XinyiSouth.FIRST_MISSION, true) if mm.is_active(XinyiSouth.FIRST_MISSION) else null
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._place_people()
	a1._update_kao()
	region.get_node("Lighting").call("set_time_of_day", 12.0)
	await frames(20)
	await _act1(a1)
	await _after_the_raid(a1)
	await _jun_alive()
	await _jun_dead()
	await _lin()
	await _along()
	Damageable.god_mode = false
	StorySequence.fast = false


func _act1(a1: Act1Director) -> void:
	check(s.things.there.has("cup") and s.things.there["cup"].global_position.y > sh.level(3) + 0.6, "his cup stands on the kitchen's board, the tape round it (%s)" % [s.things.there.keys()])
	# Not before its time: two minutes after Ah-Hui moved in.
	_to(sh.flat_point(1.6, 3.6))
	for i in 6:
		s.tick(2.0)
	check(s.played.is_empty(), "too early for the cup (%s)" % [s.played])
	s._clock += 130.0
	# Kao comes up for his tea first (the oil, and he is wanted for it).
	var ok := await _until(&"a1_cup")
	check(ok and mm.get_flag("a1_cup_seen", false) and s.spoken.slice(0, 5) == ["a1_cup.01", "a1_cup.02", "a1_cup.03", "a1_cup.04", "a1_cup.05"], "Ah-Hui and the cup with tape on it (%s)" % [s.spoken])
	var kao := a1.kao
	await wait_until(func():
		s.tick(0.5)
		return kao.global_position.y > sh.level(3) - 0.5, 10.0)
	check(kao.global_position.y > sh.level(3) - 0.5, "Uncle Kao comes up for his tea, by the door (%s)" % kao.global_position)
	ok = await _until(&"a1_oil", 40.0)
	check(ok and s.spoken.slice(-6) == ["a1_oil.01", "a1_oil.02", "a1_oil.03", "a1_oil.04", "a1_oil.05", "a1_oil.06"], "the green oil: Uncle Kao's knees are much worse (%s; kao %s, moving %s)" % [s.spoken.slice(-6), kao.global_position, kao.get("is_moving")])
	s.tick(0.5)
	await frames(3)
	check(kao.global_position.y > sh.level(3) - 0.5, "he does not vanish before Zhen's eyes")
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	await frames(5)
	s.tick(0.5)
	await frames(5)
	check(kao.global_position.distance_to(SmallScenes.KAO_DOWN) < 1.0, "Zhen out of the house: he is back in the hall (%s)" % kao.global_position)
	# The sleeves, by day.
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 2.6))
	s._clock += 30.0
	ok = await _until(&"a1_sleeve")
	check(ok and s.spoken.slice(-3) == ["a1_sleeve.01", "a1_sleeve.02", "a1_sleeve.03"], "long sleeves at twenty-eight degrees (%s)" % [s.spoken.slice(-3)])
	check(kao.dialogue != null and kao.dialogue.id == &"kao_talk", "he can be spoken to, and has something else to say than Ah-Hui's back")


func _after_the_raid(a1: Act1Director) -> void:
	_to(Vector3(-60.0, SafehouseInterior.GROUND, 150.0))
	for f in ACT2:
		if f != "a2_hospital_done":
			mm.set_flag(f, true)
	await frames(5)
	var kao := a1.kao
	check(kao.dialogue == null and !kao.is_in_group("interactable"), "after the raid he has nothing to say to anybody")
	check(["scrape", "crate", "stool"].all(func(k): return s.things.there.has(k)) and s.things.there["stool"].get_meta(&"as")[0] == "stool_broken", "a scrape on the wall, a crate, a red stool in two pieces (%s)" % [s.things.there.keys()])
	s.tick(0.5)
	await wait_until(func():
		s.tick(0.5)
		return kao.humanoid.pose == &"sit", 5.0)
	check(kao.humanoid.pose == &"sit", "he sits")
	Remarks.certain = true
	var r : Remarks = p.get("remarks")
	var before := r.said.size()
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 2.6))
	await seconds(3.0)
	check(!r.said.slice(before).any(func(x): return String(x).begins_with("bark_companions.kao")), "and keeps quiet (%s)" % [r.said.slice(before)])
	Remarks.certain = false
	# Walked away from: again another time.
	StorySequence.fast = false
	for i in 4:
		s.tick(2.0)
	await seconds(0.6)
	var began := s.current == &"a1_stool"
	_to(Vector3(-60.0, SafehouseInterior.GROUND, 150.0))
	await wait_until(func(): return s.current == &"", 6.0)
	check(began and !mm.get_flag("a1_stool_seen", false) and !s.played.has(&"a1_stool"), "walked away from: not heard, not over")
	# Cut short by a big one.
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 2.6))
	for i in 4:
		s.tick(2.0)
	await seconds(0.6)
	began = s.current == &"a1_stool"
	var big := StorySequence.play(self, [0.2])
	await wait_until(func(): return s.current == &"", 6.0)
	check(began and !mm.get_flag("a1_stool_seen", false), "a big scene cuts it short")
	if is_instance_valid(big):
		await big.finished
	StorySequence.fast = true
	var ok := await _until(&"a1_stool")
	check(ok and s.spoken.slice(-5) == ["a1_stool.01", "a1_stool.02", "a1_stool.03", "a1_stool.04", "a1_stool.05"], "\"Uncle. Your stool.\" \"Somebody passed.\" (%s)" % [s.spoken.slice(-5)])
	check(kao.dialogue != null and kao.is_in_group("interactable"), "now he can be spoken to again")
	# Another stool.
	StoryKit.give(get_tree(), &"red_stool", 1)
	ok = await _until(&"a1_stool_new")
	check(ok and s.spoken.slice(-2) == ["a1_stool.06", "a1_stool.07"] and StoryKit.count(get_tree(), &"red_stool") == 0 and s.things.there["stool"].get_meta(&"as")[0] == "stool_whole",
		"a red stool brought to him: \"That's not my stool.\" (%s)" % [s.spoken.slice(-2)])


func _people(alive: bool) -> void:
	var a2 := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	a2._find_world()
	mm.set_flag("a2_jun_alive", alive)
	mm.set_flag("a2_jun_gone", !alive)
	mm.set_flag("a2_hui_knows", true)
	mm.set_flag("a2_hospital_done", true)
	a2._place_maya()
	await frames(10)


func _jun_alive() -> void:
	_to(Vector3(-60.0, SafehouseInterior.GROUND, 150.0))
	await _people(true)
	await frames(5)
	check(s.things.there.has("bea"), "Bea's photograph and her sum, by Maya's bed")
	_to(sh.flat_point(1.9, 3.5))
	s._clock += 60.0
	var ok := await _until(&"a2_jun")
	check(ok and s.spoken.slice(-6) == ["a2_jun.01", "a2_jun.02", "a2_jun.03", "a2_jun.04", "a2_jun.05", "a2_jun.06"], "Jun: whose shift it was, and the blue bands (%s)" % [s.spoken.slice(-6)])
	s.tick(0.5)
	s._clock += 60.0
	ok = await _until(&"a2_bowl")
	check(ok and s.spoken.slice(-3) == ["a2_bowl.01", "a2_bowl.02", "a2_bowl.03"] and mm.get_flag("a2_bowl_given", false), "the bowl with the red thread")
	await frames(3)
	check(s.things.there.has("bowl") and s.things.there.has("bin") and !s.things.there.has("cup"), "the bowl is there; the cup is in the bin (%s)" % [s.things.there.keys()])


func _jun_dead() -> void:
	for f in ["a2_bowl_given", "a2_jun_told"]:
		mm.set_flag(f, false)
	s.played.clear()
	_to(Vector3(-60.0, SafehouseInterior.GROUND, 150.0))
	var a2 := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	await _people(false)
	var cook := Household.has_role(&"cook")
	_to(sh.flat_point(3.9, 4.6))
	s._clock += 5.0
	var ok := await _until(&"a2_kitchen_shut")
	check(ok and s.spoken.slice(-1) == ["a2_kitchen.01"] and a2.maya != null, "\"She's shut the kitchen. There are crackers.\"")
	await frames(3)
	check(cook and !Household.has_role(&"cook") and ["badge", "curtain_a", "crackers"].all(func(k): return s.things.there.has(k)), "nobody cooks; his badge hangs on the nail (%s)" % [s.things.there.keys()])
	for i in 4:
		s.tick(2.0)
	check(!s.played.has(&"a2_kitchen"), "not the same day")
	check(s.sad(), "nothing funny for a day")
	_to(Vector3(-60.0, SafehouseInterior.GROUND, 150.0))
	Household.state().hours = float(Household.state().hours) + 25.0
	for i in 6:
		s.tick(0.5)
		await frames(5)
	_to(sh.flat_point(2.4, 3.6))
	ok = await _until(&"a2_kitchen", 30.0)
	check(ok and s.spoken.slice(-5) == ["a2_kitchen.01", "a2_kitchen.02", "a2_kitchen.03", "a2_kitchen.04", "a2_kitchen.05"].slice(0) or s.spoken.slice(-4) == ["a2_kitchen.02", "a2_kitchen.03", "a2_kitchen.04", "a2_kitchen.05"],
		"the next day: \"There's one bowl too many.\" \"No, there isn't.\" (%s; %s)" % [s.spoken.slice(-4), [&"uncle_kao", &"ah_hui", &"maya"].map(func(v): return [v, s.who(v).global_position.snapped(Vector3(0.1, 0.1, 0.1)), s.who(v).get("is_moving"), s.who(v).mode] if s.who(v) else [v])])
	await frames(3)
	check(Household.has_role(&"cook") and mm.get_flag("a2_bowl_given", false) and s.things.there.has("jun_place") and s.things.there.has("jun_badge") and !s.things.there.has("curtain_a"), "his place is laid from now on (%s)" % [s.things.there.keys()])


func _lin() -> void:
	var a2 := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	mm.set_flag("a2_lin_protect", true)
	mm.set_flag("a2_lin_home", true)
	a2._place_lin()
	await frames(10)
	_to(sh.flat_point(2.4, 4.6))
	for i in 4:
		s.tick(2.0)
	check(!s.played.has(&"a2_lin_flat"), "not on the evening itself: he has to have been out")
	_to(Vector3(-60.0, SafehouseInterior.GROUND, 150.0))
	s.tick(0.5)
	_to(sh.flat_point(2.4, 4.6))
	var ok := await _until(&"a2_lin_flat")
	check(ok and s.spoken.slice(-3) == ["a2_lin_flat.01", "a2_lin_flat.02", "a2_lin_flat.03"] and mm.get_flag("a2_lin_settled", false), "\"That's how you wash a test tube. That's a wok.\"")


## Uncle Kao once he can leave: beside Zhen in a region that is not his.
func _along() -> void:
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	mm.set_flag("a2_kao_left", true)
	await frames(3)
	var texts : Array = a1.kao.dialogue.nodes.filter(func(n): return n.id == &"start")[0].choices.map(func(c): return c.text)
	check(texts.has("Go home, Uncle.") and texts.has("Come with me."), "what one can ask of him now: %s" % [texts])
	mm.set_flag("a2_kao_along", true)
	mm.set_flag("a2_done", true)
	await frames(3)
	check(s.things.there["stool"].global_position.y > SafehouseInterior.GROUND + 0.3 and !s.things.there.has("crate"), "his stool stands on the stairs, facing the door (%s)" % s.things.there["stool"].global_position)
	KaoAlong.auto_run = true
	CogitoSceneManager.saving_enabled = true
	get_node("/root/RegionManager").travel_to(&"new_taipei")
	var there := await wait_for_scene("NewTaipeiRegion", 120.0)
	await seconds(2.0)
	var k := StoryKit.player(get_tree()).get_node(^"KaoAlong") as KaoAlong
	await wait_until(func(): return k.kao != null, 10.0)
	check(there != null and k.kao != null and k.kao.mode == &"Follow" and k.kao.protected and k.kao.global_position.distance_to(StoryKit.player(get_tree()).global_position) < 8.0,
		"across the river he is beside Zhen (%s)" % (k.kao.mode if k.kao else "nobody"))
	k.go_home()
	await wait_until(func(): return k.kao == null, 12.0)
	check(k.kao == null and !mm.get_flag("a2_kao_along", false), "told to go home, he goes")
	KaoAlong.auto_run = false
