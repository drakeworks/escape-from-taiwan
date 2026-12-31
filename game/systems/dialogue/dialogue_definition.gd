class_name DialogueDefinition
extends Resource
## A conversation, authored only as a resource in res://game/dialogues/ (WP-053, D-082).
## Branching nodes (DialogueNode) with conditional choices and actions; texts are English source
## strings that double as translation keys, so tr() localises them once translations exist.

@export var id : StringName = &""
@export var speaker := ""
@export var start : StringName = &"start"
@export var nodes : Array[DialogueNode] = []


func node(node_id: StringName) -> DialogueNode:
	for n in nodes:
		if n.id == node_id:
			return n
	return null
