extends StaticBody3D
## The prologue's shutter control (WP-071): hands the interaction to the FamiWayPrologue.

signal object_state_updated(interaction_text: String)

var label := "Use"
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	interaction_text = label
	object_state_updated.emit(interaction_text)


func interact(_pic) -> void:
	var pro := get_tree().current_scene as FamiWayPrologue
	if pro:
		pro.on_shutter_pulled()
