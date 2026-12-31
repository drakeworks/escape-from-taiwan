extends Node
## Factions autoload (WP-055, D-141): the player's standing with each faction defined in res://game/factions/
## (FactionDefinition), its tier, what changes it, and its save.
## - Standing: -100..100, clamped per faction. Tiers: HOSTILE (<= -50), WARY (-49..-10), NEUTRAL (-9..24),
##   FRIENDLY (25..59), TRUSTED (>= 60).
## - Changed by: mission rewards (MissionDefinition.reward_standing), story flags (FactionDefinition.flag_changes,
##   once each), dialogue (DialogueAction CHANGE_STANDING), trades (Trader), and hurting or killing the faction's
##   people (PenglaiGuard.faction). A change shows as a hint; a new tier says so.
## - Read by: guards (whether they fight: [method fights_on_sight], [method fights_in_territory]), missions
##   (MissionDefinition.required_standing), traders (no trade when hostile), dialogue (DialogueCondition STANDING).
## - Saved under "factions" after the missions (priority 20); a save from before WP-055 catches up from its
##   flags and completed missions. A new game resets everything.

signal standing_changed(id: StringName, old_value: int, new_value: int, reason: String)
signal tier_changed(id: StringName, old_tier: int, new_tier: int)

enum Tier { HOSTILE, WARY, NEUTRAL, FRIENDLY, TRUSTED }

const ROOT := "res://game/factions"
const SAVE_KEY := "factions"
const MIN := -100
const MAX := 100
## The lowest standing of each tier above HOSTILE.
const TIER_FLOORS := {Tier.WARY: -49, Tier.NEUTRAL: -9, Tier.FRIENDLY: 25, Tier.TRUSTED: 60}
const TIER_NAMES := ["Hostile", "Wary", "Neutral", "Friendly", "Trusted"]

## id -> FactionDefinition
var definitions := {}
## id -> int
var standings := {}
## Flags whose changes were applied (once each).
var applied : Array[String] = []
## Factions whose standing has changed (they show on the Standing screen even before their missions).
var touched : Array[StringName] = []
## False while a save is being applied (no hints).
var announce := true


func _ready() -> void:
	_scan(ROOT)
	reset()
	CogitoSceneManager.register_save_provider(self)
	if CogitoSceneManager.has_signal(&"new_game_started"):
		CogitoSceneManager.new_game_started.connect(reset)
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.flag_changed.connect(_on_flag_changed)


