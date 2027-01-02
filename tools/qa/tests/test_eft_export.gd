extends "res://tools/qa/test_case.gd"
## WP-099: export pipelines and platform builds (export_presets.cfg, tools/build/build.py, SmokeTest; D-174).
## The builds themselves are made and smoke-run by tools/build/build.py (minutes; not in the suite); this test keeps
## what they rest on true in every checkpoint:
## - two presets, Linux and Windows, x86_64, release builds into exports/; the data files the game reads with
##   FileAccess (json, csv, txt) in the include filter; the demos, documentation and tools in the exclude filter;
## - every data file under a shipped folder matches the include filter, none is shut out by the exclude filter;
## - no shipped scene or resource depends on a left-out file, and no shipped script names one;
## - the main menu: a version from application/config/version on the subtitle; an extra entry whose scene is not in
##   the build gets no button (framework); the developer entries the EFT menu drops in an export are its own; the
##   smoke run is wired to its switch.

const SHIPPED := ["res://game", "res://framework", "res://modules", "res://taipei101", "res://assets", "res://addons"]
const LEFT_OUT := ["res://demo/", "res://modules/cogito_kit/demo_scenes/", "res://documentation/", "res://docs/", "res://tools/", "res://taipei101/tools/"]


func _left_out(path: String) -> bool:
	return LEFT_OUT.any(func(p): return path.begins_with(p))


func _matches(path: String, filters: String) -> bool:
	var rel := path.trim_prefix("res://")
	for f in filters.split(","):
		f = f.strip_edges()
		if f != "" and (rel.match(f) or rel.get_file().match(f)):
			return true
	return false


func run() -> void:
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg loads")
	var presets := {}
	for s in cfg.get_sections():
		if s.begins_with("preset.") and !s.ends_with(".options"):
			presets[cfg.get_value(s, "name")] = s
	var ok_presets := presets.has("Linux") and presets.has("Windows")
	var inc := ""
	var exc := ""
	if ok_presets:
		for n in ["Linux", "Windows"]:
			var s : String = presets[n]
			ok_presets = ok_presets and String(cfg.get_value(s, "export_path")).begins_with("exports/") and cfg.get_value(s + ".options", "binary_format/architecture") == "x86_64"
		inc = cfg.get_value(presets.Linux, "include_filter")
		exc = cfg.get_value(presets.Linux, "exclude_filter")
		ok_presets = ok_presets and inc == cfg.get_value(presets.Windows, "include_filter") and exc == cfg.get_value(presets.Windows, "exclude_filter")
	check(ok_presets and platform_ok(cfg, presets), "presets Linux and Windows (x86_64, into exports/, the same filters; platforms %s)" % [presets.keys()])
	var exc_all := LEFT_OUT.all(func(p): return exc.contains(String(p).trim_prefix("res://") + "*"))
	check(["*.json", "*.csv", "*.txt"].all(func(f): return inc.contains(f)) and exc_all,
		"include filter %s; exclude filter leaves out %s" % [inc, LEFT_OUT.map(func(p): return String(p).trim_prefix("res://"))])

	# Data files under shipped folders: all included, none excluded.
	var data := []
	for root in SHIPPED:
		data.append_array(TestPlan.files_in(root, [".json", ".csv", ".txt"]))
	data = data.filter(func(f): return !_left_out(f))
	var not_in := data.filter(func(f): return !_matches(f, inc) or _matches(f, exc))
	check(data.size() >= 25 and not_in.is_empty(), "%d data files (json, csv, txt) under shipped folders, all in the builds %s" % [data.size(), not_in.slice(0, 5)])

	# Dependencies and script references to left-out files.
	var res_files := []
	for root in SHIPPED:
		res_files.append_array(TestPlan.files_in(root, [".tscn", ".tres", ".res", ".scn"]))
	res_files = res_files.filter(func(f): return !_left_out(f))
	var bad_deps := []
	for f in res_files:
		for d in ResourceLoader.get_dependencies(f):
			var path : String = d.get_slice("::", 2) if d.contains("::") else d
			if _left_out(path):
				bad_deps.append("%s -> %s" % [f, path])
	var bad_scripts := []
	var re := RegEx.create_from_string("\"res://(demo|tools|documentation|docs|modules/cogito_kit/demo_scenes|taipei101/tools)/")
	for root in SHIPPED:
		for f in TestPlan.scripts_in(root):
			if !_left_out(f) and f != "res://game/debug/test_menu.gd" and re.search(FileAccess.get_file_as_string(f)):      # (its list for the makers: checked below)
				bad_scripts.append(f)
	check(res_files.size() > 500 and bad_deps.is_empty() and bad_scripts.is_empty(),
		"%d shipped scenes and resources depend on nothing left out %s; no shipped script names a left-out path %s" % [res_files.size(), bad_deps.slice(0, 4), bad_scripts.slice(0, 4)])

	# The main menu.
	var menu := await open_scene("res://game/menus/eft_main_menu.tscn")
	await frames(5)
	var sub := menu.find_child("TitleLabel2", true, false) as Label
	var version := String(ProjectSettings.get_setting("application/config/version", ""))
	var fw := menu.find_child("MainMenu", true, false)
	check(version.length() >= 5 and sub != null and sub.text.ends_with("v" + version) and EFTMainMenu.version() == version and !EFTMainMenu.is_export(),
		"the menu shows the version: '%s' (not an export here)" % [sub.text if sub else ""])
	var in_build := TestMenu.makers(true).map(func(m: Array) -> String: return m[0])
	check(in_build == ["free_roam"] and !_left_out(TestMenu.makers(true)[0][2]) and TestMenu.makers(false).size() == 3 and fw.extra_entries.is_empty(), "of what is for the makers a finished build has free roam only %s; none of it is on the title" % [in_build])
	# Framework: an entry whose scene is not there gets no button.
	var fwm := (load("res://framework/ui/menus/Scenes/main_menu.tscn") as PackedScene).instantiate() if ResourceLoader.exists("res://framework/ui/menus/Scenes/main_menu.tscn") else null
	if fwm == null:
		fwm = fw.duplicate()
	fwm.extra_entries = {"Here": "res://game/menus/eft_main_menu.tscn", "Not in this build": "res://demo/not_there.tscn"}
	get_tree().root.add_child(fwm)
	await frames(3)
	var here := fwm.find_child("Extra_Here", true, false) != null
	var gone := fwm.find_child("Extra_" + "Not in this build".validate_node_name(), true, false) == null
	fwm.queue_free()
	var src := FileAccess.get_file_as_string("res://game/menus/eft_main_menu.gd")
	check(here and gone and src.contains("SmokeTest.run") and EFTMainMenu.SMOKE_ARG == "--smoke-test",
		"an entry for a scene left out of the build gets no button (one that is there does); --smoke-test starts SmokeTest")


func platform_ok(cfg: ConfigFile, presets: Dictionary) -> bool:
	return cfg.get_value(presets.Linux, "platform") == "Linux/X11" and cfg.get_value(presets.Windows, "platform") == "Windows Desktop"
