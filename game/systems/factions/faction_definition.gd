class_name FactionDefinition
extends Resource
## A faction (WP-055, D-141; the bible's section 6): who they are, where the player starts with them, and
## what moves their standing. Standing runs from -100 to 100 (Factions.MIN / MAX), clamped to
## [member min_standing]..[member max_standing]; its tier (hostile, wary, neutral, friendly, trusted)
## decides how its people treat the player and what it offers.

@export var id : StringName
@export var display_name := ""
@export var name_zh := ""
@export var leader := ""
## One line for the Standing screen: what they want and what they offer.
@export_multiline var note := ""
@export var start_standing := 0
## Penglai Security stays hostile whatever Zhen does (max -50): it wants him, not his help.
@export var min_standing := -100
@export var max_standing := 100
## The faction shows on the Standing screen once one of these missions is active or done (or its standing
## has changed).
@export var known_missions : Array[StringName] = []
## Choices: a story flag -> the standing it adds (negative takes), applied once, when the flag is first set.
@export var flag_changes := {}
## Hurting one of its people (the first hit on each), and killing one.
@export var attack_penalty := -10
@export var kill_penalty := -15
## Each trade with its trader adds [member trade_gain], but trading alone never lifts standing above
## [member trade_cap] (friendly takes missions and choices).
@export var trade_gain := 1
@export var trade_cap := 24
