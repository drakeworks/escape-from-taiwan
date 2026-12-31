extends Area3D

## Filepath to scene this zone transitions to.
@export_file("*.tscn") var path_to_new_scene
## Name of connector node the player should transition to in target scene. This node needs to exist in the target scene and has to be added to the connector array of the target scene cogito_scene script.
@export var target_connector : String

var current_scene_statename : String
var current_scene_filepath : String
var _is_transitioning : bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	
func _on_body_entered(body: Node3D):
	if !body.is_in_group("Player"):
		return
	
	if _is_transitioning:
		return
	_is_transitioning = true
	CogitoSceneManager.transition_to_scene(path_to_new_scene, target_connector)
	
func _on_body_exited(body: Node3D):
	if !body.is_in_group("Player"):
		return

