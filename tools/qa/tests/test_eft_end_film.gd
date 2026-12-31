extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-212 stage 3: the endings watched (EndFilm, EndStage; D-285). No region is needed: each film has a world of its own.
## - Every way out, good and bitter, has its film; each runs to its end with its own lines; the city is not drawn meanwhile and is after.
## - Who is aboard: the companions met and not left behind. Lulu reads Penglai's papers over any of them, if she had them.
## - Skip (the button, Escape) ends it at once. Reduced motion: the camera stands still.
## - The card: the film first, its lines with the card's; then the pages. A card closed in the middle of the film leaves nothing.

const FILMS := [["ship", true, [], "deck", ["a4_endings.ship"]], ["ship", false, [], "deck", ["a4_endings.ship"]],
	["ship", false, ["a3_line_nobody", "a3_wu_nothing"], "tenth_night", ["a3_wu.07"]],
	["freighter", true, ["a4_victor_arrested", "a3_kuan_told"], "orient", ["a4_endings.fei_told", "a4_endings.victor_hold"]],
	["freighter", false, ["a4_victor_deal", "a3_kuan_untold"], "orient", ["a4_endings.fei_untold", "a4_endings.victor_deal"]], ["freighter", true, [], "orient", ["a4_endings.fei"]],
	["boat", true, ["a3_chen_hold_open"], "harvest", ["a4_endings.boat", "chen_song.all"]], ["boat", true, [], "harvest", ["a4_endings.boat", "chen_song.1"]], ["boat", false, [], "harvest", []],
	["boat", false, ["a3_chen_hold_shut"], "hold", ["KNOCK", "KNOCK", "a4_endings.boat_shut", "KNOCK"]],
	["plane", true, [], "tower", ["a4_endings.plane"]], ["plane", false, [], "mirror", ["a4_endings.amy_mirror"]],
	["stay", true, ["a3_wu_met"], "opening", ["a4_endings.stay", "a4_endings.wu", "a4_endings.wu_zhen"]], ["stay", true, [], "opening", ["a4_endings.stay"]], ["stay", false, ["a2_lin_protect"], "lab", ["a4_endings.stay"]],
	["night", true, [], "night_shift", ["a4_endings.night"]]]


func _ending(route: String, good: bool, flags: Array) -> Ending:
	var e := Ending.new()
	e.route = StringName(route)
	e.good = good
	e.exposed = flags.has("a4_evidence_lulu")
	e._flags = func(f: String) -> bool: return flags.has(f)
	return e


func run() -> void:
	EndFilm.enabled = true
	StorySequence.fast = true
	var root := get_tree().root
	for q in FILMS:
		var one := EndFilm.play(root, _ending(q[0], q[1], q[2]))
		var hidden := root.disable_3d
		await wait_until(func(): return one.over, 40.0)
		var want : Array = (q[4] as Array).map(func(x): return Ending.KNOCK if x == "KNOCK" else x)
		check(one.film == q[3] and one.over and Array(one.played) == want and one.shots >= 1 and hidden and one.stage.get_child_count() > 4,
			"%s, %s: '%s', %d shots, %s" % [q[0], "good" if q[1] else "bitter", one.film, one.shots, one.played])
		one.free()
		if root.disable_3d:
			check(false, "the city is drawn again")
	# Who came, and Lulu.
	var some := EndFilm.play(root, _ending("ship", true, ["a1_hui_home", "a2_jun_alive", "a2_maya_joined", "a2_lin_protect", "a4_stays_lin", "a4_evidence_lulu"]))
	await wait_until(func(): return some.over, 40.0)
	check(some.stage.cast.has("hui") and some.stage.cast.has("jun") and some.stage.cast.has("maya") and !some.stage.cast.has("lin") and some.stage.cast.has("zhen")
			and some.played.has("a4_endings.evidence_1") and some.played.has("a4_endings.evidence_2"), "at the rail: who was met and not left behind; Lulu over the deck speakers")
	some.free()

	# As it is played.
	StorySequence.fast = false
	var film := EndFilm.play(root, _ending("night", true, []))
	await seconds(1.5)
	var running := !film.over
	var from := film.stage.cam.position
	await seconds(1.0)
	var moves := film.stage.cam.position.distance_to(from) > 0.001
	film._skip.pressed.emit()
	await frames(3)
	check(running and moves and film.over, "it runs, the camera moves; Skip ends it at once")
	film.free()
	var acc := get_node("/root/Accessibility")
	var was : bool = acc.reduced_motion
	acc.reduced_motion = true
	film = EndFilm.play(root, _ending("ship", true, []))
	await seconds(1.0)
	from = film.stage.cam.position
	await seconds(1.0)
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	var still := film.stage.cam.position.is_equal_approx(from)
	film._unhandled_input(esc)
	await frames(3)
	check(still and film.over, "reduced motion: the camera stands; Escape ends it")
	film.free()
	acc.reduced_motion = was

	# With the card.
	StorySequence.fast = true
	var card := EndCard.show_for(get_tree(), &"plane")
	await wait_until(func(): return card.film != null, 5.0)
	var first : bool = card.film != null and !card._box.visible and get_tree().paused
	await wait_until(func(): return card.film == null and card._box.visible, 40.0)
	await frames(3)
	check(first and card._box.visible and card._next.is_visible_in_tree() and card.played.size() >= 1 and !root.disable_3d and get_tree().paused, "the film, then the pages; its lines are the card's: %s" % [card.played])
	card.close()
	await frames(5)
	card = EndCard.show_for(get_tree(), &"boat")
	await wait_until(func(): return card.film != null, 5.0)
	card.close()
	await frames(5)
	check(!get_tree().paused and !root.disable_3d and EndCard.current == null and root.get_node_or_null(^"EndFilm") == null, "closed in the middle of the film: nothing of it stays")
	StorySequence.fast = false