func _scan(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for f in dir.get_files():
		f = f.trim_suffix(".remap")
		if f.ends_with(".tres") or f.ends_with(".res"):
			var r := load(dir_path.path_join(f))
			if r is FactionDefinition:
				definitions[r.id] = r


func definition(id: StringName) -> FactionDefinition:
	return definitions.get(id)


func ids() -> Array:
	var out := definitions.keys()
	out.sort_custom(func(x, y): return String(x) < String(y))   # by name (StringNames do not sort alphabetically)
	return out


#region Standing
func standing(id: StringName) -> int:
	return int(standings.get(id, 0))


func tier(id: StringName) -> Tier:
	return tier_of(standing(id))


static func tier_of(value: int) -> Tier:
	if value >= TIER_FLOORS[Tier.TRUSTED]:
		return Tier.TRUSTED
	if value >= TIER_FLOORS[Tier.FRIENDLY]:
		return Tier.FRIENDLY
	if value >= TIER_FLOORS[Tier.NEUTRAL]:
		return Tier.NEUTRAL
	if value >= TIER_FLOORS[Tier.WARY]:
		return Tier.WARY
	return Tier.HOSTILE


static func tier_name(t: int) -> String:
	return TIER_NAMES[clampi(t, 0, TIER_NAMES.size() - 1)]


## A tier from its name ("hostile" … "trusted"), or -1.
static func tier_from_name(n: String) -> int:
	return TIER_NAMES.map(func(s): return s.to_lower()).find(n.strip_edges().to_lower())


func at_least(id: StringName, t: Tier) -> bool:
	return tier(id) >= t


func is_hostile(id: StringName) -> bool:
	return definitions.has(id) and tier(id) == Tier.HOSTILE


## Guards of this faction fight the player wherever they see them (their territory's edge still holds:
## PenglaiGuard.trespassing).
func fights_on_sight(id: StringName) -> bool:
	return id == &"" or !definitions.has(id) or tier(id) == Tier.HOSTILE


## Guards of this faction fight the player inside their territory (wary and neutral); friendly and trusted
## only if provoked.
func fights_in_territory(id: StringName) -> bool:
	return id == &"" or !definitions.has(id) or tier(id) <= Tier.NEUTRAL


## Adds [param delta] (clamped); returns the new standing. [param reason] goes into the hint.
func change(id: StringName, delta: int, reason := "") -> int:
	var def := definition(id)
	if def == null or delta == 0:
		return standing(id)
	return set_standing(id, standing(id) + delta, reason)


## As [method change], but never lifts standing above [param cap] (a lower standing is not raised past it;
## one already above it is left alone).
func change_capped(id: StringName, delta: int, cap: int, reason := "") -> int:
	var now := standing(id)
	if delta > 0 and now >= cap:
		return now
	return set_standing(id, mini(now + delta, cap) if delta > 0 else now + delta, reason)


func set_standing(id: StringName, value: int, reason := "") -> int:
	var def := definition(id)
	if def == null:
		push_warning("Factions: unknown faction %s" % id)
		return 0
	var old := standing(id)
	var v := clampi(value, maxi(def.min_standing, MIN), mini(def.max_standing, MAX))
	if v == old:
		return v
	standings[id] = v
	if !touched.has(id):
		touched.append(id)
	standing_changed.emit(id, old, v, reason)
	var ot := tier_of(old)
	var nt := tier_of(v)
	if ot != nt:
		tier_changed.emit(id, ot, nt)
	if announce:
		var what := "%s: %s" % [def.display_name, ("standing up" if v > old else "standing down")]
		if ot != nt:
			what += " – now %s" % tier_name(nt)
		_hint(what + (" (%s)" % reason if reason != "" else ""))
	return v


## True once the player has met the faction (a mission of theirs active or done, or a change in standing).
func is_known(id: StringName) -> bool:
	var def := definition(id)
	if def == null:
		return false
	if touched.has(id):
		return true
	var mm := get_node_or_null(^"/root/MissionManager")
	for m in def.known_missions:
		if mm and (mm.is_active(m) or mm.is_completed(m)):
			return true
	return false


## Mission rewards (MissionManager._grant_rewards calls this).
func apply_reward(changes: Dictionary, reason := "") -> void:
	for k in changes:
		change(StringName(k), int(changes[k]), reason)


## Mission prerequisites: "" if every faction's standing is at least its minimum, else why not.
func requirement_gap(required: Dictionary) -> String:
	for k in required:
		var id := StringName(k)
		if definition(id) == null:
			continue
		if standing(id) < int(required[k]):
			return "needs standing %d with %s" % [int(required[k]), definition(id).display_name]
	return ""
#endregion


#region Flags
func _on_flag_changed(flag: String, value: Variant) -> void:
	# Flags are not only booleans (the hospital's clock is a number: comparing it to true was a script error,
	# found by the full QA at 0129).
	if typeof(value) != TYPE_BOOL or !value or applied.has(flag):
		return
	_apply_flag(flag)


func _apply_flag(flag: String) -> void:
	var hit := false
	for id in ids():
		var def : FactionDefinition = definitions[id]
		if def.flag_changes.has(flag):
			hit = true
			change(id, int(def.flag_changes[flag]))
	if hit:
		applied.append(flag)
#endregion


func _hint(text: String) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	var p = mm.player() if mm else null
	var pic = p.get("player_interaction_component") if p else null
	if text != "" and pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 20   # after the missions (10): a save from before WP-055 catches up from them


func get_save_data() -> Variant:
	var s := {}
	for id in standings:
		s[String(id)] = int(standings[id])
	return {"standings": s, "applied": applied.duplicate(), "touched": touched.map(func(t): return String(t))}


func apply_save_data(data: Variant) -> void:
	reset()
	if typeof(data) != TYPE_DICTIONARY:
		return
	var s : Dictionary = data.get("standings", {})
	for k in s:
		if definitions.has(StringName(k)):
			var def : FactionDefinition = definitions[StringName(k)]
			standings[StringName(k)] = clampi(int(s[k]), def.min_standing, def.max_standing)
	for f in data.get("applied", []):
		applied.append(String(f))
	for t in data.get("touched", []):
		if definitions.has(StringName(t)):
			touched.append(StringName(t))


## A save from before WP-055: start from the defaults and catch up from what the save already holds (the flags
## set, the missions completed), quietly.
func reset_save_data() -> void:
	reset()
	announce = false
	var mm := get_node_or_null(^"/root/MissionManager")
	for id in ids():
		var def : FactionDefinition = definitions[id]
		for f in def.flag_changes:
			if mm and mm.has_flag(f) and !applied.has(f):
				_apply_flag(f)
	if mm:
		for mid in mm.definitions:
			var md = mm.definitions[mid]
			if mm.is_completed(mid) and !md.reward_standing.is_empty():
				apply_reward(md.reward_standing)
	announce = true


## Every faction back to its starting standing (new game).
func reset() -> void:
	standings.clear()
	applied.clear()
	touched.clear()
	for id in definitions:
		standings[id] = int((definitions[id] as FactionDefinition).start_standing)
#endregion
