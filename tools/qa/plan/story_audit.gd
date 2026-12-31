class_name StoryAudit
extends RefCounted
## WP-097 stage 1 (D-170): a static audit of the story's wiring, so a typo or a lost link fails a test instead of
## leaving a mission that can never start or finish. It reads the definitions (missions, routes, dialogues), the
## game's sources and data (res://game: .gd, .tres, .tscn, .json, .csv) and checks:
## - missions: ids unique and named, objectives present with unique ids, required missions known, no cycle, no
##   mission needing a later act's mission (ids a1_..a4_);
## - flags: every flag a mission, route, dialogue condition or the endings read is produced: a mission's reward,
##   or written in game code or data outside the readers (missions, routes, Ending) — as the exact string, by a
##   format string ("a4_wreck_%d"), or as a prefix joined in code ("a4_stays_" + id) with the rest named as a
##   string in the same file; a route's "a|b" need counts each flag;
## - starters: every mission's id appears in game code or data outside game/missions (a director, a dialogue's
##   START_MISSION, a route's mission, a kiosk board);
## - markers and objective targets (marker_id, target_id, area_id): named somewhere outside game/missions;
## - items (required, rewards, collect objectives, route needs, dialogue gives, takes and conditions) known to the
##   ItemDatabase; collect categories used by some item; factions known; route regions known; route missions known;
## - endings: every route has its two titles and texts.
## "Produced somewhere" is a static guarantee only: it does not prove the producing code runs. The act tests do.

const READERS := ["res://game/missions/", "res://game/routes/", "res://game/systems/endings/"]
const MISSIONS_PREFIX := "res://game/missions/"
const EXTS := [".gd", ".tres", ".tscn", ".json", ".csv"]

## Inputs (set by [method from_game] or by a test).
var missions : Array = []          # MissionDefinition
var routes : Array = []            # RouteDefinition
var dialogues : Array = []         # DialogueDefinition
var item_ids : Array = []          # StringName
var categories : Array = []        # StringName
var faction_ids : Array = []       # StringName
var region_ids : Array = []        # StringName
var ending_flags : Array = []      # String: flags Ending reads
var ending_titles := {}            # route id -> [good, bitter]
var ending_texts := {}
## path -> text, the game's sources and data.
var corpus := {}

## Outputs: category -> [problem strings].
var problems := {}
var order : Array = []             # mission ids, prerequisites first
## Information, not a problem: reward flags no code, data, route or ending names outside game/missions (some are
## read through a pattern, such as Routes' "<mission>_done"; others are kept for later content).
var unread_rewards : Array = []
var stats := {}

var _tokens := {}                  # quoted string -> [paths]
var _patterns : Array = []         # [RegEx, path] from format strings
var _prefixes : Array = []         # [prefix, path] from "prefix_" + suffix in code


## An audit of the game as it is (call inside a running tree: ItemDatabase and Factions are autoloads).
static func from_game(tree: SceneTree) -> StoryAudit:
	var a := StoryAudit.new()
	a.missions = TestPlan.missions()
	a.routes = TestPlan.routes()
	for p in TestPlan.files_in("res://game", [".tres"]):
		if FileAccess.get_file_as_string(p).contains("script_class=\"DialogueDefinition\""):
			var d = load(p)
			if d:
				a.dialogues.append(d)
	var db := tree.root.get_node_or_null(^"ItemDatabase")
	if db:
		for id in db._items:
			a.item_ids.append(StringName(id))
			var d := EFTItemData.of(db._items[id])
			if d and !a.categories.has(d.category):
				a.categories.append(d.category)
	var f := tree.root.get_node_or_null(^"Factions")
	if f:
		a.faction_ids = f.ids().map(func(x): return StringName(x))
	for r in TestPlan.regions():
		a.region_ids.append(r.id)
	a.ending_flags = ending_reads()
	a.ending_titles = Ending.TITLES
	a.ending_texts = Ending.TEXTS
	a.corpus = load_corpus()
	return a


static func load_corpus() -> Dictionary:
	var out := {}
	for p in TestPlan.files_in("res://game", EXTS):
		out[p] = FileAccess.get_file_as_string(p)
	return out


