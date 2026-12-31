class_name RecipeDefinition
extends Resource
## One crafting recipe (WP-045, D-071), authored as a resource in game/crafting/recipes/.

@export var id : StringName
@export var title := ""
## Item id -> count consumed.
@export var inputs : Dictionary = {}
## Item ids needed but kept (tools).
@export var tools : Array[StringName] = []
@export var output : StringName
@export var output_count := 1
## Real seconds of work at the workbench.
@export var seconds := 3.0
## Hammering and sawing are heard (NoiseSystem), metres.
@export var noise_radius := 8.0
