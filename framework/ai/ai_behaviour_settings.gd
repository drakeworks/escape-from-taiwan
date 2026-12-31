@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name AIBehaviourSettings
extends Resource
## Tunable values for an [AIAgent] and its generic states. Share one .tres between many agents or give
## each its own. Contains movement/perception parameters only, no personality or game rules.

@export_group("Movement")
@export var walk_speed : float = 2.0
@export var run_speed : float = 4.5
@export var acceleration : float = 8.0
## Degrees per second.
@export var turn_speed_deg : float = 360.0
## Distance at which a navigation target counts as reached.
@export var arrive_distance : float = 0.6

@export_group("Idle / wander")
@export var idle_time_min : float = 1.0
@export var idle_time_max : float = 3.0
## Wander targets are picked within this radius of the agent's home position.
@export var wander_radius : float = 8.0

@export_group("Follow")
## Category in EntityRegistry used to find a follow target when none is given (e.g. &"player").
@export var follow_category : StringName = &"player"
## Start following when a target of follow_category is this close (0 = never auto-follow).
@export var follow_start_distance : float = 0.0
## Stop following beyond this distance.
@export var follow_stop_distance : float = 15.0
## Keep this distance from the follow target.
@export var follow_keep_distance : float = 2.0
@export var repath_interval : float = 0.5
