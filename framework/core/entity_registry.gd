extends Node
## Autoload "EntityRegistry": keeps track of live entities by category (e.g. &"ai", &"player",
## &"vehicle") so systems can find each other without scene-tree searches or hard references.
##
## Entities register themselves (see [AIAgent] or the [RegisteredEntity] component) and are removed
## automatically when they leave the tree.

signal entity_registered(entity: Node, category: StringName)
signal entity_unregistered(entity: Node, category: StringName)

var _by_category : Dictionary = {} # StringName -> Array[Node]


func register(entity: Node, categories: Array = [&"default"]) -> void:
	for category in categories:
		var cat := StringName(category)
		if !_by_category.has(cat):
			_by_category[cat] = []
		if entity in _by_category[cat]:
			continue
		_by_category[cat].append(entity)
		entity_registered.emit(entity, cat)
	if !entity.has_meta(&"_entity_registry_hooked"):
		entity.set_meta(&"_entity_registry_hooked", true)
		entity.tree_exiting.connect(_on_entity_exiting.bind(entity))


func unregister(entity: Node) -> void:
	for cat in _by_category:
		if entity in _by_category[cat]:
			_by_category[cat].erase(entity)
			entity_unregistered.emit(entity, cat)


## Takes [param entity] out of one category only (it stays in its others).
func unregister_from(entity: Node, category: StringName) -> void:
	if _by_category.has(category) and entity in _by_category[category]:
		_by_category[category].erase(entity)
		entity_unregistered.emit(entity, category)


func is_registered(entity: Node, category: StringName = &"") -> bool:
	if category != &"":
		return _by_category.has(category) and entity in _by_category[category]
	for cat in _by_category:
		if entity in _by_category[cat]:
			return true
	return false


## Returns a copy of the live entities in [param category].
func get_entities(category: StringName) -> Array[Node]:
	var result : Array[Node] = []
	for e in _by_category.get(category, []):
		if is_instance_valid(e):
			result.append(e)
	return result


func count(category: StringName) -> int:
	return get_entities(category).size()


func get_categories() -> Array:
	return _by_category.keys()


## Nearest Node3D of [param category] to [param position], within [param max_distance] (<= 0 = unlimited).
func get_nearest(category: StringName, position: Vector3, max_distance: float = -1.0, exclude: Node = null) -> Node3D:
	var best : Node3D = null
	var best_d := INF
	for e in get_entities(category):
		if e == exclude or not e is Node3D:
			continue
		var d : float = (e as Node3D).global_position.distance_squared_to(position)
		if d < best_d and (max_distance <= 0 or d <= max_distance * max_distance):
			best_d = d
			best = e
	return best


## All Node3D entities of [param category] within [param radius] of [param position].
func get_in_radius(category: StringName, position: Vector3, radius: float) -> Array[Node3D]:
	var result : Array[Node3D] = []
	var r2 := radius * radius
	for e in get_entities(category):
		if e is Node3D and (e as Node3D).global_position.distance_squared_to(position) <= r2:
			result.append(e)
	return result


func _on_entity_exiting(entity: Node) -> void:
	unregister(entity)
