extends "res://tools/qa/test_case.gd"
## WP-154 (D-223): the records agree with the work packages. The phase table in DEVELOPMENT_PHASES.md had drifted
## (P1-P23 showed "not started" or "in progress" with every package complete); this keeps it honest.
## - Every phase's status follows its packages (their files' phase and the register's status): COMPLETE when all
##   its live packages are complete, not COMPLETE while one is not, NOT STARTED only while none has started;
##   CANCELLED phases have only cancelled packages.
## - The register, the package files and the roadmap's count agree: every register row has its file (outlines
##   excepted), and MASTER_ROADMAP.md's total is the register's.
## - No known issue marked OPEN names a package as having fixed it ("fixed by WP-" / "resolved by WP-").
## - Every known-issue number is used once (WP-176).

const PHASES := "res://documentation/roadmap/DEVELOPMENT_PHASES.md"
const REGISTER := "res://documentation/roadmap/WORK_PACKAGE_REGISTER.md"
const ROADMAP := "res://documentation/roadmap/MASTER_ROADMAP.md"
const ISSUES := "res://documentation/progress/KNOWN_ISSUES.md"
const WP_DIR := "res://documentation/work_packages/"


func _cells(line: String) -> PackedStringArray:
	var c := line.split("|")
	var out := PackedStringArray()
	for i in range(1, c.size() - 1):
		out.append(c[i].strip_edges())
	return out


func run() -> void:
	# The register: id -> status.
	var status := {}
	for line in FileAccess.get_file_as_string(REGISTER).split("\n"):
		if line.begins_with("| WP-"):
			var c := _cells(line)
			status[c[0]] = c[3]
	# The package files: id -> phase.
	var phase_of := {}
	var re := RegEx.create_from_string("\\| Phase \\| (P\\d+)")
	var outlines := []
	for f in DirAccess.get_files_at(WP_DIR):
		if f.begins_with("WP-") and f.ends_with(".md"):
			var m := re.search(FileAccess.get_file_as_string(WP_DIR + f))
			if m:
				phase_of[f.get_basename()] = m.get_string(1)
	for id in status:
		if !phase_of.has(id):
			outlines.append(id)
	# Phase rows.
	var wrong := []
	var rows := 0
	for line in FileAccess.get_file_as_string(PHASES).split("\n"):
		if !line.begins_with("| P") or line.begins_with("| Phase"):
			continue
		var c := _cells(line)
		rows += 1
		var ph := c[0]
		var said := c[2]
		var mine := phase_of.keys().filter(func(id): return phase_of[id] == ph)
		var live := mine.filter(func(id): return status.get(id, "") != "CANCELLED")
		var done := live.filter(func(id): return status.get(id, "") == "COMPLETE")
		var started := live.filter(func(id): return status.get(id, "") not in ["NOT STARTED", "PLANNED"])
		var ok := true
		if said.begins_with("CANCELLED"):
			ok = live.is_empty()
		elif said.begins_with("COMPLETE"):
			ok = live.size() > 0 and done.size() == live.size()
		elif said.begins_with("NOT STARTED"):
			ok = started.is_empty()
		else:   # IN PROGRESS
			ok = done.size() < live.size() or live.is_empty()
		if !ok:
			wrong.append("%s says %s (%d of %d complete)" % [ph, said.substr(0, 12), done.size(), live.size()])
	check(rows >= 31 and wrong.is_empty(), "%d phase rows follow their packages (wrong: %s)" % [rows, wrong])

	var road := FileAccess.get_file_as_string(ROADMAP)
	var m2 := RegEx.create_from_string("\\| Work packages \\| (\\d+) total").search(road)
	var total := int(m2.get_string(1)) if m2 else -1
	var no_file := outlines.filter(func(id): return status[id] not in ["PLANNED", "NOT STARTED", "CANCELLED"])
	check(total == status.size() and no_file.is_empty(), "the register's %d packages, the roadmap's total %d; every started package has its file (missing: %s)" % [status.size(), total, no_file])

	var stale := []
	for line in FileAccess.get_file_as_string(ISSUES).split("\n"):
		if line.begins_with("| KI-"):
			var c := _cells(line)
			var st := c[3] if c.size() > 3 else ""
			var text := c[1].to_lower() + " " + (c[5].to_lower() if c.size() > 5 else "")
			if st.begins_with("OPEN") and (text.contains("fixed by wp-") or text.contains("resolved by wp-")):
				stale.append(c[0])
	check(stale.is_empty(), "no open known issue says a package fixed it (%s)" % [stale])
	# WP-176 (D-237): each known-issue number is used once (two were reused, KI-047 and KI-049, until 0216).
	var seen := {}
	var twice := []
	for line in FileAccess.get_file_as_string(ISSUES).split("\n"):
		if line.begins_with("| KI-"):
			var id := _cells(line)[0]
			if seen.has(id):
				twice.append(id)
			seen[id] = true
	check(twice.is_empty() and seen.size() >= 50, "every known-issue number is used once (%d issues; twice: %s)" % [seen.size(), twice])