## The flags game/systems/endings/ending.gd reads: f("..."), and the flag lists it holds (EVIDENCE, ROUTE_BITTER).
## A read built from a prefix (f("a4_stays_" + ...)) is left out.
static func ending_reads() -> Array:
	var src := FileAccess.get_file_as_string("res://game/systems/endings/ending.gd")
	var out := []
	for m in RegEx.create_from_string("\\bf\\(\"([a-z0-9_]+)\"\\)").search_all(src):
		if !out.has(m.get_string(1)):
			out.append(m.get_string(1))
	for f in Ending.EVIDENCE + Ending.ROUTE_BITTER.values():
		if !out.has(f):
			out.append(f)
	return out


func _add(cat: String, text: String) -> void:
	if !problems.has(cat):
		problems[cat] = []
	if !problems[cat].has(text):
		problems[cat].append(text)


func _index() -> void:
	_tokens.clear()
	_patterns.clear()
	_prefixes.clear()
	var pre := RegEx.create_from_string("\"([A-Za-z0-9_]+_)\"\\s*\\+")
	var tok := RegEx.create_from_string("\"([A-Za-z0-9_./%\\-]+)\"")
	for path in corpus:
		for m in tok.search_all(corpus[path]):
			var s := m.get_string(1)
			if !_tokens.has(s):
				_tokens[s] = []
			if !_tokens[s].has(path):
				_tokens[s].append(path)
			if String(path).ends_with(".gd") and (s.contains("%d") or s.contains("%s")) and s.replace("%d", "").replace("%s", "").length() > 2:   # ("%s%s" would let every name through)
				var rx := "^" + s.replace(".", "\\.").replace("%d", "[0-9]+").replace("%s", "[A-Za-z0-9_]+") + "$"
				_patterns.append([RegEx.create_from_string(rx), path])
		if String(path).ends_with(".gd"):
			for m in pre.search_all(corpus[path]):
				_prefixes.append([m.get_string(1), path])


static func _is_reader(path: String) -> bool:
	for r in READERS:
		if path.begins_with(r):
			return true
	return false


## True if [param s] is written somewhere outside the files that only read it ([param outside_missions_only]:
## only game/missions is left out, for ids and markers).
func written(s: String, outside_missions_only := false) -> bool:
	for path in _tokens.get(s, []):
		if (outside_missions_only and !String(path).begins_with(MISSIONS_PREFIX)) or (!outside_missions_only and !_is_reader(path)):
			return true
	for p in _patterns:
		if (outside_missions_only and !String(p[1]).begins_with(MISSIONS_PREFIX)) or (!outside_missions_only and !_is_reader(p[1])):
			if (p[0] as RegEx).search(s):
				return true
	# "a4_stays_" + id: the prefix in code, and the rest named as a string in the same file.
	for p in _prefixes:
		if s.begins_with(p[0]) and s.length() > String(p[0]).length() and ((outside_missions_only and !String(p[1]).begins_with(MISSIONS_PREFIX)) or (!outside_missions_only and !_is_reader(p[1]))):
			if (_tokens.get(s.substr(String(p[0]).length()), []) as Array).has(p[1]):
				return true
	return false


