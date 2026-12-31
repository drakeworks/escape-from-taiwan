extends Resource
class_name MissionDefinition
## A mission, authored only as a resource in res://game/missions/ (WP-038, D-012).

@export var id : StringName
@export var title := ""
@export_multiline var description := ""
## Who gives it (display only for now).
@export var giver := ""
## Hints shown when it starts and when it is completed (placeholder story text, WP-040).
@export_multiline var start_message := ""
@export_multiline var completion_message := ""

@export_group("Prerequisites")
## Missions that must be completed first.
@export var required_missions : Array[StringName] = []
## Global flags that must be true.
@export var required_flags : Array[String] = []
## Items the player must carry: item id -> count (not taken away).
@export var required_items := {}
## Faction id -> the lowest standing that lets the mission start (WP-055, Factions).
@export var required_standing := {}
## WP-068 (D-186): region id -> the threat level it must be below ("Moderate", "High", "Extreme"); e.g.
## {"keelung": "High"} starts only while Keelung is Low or Moderate.
@export var required_threat_below := {}

@export_group("Objectives")
## One objective at a time, in order (optional ones are always open); otherwise all at once.
@export var sequential := false
## All non-optional objectives complete the mission.
@export var objectives : Array[MissionObjective] = []

@export_group("Rewards")
## Item id -> count, put into the inventory (dropped at the player's feet if it does not fit).
@export var reward_items := {}
## Global flags set to true on completion.
@export var reward_flags : Array[String] = []
## Faction id -> standing added on completion (negative takes; WP-055, Factions).
@export var reward_standing := {}

@export_group("Failure")
## The mission fails as soon as any of these flags is true.
@export var fail_flags : Array[String] = []
## Minutes of active (unpaused) play to finish; 0 = no limit.
@export var time_limit_minutes := 0.0
## The mission fails when the player dies.
@export var fail_on_death := false
## Can be started again after it was completed or failed.
@export var repeatable := false


func objective(oid: StringName) -> MissionObjective:
	for o in objectives:
		if o.id == oid:
			return o
	return null
