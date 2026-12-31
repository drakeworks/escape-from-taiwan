extends Node
## Routes autoload (WP-088, D-144): the escape routes in res://game/routes/ (RouteDefinition) and where the player
## stands with each.
## - Known: once one of its known_flags is set (the story opens them: the boat when Chen joins, the plane when Amy
##   is met, the ship after Colonel Ho's check, the freighter after Boss Fei's terms, staying after the lab).
## - Ready: known, and every need that is not checked at the departure met (flags, items, standing).
## - Committed: Act 4's choice of one route (the bible: "the player commits to one route, or to staying"); final.
## - Departed: left by the committed route, its departure-time needs met (no fever, the hour); consumed items
##   taken. WP-089's endings read [member departed].
## - WP-082 stage 3 (D-148): once Act 3 is over, each known route's Act 4 mission (RouteDefinition.mission) is begun
##   in story mode (not one completed or marked done, "<id>_done", nor one a mission_unless flag rules out).
## - Hints when a route becomes known and when it becomes ready (checked every second); saved under "routes"
##   (priority 25, after the factions); a save from before WP-088 does not repeat the hints for routes already
##   known; a new game resets.

signal route_known(id: StringName)
signal route_ready(id: StringName)
signal route_committed(id: StringName)
signal route_departed(id: StringName)

const ROOT := "res://game/routes"
const SAVE_KEY := "routes"
## WP-082 stage 1 (D-146): the choice opens when Act 3 is over (the last ship announced, every route in sight).
const COMMIT_FLAG := "a3_done"
## WP-082 stage 5a (D-152): no route leaves before the last night is over (LastNight). "" none.
const LAST_NIGHT_FLAG := "a4_last_night_done"
const LAST_NIGHT_GAP := "the last night: Penglai has not come for Zhen yet"

## id -> RouteDefinition
var definitions := {}
var committed : StringName = &""
var departed : StringName = &""
## Routes whose "known" and "ready" hints were given.
var told_known : Array[StringName] = []
var told_ready : Array[StringName] = []
var _timer := 0.0


func _ready() -> void:
	_scan(ROOT)
	CogitoSceneManager.register_save_provider(self)
	if CogitoSceneManager.has_signal(&"new_game_started"):
		CogitoSceneManager.new_game_started.connect(reset)


func _scan(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for f in dir.get_files():
		f = f.trim_suffix(".remap")
		if f.ends_with(".tres") or f.ends_with(".res"):
			var r := load(dir_path.path_join(f))
			if r is RouteDefinition:
				definitions[r.id] = r


func definition(id: StringName) -> RouteDefinition:
	return definitions.get(id)


## The routes in the bible's order (as their files are numbered).
func ids() -> Array:
	var out := definitions.keys()
	out.sort_custom(func(a, b): return String((definitions[a] as RouteDefinition).resource_path) < String((definitions[b] as RouteDefinition).resource_path))
	return out


func _mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


#region State
func is_known(id: StringName) -> bool:
	var def := definition(id)
	if def == null:
		return false
	var mm := _mm()
	for f in def.known_flags:
		if mm and mm.has_flag(f):
			return true
	return false


## Whether one need is met now (at_departure needs too: the Routes page shows them live).
func requirement_met(def: RouteDefinition, r: RouteRequirement) -> bool:
	var mm := _mm()
	match r.kind:
		RouteRequirement.Kind.FLAG:
			for f in r.key.split("|"):
				if mm and mm.has_flag(f.strip_edges()):
					return true
			return false
		RouteRequirement.Kind.ITEM:
			return _count(StringName(r.key)) >= maxi(1, int(r.value))
		RouteRequirement.Kind.STANDING:
			var fa := get_node_or_null(^"/root/Factions")
			return fa != null and fa.standing(StringName(r.key)) >= int(r.value)
		RouteRequirement.Kind.CLEAN:
			return clean(StringName(r.key))
		RouteRequirement.Kind.HOURS:
			return in_hours(r.value, clock())
	return false


## [text, met, at_departure] for each need of [param id].
func status(id: StringName) -> Array:
	var def := definition(id)
	var out := []
	if def:
		for r in def.requirements:
			out.append([r.text, requirement_met(def, r), r.at_departure])
	return out


func is_ready(id: StringName) -> bool:
	var def := definition(id)
	if def == null or !is_known(id):
		return false
	for r in def.requirements:
		if !r.at_departure and !requirement_met(def, r):
			return false
	return true


## "" if Zhen can leave by [param id] now, else why not.
func departure_gap(id: StringName) -> String:
	var def := definition(id)
	if def == null:
		return "no such route"
	if departed != &"":
		return "already gone"
	if committed != id:
		return "not the route you chose" if committed != &"" else "choose this route first"
	for r in def.requirements:
		if !requirement_met(def, r):
			return r.text
	var mm := _mm()
	if LAST_NIGHT_FLAG != "" and (mm == null or !mm.has_flag(LAST_NIGHT_FLAG)):
		return LAST_NIGHT_GAP
	return ""


## True once Act 3 is over and a route may be chosen.
func can_choose() -> bool:
	var mm := _mm()
	return COMMIT_FLAG == "" or (mm != null and mm.has_flag(COMMIT_FLAG))


## Act 4's choice: commits to [param id] (final). Returns "" or why not.
func commit(id: StringName) -> String:
	if definition(id) == null:
		return "no such route"
	if !can_choose():
		return "too soon to choose"
	if !is_known(id):
		return "you do not know this way out yet"
	if committed != &"":
		return "" if committed == id else "you have chosen %s" % definition(committed).title
	committed = id
	route_committed.emit(id)
	return ""


## Leaves by the committed route if every need is met (consumed items taken). Returns "" or the unmet need.
func depart(id: StringName) -> String:
	var gap := departure_gap(id)
	if gap != "":
		return gap
	var def := definition(id)
	for r in def.requirements:
		if r.kind == RouteRequirement.Kind.ITEM and r.consumed:
			StoryKit.take(get_tree(), StringName(r.key), maxi(1, int(r.value)))
	departed = id
	route_departed.emit(id)
	return ""
#endregion


#region Checks
## No fever: the infection clear or held down by a suppressant; or the faction ([param trust_faction]) trusts Zhen.
func clean(trust_faction: StringName = &"") -> bool:
	var fa := get_node_or_null(^"/root/Factions")
	if trust_faction != &"" and fa and fa.definition(trust_faction) and fa.at_least(trust_faction, fa.Tier.TRUSTED):
		return true
	var p := StoryKit.player(get_tree())
	var inf := p.get_node_or_null(^"Infection") as Infection if p else null
	return inf == null or inf.stage == 0 or inf.is_suppressed()


## The hour (0-24) on the world's clock (12 with no clock).
func clock() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.get("time_of_day")) if env else 12.0


