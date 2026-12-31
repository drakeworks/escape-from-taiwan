extends "res://tools/qa/test_case.gd"
## WP-089 stage 2: the final choice at the dock (FinalChoice; D-155). Story mode at Tamsui.
## - Needed only with two or more of Zhen's people going, never when staying; Captain Chen is no passenger on his
##   own boat.
## - The ship with five people: "one place too few" (.01), the three volunteers' offers (.kao, .lin, .chen); the
##   options: accept each, leave the other two, refuse. Dr. Lin's offer accepted (.accept): she stays; the ending
##   counts it, her card says so.
## - The boat: no Chen option; Maya left behind: -2, her card.
## - Refused (.refuse): the ending bitter.
## - "I stay" (WP-212): the place too few is Zhen's own: nobody left behind, the sixth ending, its cards; at the post, that ending.
## - At the Golden Harvest's post: Leave, then the choice, then the ending.

const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const FIVE := ["a1_hui_home", "a1_hui_met", "a1_kao", "a2_maya_joined", "a2_lin_protect", "a3_chen_joined"]
const ALL := ["a1_hui_home", "a1_hui_met", "a1_kao", "a2_maya_joined", "a2_lin_protect", "a3_chen_joined", "a4_stays_hui", "a4_stays_kao", "a4_stays_maya", "a4_stays_lin", "a4_stays_chen", "a4_final_volunteer", "a4_final_refused", "a4_final_choice_done"]

var mm : Node


func _fresh(flags: Array) -> void:
	for f in ALL:
		mm.set_flag(f, false)
	for f in flags:
		mm.set_flag(f, true)


## Runs the choice for [param route], picking the option whose text contains [param pick].
func _choose(route: StringName, pick: String) -> FinalChoice:
	var holder := Node.new()
	get_tree().current_scene.add_child(holder)
	var fc_box := [null]
	var runner := func(): fc_box[0] = await FinalChoice.run(holder, route)
	runner.call()
	var got := [null]   # a lambda's locals are copies: an array carries the node out
	await wait_until(func():
		got[0] = holder.get_node_or_null(^"FinalChoice")
		return got[0] != null and got[0].box != null, 10.0)
	var fc : FinalChoice = got[0]
	if fc and fc.box:
		var i := -1
		for k in fc.options.size():
			if String(fc.options[k][2]).contains(pick):
				i = k
		fc.box.dialogue.choose(i)
	await wait_until(func(): return mm.get_flag("a4_final_choice_done", false), 10.0)
	await frames(5)
	return fc


