class_name StoreControl
extends StaticBody3D
## An interactable control of a store's power (WP-115): the breaker box and the generator. Text and
## behaviour come from the StorePower.

signal object_state_updated(interaction_text: String)

var power : StorePower
var label := "Control"
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	sync()


func interact(pic) -> void:
	if power:
		power.control_interact(self, pic)


func sync() -> void:
	interaction_text = power.control_text(self) if power else label
	object_state_updated.emit(interaction_text)
