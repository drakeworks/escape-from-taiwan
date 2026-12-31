class_name InfectedSpawnZone
extends Node3D
## A box where the PopulationManager keeps up to [member max_count] infected (WP-025, D-049).
## Spawn points are random points in the box snapped to the navmesh, outside safe zones, at least
## min_spawn_distance from the player and out of the player's view.

enum Respawn { NEVER, AFTER_TIME, ON_THREAT }

## Stable id (saved: a cleared zone stays cleared).
@export var zone_id : StringName = &""
@export var size := Vector3(8, 3, 8)
@export var max_count := 3
@export var respawn : Respawn = Respawn.AFTER_TIME
## Play-time minutes after clearing before an AFTER_TIME zone refills (no in-game clock yet: WP-044).
@export var respawn_minutes := 20.0
## Variant settings for its infected (null = the infected scene's default).
@export var settings : InfectedSettings

## Off until its area can host infected (WP-048: a streamed Taipei 101 floor waits for its navmesh).
var enabled := true
## Infected of this zone despawned for distance are remembered and come back (WP-048 floors), instead
## of the zone spawning fresh ones.
var store_on_despawn := false
## Zones sharing a group share one alive cap (PopulationManager.group_caps; WP-125: every Taipei 101
## mall level is seen at once through the atrium).
var group : StringName = &""

## Maintained by the manager.
var alive := 0


func _ready() -> void:
	add_to_group(&"infected_spawn_zone")


## A random point in the box (world space, at the box's floor).
func random_point(rng: RandomNumberGenerator) -> Vector3:
	var h := size * 0.5
	return global_transform * Vector3(rng.randf_range(-h.x, h.x), -h.y, rng.randf_range(-h.z, h.z))


func contains(point: Vector3) -> bool:
	var l := to_local(point)
	return absf(l.x) <= size.x * 0.5 + 0.01 and absf(l.z) <= size.z * 0.5 + 0.01 and absf(l.y) <= size.y * 0.5 + 1.0
