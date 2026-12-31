class_name StoreDoorLeaf
extends AnimatableBody3D
## A sliding door leaf of a convenience store (WP-033/115). Unpowered and stuck: "Pry open / smash"
## through the store's StorePower; powered, the doors open by themselves.

signal object_state_updated(interaction_text: String)

var power : StorePower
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
		power.door_interact(pic)


func sync() -> void:
	interaction_text = power.door_text() if power else ""
	for n in interaction_nodes:
		n.is_disabled = interaction_text == ""
	object_state_updated.emit(interaction_text)
