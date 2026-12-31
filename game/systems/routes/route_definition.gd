class_name RouteDefinition
extends Resource
## An escape route off the island (WP-088, D-144; the bible's section 8): where it leaves from, who controls it,
## when it becomes known, and its chain of needs (RouteRequirement). Routes (the autoload) tracks them; stage 2
## places the departure points.

@export var id : StringName
@export var title := ""
## Where it leaves from, for the Routes page ("Keelung harbour, the Port Authority's berth").
@export var from_text := ""
## The region the departure is in (RegionDefinition id), and the faction whose standing it rests on ("" none).
@export var region : StringName = &""
@export var faction : StringName = &""
## Known once any of these flags is set.
@export var known_flags : Array[String] = []
## How many can leave by it (the final choice, WP-089: one place too few). 0: as many as come.
@export var seats := 0
## One line on what makes it hard (the bible's complications).
@export_multiline var note := ""
@export var requirements : Array[RouteRequirement] = []
## WP-082 stage 3 (D-148): the Act 4 mission that gathers this route's needs, begun by Routes once Act 3 is over
## and the route is known (story mode), unless one of [member mission_unless] is set (staying: not if Dr. Lin was
## given up). "" none.
@export var mission : StringName = &""
@export var mission_unless : Array[String] = []