func run() -> StoryAudit:
	problems.clear()
	_index()
	var by_id := {}
	var rewards := {}
	for m in missions:
		for f in m.reward_flags:
			rewards[f] = true
	var produced := func(f: String) -> bool: return rewards.has(f) or written(f)

	# Missions: ids, objectives, prerequisites.
	for m in missions:
		var id := String(m.id)
		if id == "":
			_add("missions", "%s: no id" % m.resource_path)
			continue
		if by_id.has(id):
			_add("missions", "%s: id used twice (%s)" % [id, by_id[id].resource_path])
		by_id[id] = m
		if m.title.strip_edges() == "":
			_add("missions", "%s: no title" % id)
		if m.objectives.is_empty():
			_add("missions", "%s: no objectives" % id)
		var oids := {}
		for o in m.objectives:
			if o == null or String(o.id) == "":
				_add("missions", "%s: an objective without an id" % id)
				continue
			if oids.has(o.id):
				_add("missions", "%s: objective %s twice" % [id, o.id])
			oids[o.id] = true
	for m in missions:
		var id := String(m.id)
		for r in m.required_missions:
			if !by_id.has(String(r)):
				_add("prerequisites", "%s needs unknown mission %s" % [id, r])
			elif _act(String(r)) > _act(id):
				_add("prerequisites", "%s (act %d) needs %s from a later act (%d)" % [id, _act(id), r, _act(String(r))])
	order = _topo(by_id)

	# Flags read.
	for m in missions:
		var id := String(m.id)
		for f in m.required_flags:
			if !produced.call(f):
				_add("flags", "%s needs flag %s, which nothing sets" % [id, f])
		for f in m.fail_flags:
			if !produced.call(f):
				_add("flags", "%s fails on flag %s, which nothing sets" % [id, f])
		for o in m.objectives:
			if o and o.kind == MissionObjective.Kind.FLAG:
				if o.flag == "":
					_add("flags", "%s/%s: a flag objective without a flag" % [id, o.id])
				elif !produced.call(o.flag):
					_add("flags", "%s/%s waits for flag %s, which nothing sets" % [id, o.id, o.flag])

	# Starters, markers, targets.
	for m in missions:
		var id := String(m.id)
		if !written(id, true):
			_add("starters", "%s: nothing outside game/missions names it (no director, dialogue, route or board starts it)" % id)
		for o in m.objectives:
			if o == null:
				continue
			var names := []
			if String(o.marker_id) != "":
				names.append(["marker", String(o.marker_id)])
			if o is InteractObjective and String(o.target_id) != "":
				names.append(["target", String(o.target_id)])
			if (o is ReachAreaObjective or o is KillInfectedObjective) and String(o.area_id) != "":
				names.append(["area", String(o.area_id)])
			for n in names:
				if !written(n[1], true):
					_add("markers", "%s/%s: %s %s is placed nowhere in the game" % [id, o.id, n[0], n[1]])

	# Items, categories, factions.
	for m in missions:
		var id := String(m.id)
		for it in m.required_items:
			_item(id, "needs", it)
		for it in m.reward_items:
			_item(id, "rewards", it)
		for o in m.objectives:
			if o is CollectItemsObjective:
				if String(o.item_id) != "":
					_item("%s/%s" % [id, o.id], "collects", o.item_id)
				if String(o.category) != "" and !categories.has(StringName(o.category)):
					_add("items", "%s/%s collects category %s, which no item has" % [id, o.id, o.category])
		for fac in m.required_standing.keys() + m.reward_standing.keys():
			if !faction_ids.has(StringName(fac)):
				_add("factions", "%s names unknown faction %s" % [id, fac])

	# Routes.
	var route_ids := {}
	for r in routes:
		var rid := String(r.id)
		if route_ids.has(rid):
			_add("routes", "route %s twice" % rid)
		route_ids[rid] = true
		if r.known_flags.is_empty():
			_add("routes", "%s: no flag makes it known" % rid)
		for f in r.known_flags:
			if !produced.call(f):
				_add("routes", "%s becomes known by flag %s, which nothing sets" % [rid, f])
		for f in r.mission_unless:
			if !produced.call(f):
				_add("routes", "%s's mission is ruled out by flag %s, which nothing sets" % [rid, f])
		if String(r.mission) != "" and !by_id.has(String(r.mission)):
			_add("routes", "%s: unknown mission %s" % [rid, r.mission])
		if !region_ids.has(r.region):
			_add("routes", "%s: unknown region %s" % [rid, r.region])
		if String(r.faction) != "" and !faction_ids.has(r.faction):
			_add("routes", "%s: unknown faction %s" % [rid, r.faction])
		for q in r.requirements:
			match q.kind:
				RouteRequirement.Kind.FLAG:
					for f in q.key.split("|"):   # any of several
						if !produced.call(f):
							_add("routes", "%s needs flag %s, which nothing sets" % [rid, f])
				RouteRequirement.Kind.ITEM:
					_item("route " + rid, "needs", q.key)
				RouteRequirement.Kind.STANDING:
					if !faction_ids.has(StringName(q.key)):
						_add("routes", "%s needs standing with unknown faction %s" % [rid, q.key])

	# Dialogues held as resources.
	for d in dialogues:
		var did := String(d.resource_path.get_file().get_basename())
		var node_ids : Array = d.nodes.map(func(x): return x.id)
		if !node_ids.has(d.start):
			_add("dialogues", "%s starts at unknown node %s" % [did, d.start])
		for n in d.nodes:
			for nx in [n.next] + n.choices.map(func(ch): return ch.next):
				if String(nx) != "" and !node_ids.has(nx):
					_add("dialogues", "%s/%s leads to unknown node %s" % [did, n.id, nx])
			for a in n.actions:
				match a.kind:
					DialogueAction.Kind.START_MISSION:
						if !by_id.has(a.key):
							_add("dialogues", "%s/%s starts unknown mission %s" % [did, n.id, a.key])
					DialogueAction.Kind.GIVE_ITEM, DialogueAction.Kind.TAKE_ITEM:
						_item("%s/%s" % [did, n.id], "gives or takes", a.key)
					DialogueAction.Kind.CHANGE_STANDING:
						if !faction_ids.has(StringName(a.key)):
							_add("dialogues", "%s/%s changes unknown faction %s" % [did, n.id, a.key])
			for c in _conditions(n):
				match c.kind:
					DialogueCondition.Kind.FLAG:
						if !produced.call(c.key):
							_add("dialogues", "%s/%s asks flag %s, which nothing sets" % [did, n.id, c.key])
					DialogueCondition.Kind.MISSION_STATUS:
						if !by_id.has(c.key):
							_add("dialogues", "%s/%s asks unknown mission %s" % [did, n.id, c.key])
					DialogueCondition.Kind.ITEM_COUNT:
						_item("%s/%s" % [did, n.id], "counts", c.key)
					DialogueCondition.Kind.STANDING:
						if !faction_ids.has(StringName(c.key)):
							_add("dialogues", "%s/%s asks unknown faction %s" % [did, n.id, c.key])

	# Endings.
	for f in ending_flags:
		if !produced.call(f):
			_add("endings", "the endings read flag %s, which nothing sets" % f)
	for rid in route_ids:
		var t = ending_titles.get(StringName(rid), ending_titles.get(rid))
		var x = ending_texts.get(StringName(rid), ending_texts.get(rid))
		if !(t is Array) or t.size() != 2 or !(x is Array) or x.size() != 2:
			_add("endings", "route %s lacks its good and bitter titles and texts" % rid)

	unread_rewards.clear()
	for f in rewards:
		if !written(f, true):
			unread_rewards.append(f)
	unread_rewards.sort()
	stats = {"missions": missions.size(), "routes": routes.size(), "dialogues": dialogues.size(), "items": item_ids.size(),
		"factions": faction_ids.size(), "files": corpus.size(), "ending_flags": ending_flags.size(), "rewards": rewards.size()}
	return self


