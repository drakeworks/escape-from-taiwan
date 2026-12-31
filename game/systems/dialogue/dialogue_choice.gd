class_name DialogueChoice
extends Resource
## A player reply (WP-053): shown when all [member conditions] hold; leads to node [member next]
## ("" ends the dialogue).

## Source text, also the translation key (tr()).
@export var text := ""
@export var next : StringName = &""
@export var conditions : Array[DialogueCondition] = []
