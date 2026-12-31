class_name DialogueNode
extends Resource
## One line of a dialogue (WP-053): who speaks, what, actions run when it is shown, then either the
## player's choices or [member next] (continue; "" = end).

@export var id : StringName = &""
## Speaker label shown in the subtitle ("" = the dialogue's default speaker).
@export var speaker := ""
## Source text, also the translation key (tr()).
@export_multiline var text := ""
@export var actions : Array[DialogueAction] = []
@export var choices : Array[DialogueChoice] = []
@export var next : StringName = &""
