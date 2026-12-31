extends "res://tools/qa/test_case.gd"
## WP-095 (D-164): the performance budgets and their check (PerfBudgets).
## - tools/qa/perf/budgets.json loads and holds every budget the check reads.
## - A view inside every budget passes; one over budget lists each count over, with numbers; the ms budgets are
##   checked only on hardware; a load over budget is named.
## - The capture tool (tools/qa/perf/perf_regions.gd) is valid and lists the five regions.


func run() -> void:
	var b := PerfBudgets.load_budgets()
	var keys_ok := true
	for k in PerfBudgets.COUNTS + ["load_seconds", "ms_on_hardware"]:
		keys_ok = keys_ok and b.has(k)
	check(keys_ok and float(b.draw_calls) == 2000.0 and (b.ms_on_hardware as Dictionary).has("frame"), "budgets.json holds every budget (draw calls %d)" % int(b.get("draw_calls", 0)))

	var fine := {"draw_calls": 1200, "primitives": 900000, "objects": 800, "nodes": 20000, "static_memory_mb": 600.0, "load_seconds": 8.0, "frame_ms": 900.0, "ai_ms": 30.0}
	var v0 := PerfBudgets.violations(fine, b)
	var over := fine.duplicate()
	over.draw_calls = 2310
	over.primitives = 5800000
	over.load_seconds = 99.0
	var v1 := PerfBudgets.violations(over, b)
	var v2 := PerfBudgets.violations(fine, b, true)
	check(v0.is_empty() and v1.size() == 3 and v1[0] == "draw_calls 2310 > 2000" and v1[1].begins_with("primitives 5800000") and v1[2].begins_with("load_seconds")
			and v2.size() == 2 and v2[0].begins_with("frame_ms") ,
		"within budget: nothing; over: %s; the same counts on hardware also check the times: %s" % [v1, v2])

	var tool := load("res://tools/qa/perf/perf_regions.gd") as GDScript
	var order : Array = tool.get_script_constant_map().get("ORDER", [])
	var all_regions := true
	for id in order:
		all_regions = all_regions and RegionManager.get_definition(id) != null
	check(tool != null and order.size() == 5 and all_regions, "the capture tool covers the five regions %s" % [order])
