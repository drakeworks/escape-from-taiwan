extends "res://tools/qa/test_case.gd"
## WP-187 (D-254): the wording rule (DEVELOPMENT_RULES, "Wording"). Players never see placeholder text; prompts and
## titles are in sentence case; an ellipsis is one character.
## - Static: every string in the game's scripts, resources and scenes (game/, taipei101/) is free of "[PLACEHOLDER"
##   and of a three-dot ellipsis; item and mission texts (descriptions, messages, titles) carry no placeholder and
##   no development note (a package, decision or milestone number). Mission titles
##   are chapter headings and keep title case. The voice script (voice_lines.csv) is the speech engine's input and
##   is exempt.
## - Live: every interaction prompt in Taipei (Xinyi South, the stores, Taipei 101's lobby) and Keelung, as the
##   player would see it once the objects have set their state, follows sentence case and is never a framework
##   default ("Interact", "Hold", "custom interaction").

const SCAN_DIRS := ["res://game", "res://taipei101"]
const SCAN_EXT := ["gd", "tres", "tscn"]
const REGIONS := ["res://game/world/regions/taipei/taipei_region.tscn", "res://game/world/regions/keelung/keelung_region.tscn"]
const DEFAULTS := ["Interact", "Hold", "custom interaction"]
## Capitalised words that are names, not title case.
const PROPER := ["Chou", "Kao", "Lane", "Fang", "General", "Tseng", "Bao", "No", "Sky", "Lobby", "FamiWay", "Taipei", "Xinyi", "Orient", "Star", "Keelung", "Tamsui", "Songshan", "Penglai",
	"Uncle", "Kao", "Lulu", "Zhen", "Grandma", "Lin", "Victor", "Chen", "Ko", "Maya", "Fei", "Lane", "Road", "Station",
	"Hub", "GO", "MRT", "ATM", "FM", "Nangang", "Miaokou", "Rensan", "Aisi", "Hui", "Bing", "Kenney", "Divine", "Slipper", "Rage"]


func _files(dir: String, out: Array) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		if f.get_extension() in SCAN_EXT:
			out.append(dir.path_join(f))
	for sub in d.get_directories():
		if !sub.begins_with("."):
			_files(dir.path_join(sub), out)


## Words written in title case: a capitalised word that does not start its clause (after ": ") and is not a name,
## an abbreviation or a floor. Text in parentheses (item lists, options) is not judged.
static func title_case_words(text: String) -> Array:
	var bad := []
	var plain := text
	var re := RegEx.create_from_string("\\([^)]*\\)")
	plain = re.sub(plain, "", true)
	for clause in plain.split(": "):
		var words := clause.strip_edges().split(" ", false)
		for i in range(1, words.size()):
			var w := words[i].strip_edges().trim_suffix(",").trim_suffix(".")
			if w.length() < 2 or w[0] != w[0].to_upper() or w[0] == w[0].to_lower():
				continue
			if w == w.to_upper() or RegEx.create_from_string("\\d").search(w) or w.split("-")[0] in PROPER or w in PROPER:
				continue
			bad.append(w)
	return bad


func run() -> void:
	# Static scan.
	var files := []
	for d in SCAN_DIRS:
		_files(d, files)
	var placeholder := []
	var dots := []
	var lit := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for path in files:
		var text := FileAccess.get_file_as_string(path)
		var n := 0
		for line in text.split("\n"):
			n += 1
			var code := line.strip_edges()
			if code.begins_with("#"):
				continue
			for m in lit.search_all(line):
				var s := m.get_string(1)
				if s.contains("[PLACEHOLDER"):
					placeholder.append("%s:%d" % [path, n])
				if s.contains("...") and !s.begins_with("res://"):
					dots.append("%s:%d %s" % [path, n, s.left(40)])
			var shown := false
			for field in ["description =", "descpription =", "start_message =", "completion_message =", "title ="]:
				shown = shown or code.begins_with(field)
			if path.ends_with(".tres") and shown and (code.to_lower().contains("placeholder") or RegEx.create_from_string("WP-\\d|D-\\d{3}|, M\\d\\)").search(code)):
				placeholder.append("%s:%d" % [path, n])
	check(files.size() > 500 and placeholder.is_empty(), "no placeholder text or development note in %d game files: %s" % [files.size(), placeholder])
	check(dots.is_empty(), "every ellipsis is one character (…): %s" % [dots])
	check(title_case_words("Coffee Machine (coffee / hot water)") == ["Machine"] and title_case_words("Call lift: Shuttle to Sky Lobby 35F").is_empty()
		and title_case_words("Build: Barricades (Wood Planks ×3)").is_empty(), "the sentence-case check itself (a title-case prompt is caught; names, clauses and item lists pass)")

	# Live prompts.
	PopulationManager.default_auto_spawn = false
	var prompts := {}
	for path in REGIONS:
		var before := _scene_id()   # an id: a lambda must not capture a scene that gets freed
		get_tree().change_scene_to_file(path)
		await wait_until(func(): return _scene_id() != before and get_tree().current_scene != null, 90.0)
		await seconds(20.0)   # streaming, stores and the objects' states
		for node in get_tree().root.find_children("*", "", true, false):
			var t = node.get("interaction_text")
			if t is String and t != "":
				prompts[t] = path.get_file().get_basename()
	var defaults := []
	var cased := []
	for t in prompts:
		if t in DEFAULTS:
			defaults.append(t)
		elif !t.begins_with("Talk to ") and !title_case_words(t).is_empty():
			cased.append(t)
	check(prompts.size() > 60, "%d different prompts seen in Taipei and Keelung" % prompts.size())
	check(defaults.is_empty(), "no framework default prompt (Interact, Hold, custom interaction): %s" % [defaults])
	check(cased.is_empty(), "every prompt in sentence case: %s" % [cased])
	check(prompts.keys().any(func(t): return t.begins_with("Build: ") and t.contains(" ×")), "safehouse builds list their parts as the inventory names them, with ×N")
