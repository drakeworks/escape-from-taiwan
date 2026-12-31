class_name RegionThreat
extends RefCounted
## WP-068 (D-186): a region's threat as the story goes and as the player thins the infected out.
## threat = the region's authored threat (RegionDefinition.threat)
##        + the story's effects on it (STORY: a flag set -> a change, as the outbreak spreads or a place is held)
##        - the infected the player has killed there (CULL_PER_KILL each, at most CULL_MAX),
## never below MIN. It scales the region's infected budget (PopulationManager, at the region's load), the travel
## offer names it ("Danger there: High"), and a mission can require a region's threat below a level
## (MissionDefinition.required_threat_below).
## The story part comes from the flags (nothing to save); the kills are RegionManager's (saved with it).

const MIN := 0.3
const CULL_PER_KILL := 0.004
const CULL_MAX := 0.25
## [flag, region, change]: the story's effects, in the order the story sets them.
const STORY := [
	["a2_done", &"taipei", 0.15],             # the second week: the city fills with the turned
	["a2_done", &"new_taipei", 0.1],
	["a3_night_held", &"new_taipei", -0.2],   # the Temple Watch held the fireworks night
	["a4_runway_cleared", &"songshan", -0.3], # the runway cleared for the plane
	["a4_last_night_started", &"keelung", 0.4],   # the last night: the port overrun
	["a4_last_night_done", &"keelung", -0.25],
]
## Levels by threat: [upper bound, word].
const LEVELS := [[0.9, "Low"], [1.2, "Moderate"], [1.5, "High"], [99.0, "Extreme"]]


## The story's change to [param id]'s threat now.
static func story(tree: SceneTree, id: StringName) -> float:
	var mm := tree.root.get_node_or_null(^"MissionManager") if tree else null
	var d := 0.0
	if mm == null:
		return d
	for e in STORY:
		if e[1] == id and mm.has_flag(e[0]):
			d += float(e[2])
	return d


## The kills' change to [param id]'s threat (negative or 0).
static func culled(tree: SceneTree, id: StringName) -> float:
	var rm := tree.root.get_node_or_null(^"RegionManager") if tree else null
	if rm == null:
		return 0.0
	return -minf(CULL_MAX, int(rm.kills.get(id, 0)) * CULL_PER_KILL)


## [param id]'s threat now.
static func value(tree: SceneTree, id: StringName) -> float:
	var rm := tree.root.get_node_or_null(^"RegionManager") if tree else null
	var def : RegionDefinition = rm.get_definition(id) if rm else null
	var base := def.threat if def else 1.0
	return maxf(MIN, base + story(tree, id) + culled(tree, id))


## The word for a threat value.
static func word(t: float) -> String:
	for l in LEVELS:
		if t < float(l[0]):
			return l[1]
	return "Extreme"


## The level's index (0 Low .. 3 Extreme) for a word (-1 unknown).
static func level_index(w: String) -> int:
	for i in LEVELS.size():
		if String(LEVELS[i][1]).to_lower() == w.to_lower():
			return i
	return -1
