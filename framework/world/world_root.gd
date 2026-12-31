@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name WorldRoot
extends Node3D
## Root script for explorable 3D scenes. Optional, but gives a world a predictable shape:
##
## [codeblock]
## World (WorldRoot)
## ├─ Environment      (EnvironmentController + WorldEnvironment + sun)
## ├─ Static           (always-present geometry, terrain, navigation)
## ├─ Sections         (WorldSection nodes)
## │  └─ WorldStreamer
## ├─ Spawns / Connectors (Marker3D)
## ├─ Player, Player_HUD, PauseMenu
## [/codeblock]
##
## Implements the same connector contract as cogito_scene.gd, so scene transitions can place the player
## at a named Marker3D. Holds no gameplay rules.

signal world_ready(world: WorldRoot)

## Connector nodes used to place the player when arriving from another scene (by node name).
@export var connectors : Array[Node3D]
@export var environment_controller : EnvironmentController
@export var streamer : WorldStreamer


func _ready() -> void:
	add_to_group(&"world_root")
	if streamer == null:
		var found := find_children("", "WorldStreamer", true, false)
		streamer = found.front() if !found.is_empty() else null
	if environment_controller == null:
		var envs := find_children("", "EnvironmentController", true, false)
		environment_controller = envs.front() if !envs.is_empty() else null
	call_deferred("emit_signal", "world_ready", self)


## The player inside this world (during a scene swap the previous scene's player still exists).
func get_player() -> Node3D:
	for node in get_tree().get_nodes_in_group("Player"):
		if is_ancestor_of(node):
			return node as Node3D
	return null


## Called by the loading screen after a scene transition.
func move_player_to_connector(connector_name: String) -> void:
	var player := get_player()
	if player == null:
		return
	for node in connectors:
		if node and node.get_name() == connector_name:
			player.global_position = node.global_position
			player.global_rotation = node.global_rotation
			return
	push_warning("WorldRoot: no connector named %s" % connector_name)
