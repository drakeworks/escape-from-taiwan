extends Node
## Accessibility autoload (WP-098 stage 1, D-166): the player's accessibility options, saved to
## user://accessibility.cfg and applied at start-up.
## - Subtitles: on or off; size small, medium (default) or large.
## - Colour vision: normal, deuteranopia, protanopia or tritanopia. [method colour] gives the HUD's colours
##   for the chosen palette (the survival bars, hit markers, the hurt arc, the mission tracker), chosen so the
##   bars stay apart as each deficiency sees them (their icons and numbers stay too).
## - Effects: camera shake when hit, the infection's blur (both read as project settings by their systems).
## - Reduced motion (WP-150, D-216): one switch that stills the screen: the menu backdrop (searchlight, drift,
##   rain), head bob, the weapon's sway and bob and the camera shake. The player's own head bob and shake options
##   are kept and come back when it is off. [method motion] gives 0 or 1 to whoever moves the view.
## - Blood (WP-206): "full", "less" (small marks, none on walls, no pools) or "none" (ImpactFx.gore, the hurt overlay).
## - Frame rate (WP-161, D-234): a small corner readout of the frame rate and frame times, in release builds
##   too, so the owner can measure a real GPU (KI-004). Off by default.
## - Play log (WP-162, D-236): a local log of each playthrough (PlayLog), on by default; nothing leaves the computer.
## - Difficulty (WP-098 stage 2, D-167): easy, normal or hard: the damage Zhen takes, how many infected a
##   region holds at once (from the next region loaded) and how much loot a container gives.
## Changes apply at once (signal changed) and are saved.

signal changed

const PATH := "user://accessibility.cfg"
const VISIONS := ["normal", "deuteranopia", "protanopia", "tritanopia"]
const SUBTITLE_SIZES := [18, 22, 30]
const SHAKE_SETTING := "escape_from_taiwan/accessibility/camera_shake"
const INFECTION_SETTING := "escape_from_taiwan/accessibility/infection_visual_effects"

## Colours by key, per palette (normal: the game's own).
const PALETTES := {
	"normal": {
		&"health": Color(0.729, 0.0, 0.0), &"stamina": Color(1.0, 0.733, 0.161), &"hunger": Color(0.85, 0.55, 0.2),
		&"thirst": Color(0.3, 0.65, 0.95), &"fatigue": Color(0.62, 0.5, 0.9), &"serum": Color(0.2, 0.85, 0.8),
		&"hit_body": Color(1, 1, 1), &"hit_head": Color(1.0, 0.72, 0.15), &"hit_kill": Color(0.95, 0.15, 0.12),
		&"hurt": Color(0.9, 0.1, 0.08), &"current": Color(1.0, 0.85, 0.35), &"done": Color(0.6, 0.85, 0.6)},
	# Red-green and blue-yellow palettes: colour sets chosen by simulating each deficiency (Machado et al. 2009, as
	# test_eft_accessibility does) for the widest smallest gap between the six bars, then given by meaning.
	"deuteranopia": {&"health": Color(0.85, 0.1, 0.1), &"stamina": Color(0.94, 0.89, 0.26), &"hunger": Color(0.9, 0.6, 0.0), &"thirst": Color(0.0, 0.45, 0.7), &"fatigue": Color(0.98, 0.6, 0.7), &"serum": Color(0.34, 0.71, 0.91), &"hit_body": Color(1, 1, 1), &"hit_head": Color(0.3, 0.9, 0.9), &"hit_kill": Color(0.85, 0.1, 0.1), &"hurt": Color(0.85, 0.1, 0.1), &"current": Color(0.94, 0.89, 0.26), &"done": Color(0.34, 0.71, 0.91)},
	"protanopia": {&"health": Color(0.85, 0.1, 0.1), &"stamina": Color(0.94, 0.89, 0.26), &"hunger": Color(0.9, 0.6, 0.0), &"thirst": Color(0.0, 0.45, 0.7), &"fatigue": Color(0.34, 0.71, 0.91), &"serum": Color(0.3, 0.9, 0.9), &"hit_body": Color(1, 1, 1), &"hit_head": Color(0.3, 0.9, 0.9), &"hit_kill": Color(0.85, 0.1, 0.1), &"hurt": Color(0.85, 0.1, 0.1), &"current": Color(0.94, 0.89, 0.26), &"done": Color(0.34, 0.71, 0.91)},
	"tritanopia": {&"health": Color(0.85, 0.1, 0.1), &"stamina": Color(0.94, 0.89, 0.26), &"hunger": Color(0.98, 0.6, 0.7), &"thirst": Color(0.3, 0.9, 0.9), &"fatigue": Color(0.6, 0.9, 0.2), &"serum": Color(0.0, 0.62, 0.45), &"hit_body": Color(1, 1, 1), &"hit_head": Color(0.3, 0.9, 0.9), &"hit_kill": Color(0.85, 0.1, 0.1), &"hurt": Color(0.85, 0.1, 0.1), &"current": Color(0.94, 0.89, 0.26), &"done": Color(0.3, 0.9, 0.9)},
}

