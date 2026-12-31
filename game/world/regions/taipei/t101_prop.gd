extends StaticBody3D
## A simple interactable on a streamed Taipei 101 floor (WP-050): a note, a radio. Calls [member action]
## with the interaction component; an ObjectiveTarget child reports it to missions.

signal object_state_updated(interaction_text: String)

var text := "Use"
var action : Callable
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	interaction_text = text
	object_state_updated.emit(interaction_text)
	# One added after the prop joined the tree counts too (the Anhe cat had none at all: WP-195).
	child_entered_tree.connect(func(c): if c is InteractionComponent and !interaction_nodes.has(c): interaction_nodes.append(c))


func interact(pic) -> void:
	if action.is_valid():
		action.call(pic)
