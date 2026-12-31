@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name RegisteredEntity
extends Node
## Drop-in component: registers its parent with [code]EntityRegistry[/code] under [member categories]
## while it is in the tree. Use it to make any object discoverable (spawn points, landmarks, vehicles…).

@export var categories : Array[StringName] = [&"default"]


func _ready() -> void:
	EntityRegistry.register(get_parent(), categories)
