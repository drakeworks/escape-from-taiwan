extends "res://tools/qa/test_case.gd"
## WP-089 stage 1: the endings and the epilogue (Ending, EndCard; D-154). Story mode at Tamsui (a player to read).
## - A well-played ship: good ("The Last Ship"), Colonel Ho's line, the cards (people met; Penglai, Taiwan, and last
##   Zhen's mother at the arrivals hall).
## - Victor's deal: bitter, whatever else.
## - Little kept (Dr. Lin given up): bitter; the mother's message never answered.
## - The plane with the runway breached: bitter. Staying: bitter unless Penglai was exposed; exposed: good, Lulu's
##   broadcast then Zhen's call, the phone ringing in Los Angeles.
## - The Golden Harvest (WP-210): her hold emptied: Captain Chen sings to the last line; shut: "The Hold", bitter however much
##   was kept, knocking between the lines; by another way out his card tells what became of it.
## - The infection far gone and the Port Authority hostile count against.
## - Every route has a good and a bitter ending (ten), each with its own title (WP-097).
## - The card: the ending, then a page per card, its lines played; the last button returns to the menu.

const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const KEPT := ["a1_hui_met", "a1_hui_home", "a2_jun_found", "a2_jun_alive", "a1_kao", "a1_kao_pills_done", "a2_maya_joined", "a2_lin_protect",
	"a2_studio_met", "a3_amy_met", "a3_chen_joined"]

var mm : Node
## WP-097: the ten endings by title (good, bitter), as the bible names them.
const TEN := {&"ship": ["The Last Ship", "Through the Check"], &"freighter": ["The Orient Star", "Victor's Cargo"],
	&"boat": ["The Golden Harvest", "Burial at Sea"], &"plane": ["Over Taipei 101", "After the Runway Fell"], &"stay": ["The Cure", "The Quiet City"]}


## The flags the endings read, cleared, then [param flags] set.
const ALL := ["a1_hui_met", "a1_hui_home", "a2_jun_found", "a2_jun_alive", "a1_kao", "a1_kao_pills_done", "a2_maya_joined", "a2_lin_protect",
	"a2_lin_witness", "a2_lin_given", "a2_studio_met", "a3_amy_met", "a3_chen_joined", "a4_victor_deal", "a4_victor_arrested", "a4_victor_killed",
	"a4_victor_left", "a4_runway_breached", "a3_chen_hold_open", "a3_chen_hold_shut", "a4_evidence_lulu", "a1_evidence_1", "a2_evidence_2", "a2_evidence_3", "a4_evidence_4"]


func _fresh(flags: Array) -> void:
	for f in ALL:
		mm.set_flag(f, false)
	for f in flags:
		mm.set_flag(f, true)