func run() -> void:
	EndFilm.enabled = false   # the pages are what is looked at here (the films: test_eft_end_film)
	mm = get_node("/root/MissionManager")
	StorySequence.fast = true
	Damageable.god_mode = true
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAMSUI)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("TamsuiRegion", 120.0)
	await frames(20)

	_fresh(["a1_hui_home"])
	var one := FinalChoice.needed(get_tree(), &"ship")
	_fresh(["a1_hui_home", "a2_maya_joined"])
	var two := FinalChoice.needed(get_tree(), &"ship")
	var staying := FinalChoice.needed(get_tree(), &"stay")
	_fresh(["a1_hui_home", "a3_chen_joined"])
	var boat_chen := FinalChoice.needed(get_tree(), &"boat")
	check(!one and two and !staying and !boat_chen, "needed with two of Zhen's people going; not with one, not when staying; Chen no passenger on his own boat")

	_fresh(FIVE)
	var fc := await _choose(&"ship", "Dr. Lin's offer")
	var texts := fc.options.map(func(o): return o[2])
	var e := Ending.evaluate(get_tree(), &"ship")
	var lin_card := ""
	for c in e.cards:
		if c[0] == "Dr. Lin":
			lin_card = c[1]
	check(fc.spoken.slice(0, 4) == ["a4_final_choice.01", "a4_final_choice.kao", "a4_final_choice.lin", "a4_final_choice.chen"] and texts.size() == 7 and texts[6] == "\"I stay.\""
			and texts.has("Leave Ah-Hui behind") and texts.has("Refuse: we all go") and mm.get_flag("a4_stays_lin", false) and mm.get_flag("a4_final_volunteer", false)
			and fc.spoken.has("a4_final_choice.accept") and e.reasons.has("+1 Dr. Lin's offer accepted") and lin_card.contains("as she asked"),
		"the ship with five: .01 and three offers; %d options; Dr. Lin's offer accepted: she stays, the ending counts it, her card says so" % texts.size())

	_fresh(FIVE)
	var fb := await _choose(&"boat", "Leave Maya")
	var btexts := fb.options.map(func(o): return o[2])
	var eb := Ending.evaluate(get_tree(), &"boat")
	var maya_card := ""
	for c in eb.cards:
		if c[0] == "Maya Santos":
			maya_card = c[1]
	check(!btexts.has("Accept Captain Chen's offer") and mm.get_flag("a4_stays_maya", false) and eb.reasons.has("-2 Maya left behind") and maya_card.contains("left on the dock"),
		"the boat: no offer from Chen; Maya left behind: -2, her card")

	_fresh(FIVE)
	var fr := await _choose(&"plane", "Refuse")
	var er := Ending.evaluate(get_tree(), &"plane")
	check(mm.get_flag("a4_final_refused", false) and fr.spoken.has("a4_final_choice.refuse") and !er.good and er.reasons.has("bitter: one too many aboard"),
		"refused: .refuse, everyone aboard, the ending bitter")

	_fresh(FIVE)
	var fs := await _choose(&"ship", "I stay")
	mm.set_flag("a4_mum_told", true)
	var es := Ending.evaluate(get_tree(), Ending.NIGHT_SHIFT)
	var of := func(who: String) -> String:
		var c := es.cards.filter(func(x): return x[0] == who)
		return String(c[0][1]) if c.size() else ""
	check(mm.get_flag("a4_zhen_stays", false) and fs.spoken.has("a4_final_choice.zhen_stay") and fs.spoken.has("a4_final_choice.stay_hui") and es.good and es.title == "The Night Shift"
			and ["hui", "kao", "maya", "lin", "chen"].all(func(x): return !mm.get_flag("a4_stays_" + x, false)) and of.call("Dr. Lin").contains("without Zhen") and of.call("Los Angeles").contains("FamiWay")
			and of.call("Los Angeles").contains("rest of the sentence"),
		"'I stay': nobody else is left behind; The Night Shift, good; she rings the shop")
	mm.set_flag("a4_victor_deal", true)
	var sold := Ending.evaluate(get_tree(), Ending.NIGHT_SHIFT)
	check(!sold.good, "Victor's deal spoils this one too")
	mm.set_flag("a4_victor_deal", false)
	mm.set_flag("a4_zhen_stays", false)
	mm.set_flag("a4_mum_told", false)

	# At the Golden Harvest's post.
	_fresh(["a1_hui_home", "a1_hui_met", "a2_maya_joined"])
	for f in ["a1_done", "a2_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done", "a3_chen_joined", "a3_route_boat", "a3_done", "a4_last_night_done"]:
		mm.set_flag(f, true)
	mm.set_flag("a3_chen_joined", true)
	var routes := get_node("/root/Routes")
	LastNight.auto = false
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(5.0)
	var t := get_tree().get_first_node_in_group(&"tamsui_region") as TamsuiRegion
	t.departure.use()
	await wait_until(func(): return t.departure.box != null, 5.0)
	t.departure.box.dialogue.choose(0)   # Leave
	var gp := [null]
	await wait_until(func():
		gp[0] = t.departure.get_node_or_null(^"FinalChoice")
		return gp[0] != null and gp[0].box != null, 10.0)
	var fcp : FinalChoice = gp[0]
	var asked : bool = fcp != null and fcp.box != null
	if asked:
		fcp.box.dialogue.choose(0)
	await wait_until(func(): return EndCard.current != null, 10.0)
	var card := EndCard.current
	check(asked and card != null and card.route == &"boat" and mm.get_flag("a4_final_choice_done", false) and routes.departed == &"boat",
		"at the Golden Harvest's post: Leave, then the choice, then the ending")
	var rows := card.route_lines() if card else []
	check(rows.size() == 6 and String(rows[5][1]) == "not taken", "the last page knows of the sixth")
	if card:
		card.close()
	# The same post, and he stays.
	routes.reset()
	await frames(5)
	mm.set_flag("a4_final_choice_done", false)
	for x in ["hui", "kao", "maya", "lin", "chen"]:
		mm.set_flag("a4_stays_" + x, false)
	mm.set_flag("a4_final_volunteer", false)
	var old := t.departure.get_node_or_null(^"FinalChoice")
	if old:
		old.free()
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	routes.commit(&"boat")
	t.departure.use()
	await wait_until(func(): return t.departure.box != null, 5.0)
	if t.departure.box:
		t.departure.box.dialogue.choose(0)
	await wait_until(func():
		gp[0] = t.departure.get_node_or_null(^"FinalChoice")
		return gp[0] != null and gp[0].box != null, 10.0)
	if gp[0] and gp[0].box:
		gp[0].box.dialogue.choose(gp[0].options.size() - 1)
	await wait_until(func(): return EndCard.current != null, 10.0)
	card = EndCard.current
	rows = card.route_lines() if card else []
	check(card != null and card.route == Ending.NIGHT_SHIFT and rows.any(func(r): return r[1] == "taken by the others") and rows[5][1] == "taken" and card._foot.text.begins_with("Staying"),
		"he stays: the boat goes without him, and the ending is the shop's")
	if card:
		card.close()
	routes.reset()
	LastNight.auto = true
	Damageable.god_mode = false
	StorySequence.fast = false
