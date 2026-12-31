class_name PowerUpgrades
extends RefCounted
## Power upgrades and lab formulas (WP-109, D-206). Each power has two upgrade tiers above its base:
## - I "Refined": 20% less serum and a quarter less
##   recharge. Needs the power's formula filed (its research note, item "formula_<power id>") and 1 serum sample.
## - II "Potent": as I, and the power's signature number is POTENCY times stronger (each effect says which: damage,
##   duration, reach or healing; PowerEffect.potency()). Needs 2 more serum samples.
## Work is done at a serum bench (SerumBench; the Nangang lab's Lab A). Research notes found anywhere are filed
## there (the note leaves the pocket); samples are used up.
## Global "power_upgrades": {"tiers": {power id: tier}, "formulas": [power ids]}, saved with the game.

const KEY := "power_upgrades"
const SAMPLE := &"serum_sample"
const MAX_TIER := 2
const SAMPLES := {1: 1, 2: 2}
const TIER_NAMES := ["", "I", "II"]
const COST_FACTOR := [1.0, 0.8, 0.8]
const COOLDOWN_FACTOR := [1.0, 0.75, 0.75]
const POTENCY := [1.0, 1.0, 1.3]


static func _state() -> Dictionary:
	var d = CogitoSceneManager.get_global(KEY, null)
	var out : Dictionary = (d as Dictionary).duplicate(true) if d is Dictionary else {}
	if !out.has("tiers"):
		out["tiers"] = {}
	if !out.has("formulas"):
		out["formulas"] = []
	return out


static func _save(d: Dictionary) -> void:
	CogitoSceneManager.set_global(KEY, d)


static func tier(power: StringName) -> int:
	return clampi(int(_state()["tiers"].get(String(power), 0)), 0, MAX_TIER)


static func known(power: StringName) -> bool:
	return (_state()["formulas"] as Array).has(String(power))


static func formula_item(power: StringName) -> StringName:
	return StringName("formula_" + String(power))


static func cost_factor(power: StringName) -> float:
	return COST_FACTOR[tier(power)]


static func cooldown_factor(power: StringName) -> float:
	return COOLDOWN_FACTOR[tier(power)]


static func potency(t: int) -> float:
	return POTENCY[clampi(t, 0, MAX_TIER)]


## "Lure Scream II" for a tier above the base.
static func title(power: StringName, display_name: String) -> String:
	var t := tier(power)
	return display_name if t == 0 else "%s %s" % [display_name, TIER_NAMES[t]]


## Files every research note in the inventory; returns the lines for the screen.
static func file_formulas(inv: InventoryPD, powers: Array) -> Array[String]:
	var lines : Array[String] = []
	var d := _state()
	for power in powers:
		var f := formula_item(power)
		if Money.count(inv, f) <= 0 or (d["formulas"] as Array).has(String(power)):
			continue
		Money.take(inv, f, 1)
		d["formulas"].append(String(power))
		lines.append("Filed: %s." % ItemDatabase.get_item(f).name)
	_save(d)
	return lines


## What the next tier needs, or why there is none ("" when it can be done now with [param inv]).
static func blocker(inv: InventoryPD, power: StringName) -> String:
	var t := tier(power)
	if t >= MAX_TIER:
		return "Fully refined."
	if !known(power):
		return "Needs its research note."
	var need : int = SAMPLES[t + 1]
	var have := Money.count(inv, SAMPLE)
	if have < need:
		return "Needs %d serum sample%s (%d carried)." % [need, "" if need == 1 else "s", have]
	return ""


## Refines [param power] one tier; returns "" or the reason it cannot.
static func upgrade(inv: InventoryPD, power: StringName) -> String:
	var why := blocker(inv, power)
	if why != "":
		return why
	var t := tier(power)
	Money.take(inv, SAMPLE, SAMPLES[t + 1])
	var d := _state()
	d["tiers"][String(power)] = t + 1
	_save(d)
	return ""


## The line describing a tier's effect.
static func describe(t: int) -> String:
	match t:
		1:
			return "Refined: 20% less serum, a quarter less recharge."
		2:
			return "Potent: as Refined, and 30% stronger."
	return "Base."
