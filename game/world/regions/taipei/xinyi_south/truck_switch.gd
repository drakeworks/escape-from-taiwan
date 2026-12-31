class_name TruckSwitch
extends StaticBody3D
## The garbage truck's music switch at its rear control panel (WP-134): an interactable that turns the
## Für Elise loop off or on again. Text and behaviour come from the GarbageTruck.

signal object_state_updated(interaction_text: String)

var truck : GarbageTruck
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	sync()


func interact(pic) -> void:
	if truck:
		truck.toggle(pic)


func sync() -> void:
	interaction_text = ("Switch off the music" if truck.playing else "Switch the music on") if truck else "Switch"
	object_state_updated.emit(interaction_text)
