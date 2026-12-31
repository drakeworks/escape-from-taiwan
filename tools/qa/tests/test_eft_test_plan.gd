extends "res://tools/qa/test_case.gd"
## WP-097 stage 1: the full-game test plan (TestPlan, tools/qa/test_plan.json, run_plan.sh; D-170).
## - Every test the suite runs is in exactly one group; every listed test exists; no group is empty; the probe kept
##   out of the suite is named with its reason.
## - Every mission, region, region or site class, escape route, ending and autoload is named by at least one test
##   (the id, a game constant holding it, the scene path or the class); the exemptions are few, real and still
##   needed, and name the test that covers them indirectly.
## - The naming rules hold: a constant counts ("Act4Songshan.RUNWAY_MISSION"), a longer flag does not count for
##   its mission ("a4_runway_wreckage"), a route id needs the word route nearby; a fabricated plan with a missing
##   test and a test listed twice is caught.
## - documentation/development/TEST_MATRIX.md is current (as write_test_matrix.tscn writes it); the plan document
##   describes every group and links the matrix; run_plan.sh lists a group's tests from the same file.


func run() -> void:
	var plan := TestPlan.load_plan()
	var suite := TestPlan.suite_tests()
	var gp := TestPlan.group_problems(plan)
	var listed := 0
	for g in plan.groups:
		listed += g.tests.size()
	check(plan.groups.size() >= 12 and gp.missing.is_empty() and gp.unknown.is_empty() and gp.twice.is_empty() and gp.empty.is_empty() and listed == suite.size(),
		"%d suite tests in %d groups, each exactly once (missing %s, unknown %s, twice %s, empty groups %s)" % [suite.size(), plan.groups.size(), gp.missing, gp.unknown, gp.twice, gp.empty])
	var probes : Dictionary = plan.get("not_in_suite", {})
	var sources := TestPlan.test_sources()
	check(probes.keys().all(func(t): return sources.has(t) and !String(t).begins_with("test_") and String(probes[t]).length() > 20),
		"kept out of the suite, with reasons: %s" % [probes.keys()])

	var cov := TestPlan.coverage(sources)
	var exempt_a : Dictionary = plan.get("exempt_autoloads", {})
	var exempt_c : Dictionary = plan.get("exempt_classes", {})
	var heads := {"missions": 30, "regions": 5, "sites": 20, "routes": 5, "endings": 10, "autoloads": 15}
	for cat in heads:
		var none := []
		for key in cov[cat]:
			if (cov[cat][key] as Array).is_empty() and !(cat == "autoloads" and exempt_a.has(key)) and !(cat == "sites" and exempt_c.has(key)):
				none.append(key)
		var counts : Array = cov[cat].values().map(func(a): return a.size())
		counts.sort()
		check(cov[cat].size() >= heads[cat] and none.is_empty(),
			"%s: %d, each named by a test (fewest tests: %s; none: %s)" % [cat, cov[cat].size(), counts.slice(0, 3), none])

	var stale := []
	for key in exempt_a:
		if !cov.autoloads.has(key) or !(cov.autoloads[key] as Array).is_empty():
			stale.append(key)
	var through_ok := true
	for key in exempt_c:
		if !cov.sites.has(key) or !(cov.sites[key] as Array).is_empty():
			stale.append(key)
		var t := String(exempt_c[key]).get_slice(" ", 0)
		var src : String = sources.get(t, "")
		through_ok = through_ok and src != ""
	check(stale.is_empty() and through_ok and exempt_a.size() + exempt_c.size() <= 6,
		"exemptions real and still needed (%d autoloads, %d classes; stale %s), each naming the test that covers it" % [exempt_a.size(), exempt_c.size(), stale])

	# The naming rules.
	var runway := {"key": "a4_runway", "quoted": ["a4_runway"], "words": TestPlan.aliases().get("a4_runway", [])}
	var stay := {"key": "stay", "quoted": ["stay"], "words": [], "also": ["Routes", "route", "routes"]}
	var rules := TestPlan.names_subject("check(mm.is_active(Act4Songshan.RUNWAY_MISSION))", runway) \
		and TestPlan.names_subject("mm.start(&\"a4_runway\")", runway) \
		and !TestPlan.names_subject("mm.get_flag(\"a4_runway_wreckage\")", runway) \
		and !TestPlan.names_subject("Act4Songshan.RUNWAY_MISSION_X", runway) \
		and !TestPlan.names_subject("var mode := \"stay\"", stay) \
		and TestPlan.names_subject("Routes.commit(&\"stay\")", stay)
	check(rules and (runway.words as Array).has("Act4Songshan.RUNWAY_MISSION"),
		"naming rules: a game constant counts (%s); a longer flag, a longer name, or a route id without a route nearby does not" % [runway.words])
	var fake := plan.duplicate(true)
	fake.groups[0].tests.append(fake.groups[1].tests[0])
	fake.groups[1].tests.remove_at(1)
	var fp := TestPlan.group_problems(fake)
	check(fp.twice.size() == 1 and fp.missing.size() == 1, "a test listed twice and a test in no group are caught (%s, %s)" % [fp.twice, fp.missing])

	# The matrix, the plan document, the runner.
	var now := FileAccess.get_file_as_string(TestPlan.MATRIX)
	var want := TestPlan.matrix_markdown()
	var first_diff := -1
	if now != want:
		var a := now.split("\n")
		var b := want.split("\n")
		for i in maxi(a.size(), b.size()):
			if i >= a.size() or i >= b.size() or a[i] != b[i]:
				first_diff = i + 1
				break
	check(now == want and now.contains("## Missions") and now.contains("**none**") == false,
		"TEST_MATRIX.md is current and lists no subject without a test (first difference at line %d; regenerate with write_test_matrix.tscn)" % first_diff)
	var doc := FileAccess.get_file_as_string("res://documentation/development/FULL_GAME_TEST_PLAN.md")
	var undescribed : Array = plan.groups.filter(func(g): return !doc.contains("`%s`" % g.name)).map(func(g): return g.name)
	check(doc.length() > 4000 and undescribed.is_empty() and doc.contains("TEST_MATRIX.md") and doc.contains("run_plan.sh") and doc.contains("test_plan.json"),
		"FULL_GAME_TEST_PLAN.md describes every group (%s missing), links the matrix and the runner" % [undescribed])
	var out := []
	var code := OS.execute("bash", [ProjectSettings.globalize_path("res://tools/qa/run_plan.sh"), "--list", "act4"], out, true)
	var lines := String(out[0] if !out.is_empty() else "").strip_edges().split("\n")
	var act4 : Array = plan.groups.filter(func(g): return g.name == "act4")[0].tests
	check(code == 0 and Array(lines) == act4, "run_plan.sh --list act4 gives the group's %d tests in order (exit %d)" % [act4.size(), code])
