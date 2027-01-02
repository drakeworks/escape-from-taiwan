extends Resource
class_name MissionObjective
## One objective of a mission (WP-038, D-012). Kinds: FLAG (done when a global flag has a value) and
## MANUAL (progress reported through MissionManager.update_objective). WP-039 subclasses (collect,
## reach area, interact, kill infected, return to safehouse) report progress from game signals through an
## [ObjectiveWatcher].

enum Kind { FLAG, MANUAL }

## Unique within its mission.
@export var id : StringName
@export var text := ""
@export var kind : Kind = Kind.MANUAL
## Progress needed (MANUAL).
@export var goal := 1
## FLAG: the global flag and the value that completes the objective.
@export var flag := ""
@export var flag_value := true
## Optional objectives do not block completion.
@export var optional := false
## In a sequential mission an optional step can belong to a part of it (WP-258): it is on the list once the step [member from_step] is done, and off
## it again once [member until_step] is (empty: from the start, to the end).
@export var from_step : StringName = &""
@export var until_step : StringName = &""
## Marker shown by the HUD (an ObjectiveArea / ObjectiveTarget key); types default to their area or target.
@export var marker_id : StringName = &""


## Key of the world marker for this objective (empty: none).
func marker_key() -> StringName:
	return marker_id


## Runtime listener for signal-driven types (WP-039); null for FLAG / MANUAL.
func create_watcher(_mm: Node, _mission_id: StringName) -> RefCounted:
	return null
