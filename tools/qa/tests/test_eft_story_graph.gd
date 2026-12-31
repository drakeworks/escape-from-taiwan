extends "res://tools/qa/test_case.gd"
## WP-097 stage 1: the story's wiring (StoryAudit; D-170). A static audit of every mission, route, dialogue
## resource and the endings against the game's sources and data:
## - missions named, with objectives; prerequisites known, acyclic, never from a later act; an order exists with
##   every prerequisite first (the resources hold few links: the act directors sequence the story from flags);
## - every flag a mission, route, dialogue or ending reads is set somewhere (a reward, or game code or data outside
##   the readers); every mission has a starter outside game/missions; every marker, target and area is placed;
## - items, item categories, factions, regions and route missions all known; every route has its two endings;
## - the audit is not vacuous: a fabricated set with a flag typo, an unknown prerequisite, a cycle, a later act's
##   prerequisite, an unknown item, faction and category, an unplaced marker, a mission nothing starts and a broken
##   route (an either-or need with one typo) and a prefix-built flag with a typo are caught, category by category; a
##   marker made by a format string ("a4_wreck_%d"), a flag only a reward sets and a flag joined in code
##   ("a4_stays_" + "maya") are accepted.

const CATS := ["missions", "prerequisites", "flags", "starters", "markers", "items", "factions", "routes", "dialogues", "endings"]


func _mission(id: String, title := "QA") -> MissionDefinition:
	var m := MissionDefinition.new()
	m.id = StringName(id)
	m.title = title
	var o := MissionObjective.new()
	o.id = &"o"
	m.objectives = [o]
	return m


func run() -> void:
	var a := StoryAudit.from_game(get_tree()).run()
	print(a.report())
	check(a.stats.missions >= 36 and a.stats.routes == 5 and a.stats.dialogues >= 2 and a.stats.items >= 60 and a.stats.factions >= 4
			and a.stats.files >= 500 and a.stats.ending_flags >= 10 and a.ending_flags.has("a4_evidence_lulu"),
		"audited %d missions, %d routes, %d dialogue resources and %d ending flags against %d game files, %d items, %d factions"
			% [a.stats.missions, a.stats.routes, a.stats.dialogues, a.stats.ending_flags, a.stats.files, a.stats.items, a.stats.factions])
	for c in CATS:
		var ps : Array = a.problems.get(c, [])
		check(ps.is_empty(), "%s: no problems %s" % [c, ps.slice(0, 6)])

	# The order: complete, prerequisites first.
	var pos := {}
	for i in a.order.size():
		pos[a.order[i]] = i
	var bad_order := []
	for m in a.missions:
		for r in m.required_missions:
			if !pos.has(String(r)) or !pos.has(String(m.id)) or pos[String(r)] > pos[String(m.id)]:
				bad_order.append("%s<-%s" % [m.id, r])
	var links := 0
	for m in a.missions:
		links += m.required_missions.size()
	check(a.order.size() == a.missions.size() and bad_order.is_empty() and pos.has("supply_run") and pos.has("a1_prologue") and pos.has("a4_last_night"),
		"an order of all %d missions with every prerequisite first (%s); the resources hold %d prerequisite links: the act directors sequence the story from flags (their tests: the act groups)" % [a.order.size(), bad_order, links])
	print("  info unread reward flags (read through a pattern, or by nothing yet): %s" % [a.unread_rewards])

	# Not vacuous: a fabricated, broken set on top of the real one.
	var b := StoryAudit.from_game(get_tree())
	var typo := _mission("a1_qa_typo")
	typo.required_flags = ["a1_hui_mett"]
	var fo := MissionObjective.new()
	fo.id = &"wait"
	fo.kind = MissionObjective.Kind.FLAG
	fo.flag = "a2_qa_nowhere"
	fo.marker_id = &"qa_nowhere_marker"
	typo.objectives.append(fo)
	typo.required_items = {"qa_no_such_item": 1}
	typo.reward_standing = {"qa_no_faction": 5}
	var ci := CollectItemsObjective.new()
	ci.id = &"get"
	ci.category = &"qa_no_category"
	typo.objectives.append(ci)
	var c1 := _mission("a1_qa_c1")
	var c2 := _mission("a1_qa_c2")
	c1.required_missions = [&"a1_qa_c2"]
	c2.required_missions = [&"a1_qa_c1"]
	var late := _mission("a1_qa_late")
	late.required_missions = [&"a4_runway", &"a9_qa_missing"]
	var good := _mission("a1_qa_ok")
	good.reward_flags = ["a1_qa_reward_only"]
	var wreck := MissionObjective.new()
	wreck.id = &"wreck"
	wreck.marker_id = &"a4_wreck_2"
	good.objectives.append(wreck)
	var reader := _mission("a1_qa_reader")
	reader.required_flags = ["a1_qa_reward_only"]
	var nameless := _mission("a1_qa_nameless", "")
	nameless.objectives = []
	b.missions = b.missions + [typo, c1, c2, late, good, reader, nameless]
	var route := RouteDefinition.new()
	route.id = &"qa_route"
	route.known_flags = ["qa_never_set"]
	route.mission = &"qa_no_mission"
	route.region = &"atlantis"
	var either := RouteRequirement.new()
	either.kind = RouteRequirement.Kind.FLAG
	either.key = "a2_lin_protect|qa_or_typo"
	route.requirements = [either]
	b.routes = b.routes + [route]
	b.ending_flags = b.ending_flags + ["a4_stays_mya"]
	b.run()
	var has := func(cat: String, part: String) -> bool:
		return (b.problems.get(cat, []) as Array).any(func(p): return String(p).contains(part))
	var caught := {
		"flag typo": has.call("flags", "a1_hui_mett"),
		"flag objective": has.call("flags", "a2_qa_nowhere"),
		"unknown prerequisite": has.call("prerequisites", "a9_qa_missing"),
		"cycle": has.call("prerequisites", "cycle") and has.call("prerequisites", "a1_qa_c1"),
		"later act": has.call("prerequisites", "a1_qa_late (act 1) needs a4_runway"),
		"item": has.call("items", "qa_no_such_item"),
		"category": has.call("items", "qa_no_category"),
		"faction": has.call("factions", "qa_no_faction"),
		"marker": has.call("markers", "qa_nowhere_marker"),
		"starter": has.call("starters", "a1_qa_typo"),
		"no title or objectives": has.call("missions", "a1_qa_nameless: no title") and has.call("missions", "a1_qa_nameless: no objectives"),
		"route flag": has.call("routes", "qa_never_set"),
		"route mission": has.call("routes", "qa_no_mission"),
		"route region": has.call("routes", "atlantis"),
		"route endings": has.call("endings", "qa_route"),
		"either-or need": has.call("routes", "qa_or_typo") and !has.call("routes", "flag a2_lin_protect"),
		"prefix typo": has.call("endings", "a4_stays_mya"),
	}
	var missed : Array = caught.keys().filter(func(k): return !caught[k])
	check(missed.is_empty(), "a broken set is caught: %s (missed %s)" % [", ".join(caught.keys()), missed])
	var accepted : bool = !has.call("markers", "a4_wreck_2") and !has.call("flags", "a1_qa_reward_only") and !has.call("starters", "a4_runway") and !has.call("endings", "a4_stays_maya")
	check(accepted and b.count() > a.count(), "accepted: a marker from a format string (a4_wreck_%%d), a flag only a reward sets, a flag joined in code (\"a4_stays_\" + \"maya\"); %d problems found in the broken set" % b.count())
