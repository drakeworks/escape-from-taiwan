class_name PerfBudgets
## Performance budgets (WP-095, D-164): the numbers in tools/qa/perf/budgets.json and the check of a measured
## view against them. Counts (draw calls, primitives, objects, nodes, static memory) and the load time are
## checked anywhere; times in ms only where [param on_hardware] (the software-rendered VM's times say nothing
## about the target GPU).

const PATH := "res://tools/qa/perf/budgets.json"
const COUNTS := ["draw_calls", "primitives", "objects", "nodes", "static_memory_mb"]


static func load_budgets(path := PATH) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary else {}


## The budgets [param row] breaks, in words ("draw_calls 2310 > 2000").
static func violations(row: Dictionary, budgets: Dictionary, on_hardware := false) -> PackedStringArray:
	var out := PackedStringArray()
	for k in COUNTS:
		if row.has(k) and budgets.has(k) and float(row[k]) > float(budgets[k]):
			out.append("%s %s > %s" % [k, _n(row[k]), _n(budgets[k])])
	if row.has("load_seconds") and budgets.has("load_seconds") and float(row.load_seconds) > float(budgets.load_seconds):
		out.append("load_seconds %.1f > %.1f" % [float(row.load_seconds), float(budgets.load_seconds)])
	if on_hardware:
		var ms : Dictionary = budgets.get("ms_on_hardware", {})
		for k in ms:
			var key : String = "%s_ms" % k
			if row.has(key) and float(row[key]) > float(ms[k]):
				out.append("%s %.2f > %.2f" % [key, float(row[key]), float(ms[k])])
	return out


static func _n(v) -> String:
	return str(int(v)) if float(v) == floorf(float(v)) else "%.1f" % float(v)