var subtitles := true
var subtitle_size := 1
var vision := "normal"
var camera_shake := true
var infection_effects := true
## WP-150: stills the menu backdrop, head bob, weapon sway and bob, and the camera shake.
var reduced_motion := false
## WP-206: how much blood is shown: "full", "less" or "none".
var gore := "full"
const GORES := ["full", "less", "none"]
## WP-211: how often Zhen and the people with him speak between scenes (Remarks): "often", "sometimes" or "never".
var remarks := "often"
const REMARKS := ["often", "sometimes", "never"]
## WP-247: a control is named on the screen when it is first of use (Lessons).
var lessons := true
## WP-161: the frame-rate readout (FrameTimeOverlay).
var show_frame_rate := false
## WP-162: the local play log (PlayLog), on by default.
var play_log := true
## "easy", "normal" or "hard".
var difficulty := "normal"
const DIFFICULTIES := ["easy", "normal", "hard"]
## Per difficulty: damage taken by the player, the regions' infected budget, loot rolls.
const DIFFICULTY := {
	"easy": {"damage": 0.5, "infected": 0.6, "loot": 1.4},
	"normal": {"damage": 1.0, "infected": 1.0, "loot": 1.0},
	"hard": {"damage": 1.5, "infected": 1.4, "loot": 0.7},
}
## Tests point this elsewhere.
var path := PATH


func _ready() -> void:
	load_file()


## The colour of [param key] in the chosen palette ([param fallback] if the palette has none).
func colour(key: StringName, fallback := Color.WHITE) -> Color:
	var p : Dictionary = PALETTES.get(vision, PALETTES["normal"])
	return p.get(key, fallback)


func _factor(key: String) -> float:
	return float((DIFFICULTY.get(difficulty, DIFFICULTY["normal"]) as Dictionary)[key])


## The share of damage the player takes (Damageable).
func damage_factor() -> float:
	return _factor("damage")


## The scale of a region's infected budget (PopulationManager).
func infected_factor() -> float:
	return _factor("infected")


## The scale of a container's loot rolls (LootContainer).
func loot_factor() -> float:
	return _factor("loot")


## 0 with reduced motion on, else 1: the scale for movement that is only for show (WP-150).
func motion() -> float:
	return 0.0 if reduced_motion else 1.0


func subtitle_font_size() -> int:
	return SUBTITLE_SIZES[clampi(subtitle_size, 0, SUBTITLE_SIZES.size() - 1)]


func set_option(key: String, value) -> void:
	set(key, value)
	apply()
	save()


func apply() -> void:
	ProjectSettings.set_setting(SHAKE_SETTING, camera_shake and !reduced_motion)
	ProjectSettings.set_setting(INFECTION_SETTING, infection_effects)
	changed.emit()


func reset() -> void:
	subtitles = true
	subtitle_size = 1
	vision = "normal"
	camera_shake = true
	infection_effects = true
	reduced_motion = false
	gore = "full"
	remarks = "often"
	lessons = true
	show_frame_rate = false
	play_log = true
	difficulty = "normal"
	apply()
	save()


func save() -> void:
	var cf := ConfigFile.new()
	for k in ["subtitles", "subtitle_size", "vision", "camera_shake", "infection_effects", "reduced_motion", "gore", "remarks", "lessons", "show_frame_rate", "play_log", "difficulty"]:
		cf.set_value("accessibility", k, get(k))
	cf.save(path)


func load_file() -> void:
	var cf := ConfigFile.new()
	if cf.load(path) == OK:
		subtitles = bool(cf.get_value("accessibility", "subtitles", true))
		subtitle_size = clampi(int(cf.get_value("accessibility", "subtitle_size", 1)), 0, SUBTITLE_SIZES.size() - 1)
		var v := String(cf.get_value("accessibility", "vision", "normal"))
		vision = v if VISIONS.has(v) else "normal"
		camera_shake = bool(cf.get_value("accessibility", "camera_shake", true))
		infection_effects = bool(cf.get_value("accessibility", "infection_effects", true))
		reduced_motion = bool(cf.get_value("accessibility", "reduced_motion", false))
		var g := String(cf.get_value("accessibility", "gore", "full"))
		gore = g if GORES.has(g) else "full"
		var r := String(cf.get_value("accessibility", "remarks", "often"))
		remarks = r if REMARKS.has(r) else "often"
		lessons = bool(cf.get_value("accessibility", "lessons", true))
		show_frame_rate = bool(cf.get_value("accessibility", "show_frame_rate", false))
		play_log = bool(cf.get_value("accessibility", "play_log", true))
		var d := String(cf.get_value("accessibility", "difficulty", "normal"))
		difficulty = d if DIFFICULTIES.has(d) else "normal"
	apply()