## True if [param hour] is inside "from-to" (wrapping past midnight when from > to).
static func in_hours(window: String, hour: float) -> bool:
	var p := window.split("-")
	if p.size() != 2:
		return true
	var a := float(p[0])
	var b := float(p[1])
	return (hour >= a and hour < b) if a <= b else (hour >= a or hour < b)


func _count(item: StringName) -> int:
	return StoryKit.count(get_tree(), item)
#endregion


func _process(delta: float) -> void:
	_timer += delta
	if _timer < 1.0:
		return
	_timer = 0.0
	begin_missions()
	for id in ids():
		if !told_known.has(id) and is_known(id):
			told_known.append(id)
			route_known.emit(id)
			_hint("A way off the island: %s (%s). What it needs is in the journal (J)." % [definition(id).title, definition(id).from_text])
		if told_known.has(id) and !told_ready.has(id) and is_ready(id):
			told_ready.append(id)
			route_ready.emit(id)
			_hint("%s: everything it needs is in hand." % definition(id).title)


## Begins the Act 4 missions of the known routes once Act 3 is over (story mode). Returns those begun.
func begin_missions() -> Array:
	var out := []
	var mm := _mm()
	var gm := get_node_or_null(^"/root/GameMode")
	if mm == null or !can_choose() or (gm and !gm.is_story()):
		return out
	for id in ids():
		var def := definition(id)
		if def.mission == &"" or !is_known(id) or mm.definition(def.mission) == null:
			continue
		if mm.is_active(def.mission) or mm.is_completed(def.mission) or mm.has_flag(String(def.mission) + "_done"):
			continue
		var ruled_out := false
		for f in def.mission_unless:
			ruled_out = ruled_out or mm.has_flag(f)
		if !ruled_out and mm.start(def.mission):
			out.append(def.mission)
	return out


func _hint(text: String) -> void:
	var mm := _mm()
	var p = mm.player() if mm else null
	var pic = p.get("player_interaction_component") if p else null
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 25   # after the missions (10) and the factions (20)


func get_save_data() -> Variant:
	return {"committed": String(committed), "departed": String(departed),
		"told_known": told_known.map(func(x): return String(x)), "told_ready": told_ready.map(func(x): return String(x))}


func apply_save_data(data: Variant) -> void:
	reset()
	if typeof(data) != TYPE_DICTIONARY:
		return
	committed = StringName(data.get("committed", ""))
	departed = StringName(data.get("departed", ""))
	for x in data.get("told_known", []):
		told_known.append(StringName(x))
	for x in data.get("told_ready", []):
		told_ready.append(StringName(x))


## A save from before WP-088: the routes its flags already open are not announced again.
func reset_save_data() -> void:
	reset()
	for id in ids():
		if is_known(id):
			told_known.append(id)
			if is_ready(id):
				told_ready.append(id)


func reset() -> void:
	committed = &""
	departed = &""
	told_known.clear()
	told_ready.clear()
#endregion
