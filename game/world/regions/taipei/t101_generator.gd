extends StaticBody3D
## The Taipei 101 building generator in B2 (WP-049): an interactable whose behaviour is T101Access's.

signal object_state_updated(interaction_text: String)

var access : Node
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	sync()


func interact(pic) -> void:
	if access:
		access.generator_interact(pic)


func sync() -> void:
	interaction_text = access.generator_text() if access else "Generator"
	object_state_updated.emit(interaction_text)