func _item(where: String, verb: String, id) -> void:
	if !item_ids.has(StringName(id)):
		_add("items", "%s %s unknown item %s" % [where, verb, id])


static func _conditions(n) -> Array:
	var out := []
	for ch in n.choices:
		out.append_array(ch.conditions)
	if "conditions" in n:
		out.append_array(n.conditions)
	return out


static func _act(id: String) -> int:
	if id.length() > 2 and id[0] == "a" and id[2] == "_" and id[1].is_valid_int():
		return int(id[1])
	return 0


## Mission ids with every prerequisite before the mission that needs it; a cycle is reported and its missions left
## out of the order.
func _topo(by_id: Dictionary) -> Array:
	var out := []
	var mark := {}   # id -> 1 visiting, 2 done
	var ids := by_id.keys()
	ids.sort()
	for id in ids:
		_visit(id, by_id, mark, out, [])
	return out


func _visit(id: String, by_id: Dictionary, mark: Dictionary, out: Array, path: Array) -> void:
	if mark.get(id, 0) == 2:
		return
	if mark.get(id, 0) == 1:
		_add("prerequisites", "cycle: %s" % " -> ".join(path + [id]))
		return
	mark[id] = 1
	for r in by_id[id].required_missions:
		if by_id.has(String(r)):
			_visit(String(r), by_id, mark, out, path + [id])
	mark[id] = 2
	out.append(id)


func count() -> int:
	var n := 0
	for c in problems:
		n += problems[c].size()
	return n


func report() -> String:
	var L := PackedStringArray()
	L.append("StoryAudit: %s" % [stats])
	for c in problems:
		for p in problems[c]:
			L.append("  [%s] %s" % [c, p])
	L.append("  order: %s" % ", ".join(order))
	return "\n".join(L)