func run() -> void:
	EndFilm.enabled = false   # the pages are what is looked at here (the films: test_eft_end_film)
	mm = get_node("/root/MissionManager")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAMSUI)
	var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("TamsuiRegion", 120.0)
	await frames(20)
	var fa := get_node("/root/Factions")

	_fresh(KEPT)
	var e := Ending.evaluate(get_tree(), &"ship")
	var heads := e.cards.map(func(c): return c[0])
	check(e.good and e.title == "The Last Ship" and e.lines == ["a4_endings.ship"] and heads.has("Ah-Hui") and heads.has("Uncle Kao") and heads.has("Maya Santos")
			and heads.has("Dr. Lin") and heads.has("Penglai") and heads.has("Taiwan") and heads[heads.size() - 1] == "Los Angeles"
			and String(e.cards[e.cards.size() - 1][1]).contains("arrivals hall"),
		"a well-played ship: good (score %d: %s); Ho's line; %d cards ending with Zhen's mother at the arrivals hall" % [e.score, e.reasons, e.cards.size()])

	_fresh(KEPT + ["a4_victor_deal"])
	var deal := Ending.evaluate(get_tree(), &"freighter")
	check(!deal.good and deal.title == "Victor's Cargo" and deal.reasons.has("bitter: Victor's deal") and String(deal.cards[deal.cards.size() - 2][1]).length() > 0,
		"Victor's deal: the freighter's bitter ending however much was kept (%s)" % [deal.reasons])

	_fresh(["a2_lin_given"])
	var poor := Ending.evaluate(get_tree(), &"ship")
	check(!poor.good and poor.title == "Through the Check" and String(poor.cards[poor.cards.size() - 1][1]).contains("never answered") and poor.reasons.has("-2 Dr. Lin given up"),
		"little kept, Dr. Lin given up: bitter (score %d); the mother's message never answered" % poor.score)

	_fresh(KEPT + ["a4_runway_breached"])
	var plane := Ending.evaluate(get_tree(), &"plane")
	_fresh(KEPT)
	var stay_quiet := Ending.evaluate(get_tree(), &"stay")
	_fresh(KEPT + ["a4_evidence_lulu"])
	var stay := Ending.evaluate(get_tree(), &"stay")
	check(!plane.good and plane.title == "After the Runway Fell" and !stay_quiet.good and stay.good and stay.title == "The Cure"
			and stay.lines == ["a4_endings.evidence_1", "a4_endings.evidence_2", "a4_endings.stay"] and String(stay.cards[stay.cards.size() - 1][1]).contains("phone rings"),
		"the runway breached: the plane bitter; staying, Penglai not exposed: bitter; exposed: good, Lulu's broadcast then Zhen's call, the phone ringing")

	_fresh(KEPT + ["a3_chen_hold_open"])
	var sung := Ending.evaluate(get_tree(), &"boat")
	var apart := Ending.evaluate(get_tree(), &"plane")
	_fresh(KEPT + ["a3_chen_hold_shut"])
	var hold := Ending.evaluate(get_tree(), &"boat")
	var hold_apart := Ending.evaluate(get_tree(), &"plane")
	var chen_of := func(x: Ending) -> String: return String((x.cards.filter(func(c): return c[0] == "Captain Chen")[0] as Array)[1])
	check(sung.good and sung.title == "The Golden Harvest" and sung.lines == ["a4_endings.boat", "chen_song.all"] and sung.text.contains("last line")
			and !hold.good and hold.title == "The Hold" and hold.reasons.has("bitter: a3_chen_hold_shut") and hold.lines == [Ending.KNOCK, "a4_endings.boat_shut", Ending.KNOCK]
			and chen_of.call(hold).contains("Nantou") and chen_of.call(apart).contains("four names") and chen_of.call(hold_apart).contains("hammering") and hold_apart.good,
		"the Golden Harvest: her hold emptied, he sings to the last line; left shut, it knocks all the way (%s); by plane his card tells of it" % [hold.reasons])
	var held_card := EndCard.show_for(get_tree(), &"boat")
	await wait_until(func(): return held_card.played.has("a4_endings.boat_shut"), 14.0)
	check(held_card.played.slice(0, 2) == [Ending.KNOCK, "a4_endings.boat_shut"], "over the bitter ending: three knocks, then \"It's only fish\"")
	held_card.close()
	await frames(2)

	_fresh(KEPT)
	var inf := StoryKit.player(get_tree()).get_node(^"Infection") as Infection
	inf.add_exposure(200.0)
	await frames(5)
	fa.set_standing(&"port_authority", -80)
	var sick := Ending.evaluate(get_tree(), &"ship")
	var sick_reasons := " ".join(sick.reasons)
	check(inf.stage >= 3 and sick_reasons.contains("infection far gone") and sick_reasons.contains("port_authority hostile") and sick.score <= e.score - 4,
		"the infection far gone (stage %d) and the Port Authority hostile count against (%d to %d)" % [inf.stage, e.score, sick.score])
	fa.set_standing(&"port_authority", 0)
	inf.reset_save_data()   # back to stage 0 for the rest
	await frames(5)

	var seen := {}
	var wrong := []
	for r in [&"ship", &"freighter", &"boat", &"plane", &"stay"]:
		_fresh(KEPT + ["a4_evidence_lulu"])
		var g := Ending.evaluate(get_tree(), r)
		seen["%s good %s" % [r, g.good]] = true
		_fresh(KEPT + ["a4_victor_deal"])
		var bt := Ending.evaluate(get_tree(), r)
		seen["%s good %s" % [r, bt.good]] = true
		if g.title != TEN[r][0] or bt.title != TEN[r][1]:
			wrong.append("%s: %s / %s" % [r, g.title, bt.title])
	check(wrong.is_empty(), "WP-097: each route's good and bitter endings carry their own titles (%s)" % [wrong])
	var titles := {}
	for r in [&"ship", &"freighter", &"boat", &"plane", &"stay"]:
		for t in Ending.TITLES[r]:
			titles[t] = true
	check(seen.size() == 10 and titles.size() == 10, "every route has a good and a bitter ending: %d of 10 reached, %d titles" % [seen.size(), titles.size()])

	# WP-212 stage 3: what became of the bands, and of whom Zhen met.
	var card_of := func(x: Ending, who: String) -> String:
		var c := x.cards.filter(func(q): return q[0] == who)
		return String(c[0][1]) if c.size() else ""
	_fresh(KEPT + ["a4_evidence_lulu"])
	for fl in ["a3_line_decided", "a3_line_nobody", "a3_wu_met", "a3_wu_nothing", "a3_ming_dead", "a4_hao_found", "a4_night_done", "a3_kuan_untold", "a4_mum_lied"]:
		mm.set_flag(fl, true)
	var tenth := Ending.evaluate(get_tree(), &"ship")
	var plane2 := Ending.evaluate(get_tree(), &"plane")
	check(!tenth.good and tenth.title == "The Tenth Night" and tenth.reasons.has("bitter: a3_line_nobody") and plane2.good and card_of.call(plane2, "The blue bands").contains("eleventh day"),
		"the bands let aboard: the ship's ending is the tenth night; by another way one reads of it")
	check(card_of.call(plane2, "Keelung").contains("103") and card_of.call(plane2, "Keelung").contains("picture of Zhen") and card_of.call(plane2, "Yonghe") != "" and card_of.call(plane2, "Hao").contains("rice")
			and card_of.call(plane2, "Mr. Wu").contains("wonderful") and card_of.call(plane2, "Los Angeles").contains("sleeve"), "a card for Mei-hui and Boss Fei, Yonghe, Hao, Mr. Wu; and his mother looks at his sleeve")
	for fl in ["a3_line_nobody", "a3_wu_nothing", "a3_kuan_untold", "a4_mum_lied"]:
		mm.set_flag(fl, false)
	for fl in ["a3_line_ho", "a3_wu_dose", "a3_kuan_told", "a4_mum_told", "a4_ko_left", "a4_victor_turned"]:
		mm.set_flag(fl, true)
	var cured := Ending.evaluate(get_tree(), &"stay")
	var shipped := Ending.evaluate(get_tree(), &"ship")
	check(cured.good and card_of.call(cured, "The blue bands").contains("walk out") and card_of.call(cured, "The blue bands").contains("rifles outside") and card_of.call(cured, "Mr. Wu").contains("first in")
			and card_of.call(shipped, "The blue bands").contains("a book") and card_of.call(shipped, "The blue bands").contains("vault") and card_of.call(shipped, "Mr. Wu").contains("Tokyo")
			and card_of.call(shipped, "Penglai").contains("counted to ten") and card_of.call(shipped, "Los Angeles").contains("end of the sentence"),
		"told in time: with the cure they walk out, without it he has their names; Ko finds his door; Victor counted; she says the end of the sentence")
	for fl in ["a3_line_decided", "a3_line_ho", "a3_wu_met", "a3_wu_dose", "a3_ming_dead", "a4_hao_found", "a4_night_done", "a3_kuan_told", "a4_mum_told", "a4_ko_left", "a4_victor_turned"]:
		mm.set_flag(fl, false)

	_fresh(KEPT + ["a4_evidence_lulu"])
	var card := EndCard.show_for(get_tree(), &"boat")
	await seconds(4.0)
	var first : String = card._heading.text
	var pages := card.page_count()
	for k in pages - 2:
		card.next_page()
	var mother_heading : String = card._heading.text
	card.next_page()
	var last_button : String = card._next.text
	var last_heading : String = card._heading.text
	var last_body : String = card._body.text
	var lines := card.route_lines()
	var taken := lines.filter(func(r): return String(r[1]).begins_with("taken"))
	check(get_tree().paused and first == "The Golden Harvest" and pages == card.ending.cards.size() + 2 and card.played.size() >= 1 and card.played[0] == "a4_endings.evidence_1"
			and mother_heading == "Los Angeles" and last_button.contains("main menu"),
		"the card: the ending ('%s'), %d pages, lines played %s, Zhen's mother before the last page, the way to the menu on it" % [first, pages, card.played])
	# WP-177 (D-238): the last page lists every route, the one taken and the others not taken.
	check(last_heading == "The other ways out" and lines.size() == 6 and taken.size() == 1 and String(taken[0][1]).contains("good")
			and lines.filter(func(r): return r[1] == "not taken").size() == 5 and last_body.contains("not taken"),
		"the last page lists the six ways: one taken (%s), five not taken" % [taken])
	card.close()
	await frames(5)
	check(!get_tree().paused and EndCard.current == null, "closed: the game unpauses")
