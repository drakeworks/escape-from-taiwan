@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101Interiors
extends Node3D
## Interior root of the Taipei 101 level: owns the floor streamer and registers the floor builders.
## Floors are generated from [T101Spec] / [T101LiftPlan] when the player gets near them.

var streamer : T101FloorStreamer


func _ready() -> void:
	T101InteriorZones.register_all()
	streamer = T101FloorStreamer.new()
	streamer.name = "Floors"
	add_child(streamer)
	streamer.register("T", T101TowerFloor.build)
	streamer.register("P", T101Mall.build_level)
	streamer.register("K", T101Parking.build_level)
	# Build what the spawn point needs before the first frame is shown.
	streamer.load_now.call_deferred(streamer.desired_keys())


## Static caches must not outlive the level (Godot frees static RefCounted values after the servers at exit).
func _exit_tree() -> void:
	T101TowerFloor.zone_builders.clear()
	T101TowerFloor.extra_holes.clear()
	T101TowerFloor.special_builders.clear()
	T101Parking.clear_cache()
	T101Walkers.clear_cache()
	T101Offices.clear_cache()
	T101Fit.clear_cache()
	T101Materials.clear_cache()
