@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name WorldStreamer
extends Node
## Loads and unloads [WorldSection]s around a target (the player by default).
##
## Deliberately simple: distance checks on a timer, hysteresis between load and unload distance, a
## cap on concurrent background loads. Section object state is kept in memory while unloaded and is
## written to save games through the save-provider API (key "world_sections:<scene name>").
## Extend or replace the policy by overriding [method _wants_loaded].

signal section_loaded(section: WorldSection)
signal section_unloaded(section: WorldSection)

## Node whose position drives streaming. Empty = first node in the "Player" group.
@export var target : Node3D
## Where to look for WorldSection nodes. Empty = the parent.
@export var sections_root : Node
@export var default_load_distance : float = 48.0
@export var default_unload_distance : float = 72.0
## Seconds between streaming checks.
@export var update_interval : float = 0.25
@export var max_concurrent_loads : int = 2
## Load sections that should be visible synchronously on ready (avoids pop-in at spawn).
@export var load_nearby_on_ready : bool = true
@export var enabled : bool = true

var sections : Array[WorldSection] = []
## section_id -> CogitoSceneState for sections that were unloaded (or loaded from a save).
var section_states : Dictionary = {}
var _timer : float = 0.0
var _loading : Array[WorldSection] = []


func _ready() -> void:
	if sections_root == null:
		sections_root = get_parent()
	refresh_sections()
	CogitoSceneManager.register_save_provider(self)
	if load_nearby_on_ready:
		_initial_load.call_deferred()


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


func refresh_sections() -> void:
	sections.clear()
	for node in sections_root.find_children("", "WorldSection", true, false):
		sections.append(node)
		if !node.section_loaded.is_connected(_on_section_loaded):
			node.section_loaded.connect(_on_section_loaded)
			node.section_unloaded.connect(_on_section_unloaded)


func _initial_load() -> void:
	var t := get_target()
	for section in sections:
		if section.always_loaded or (t and _wants_loaded(section, t.global_position)):
			_prepare_state(section)
			section.load_now()


func get_target() -> Node3D:
	if is_instance_valid(target):
		return target
	var current = CogitoSceneManager._current_player_node
	if is_instance_valid(current) and current.is_inside_tree():
		return current as Node3D
	var players := get_tree().get_nodes_in_group("Player")
	return players[0] as Node3D if !players.is_empty() else null


func _process(delta: float) -> void:
	# Finish background loads every frame.
	for section in _loading.duplicate():
		if section.poll_loading() or section.status == WorldSection.Status.UNLOADED:
			_loading.erase(section)
	if !enabled:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = update_interval
	update_streaming()


## Runs one streaming pass immediately.
func update_streaming() -> void:
	var t := get_target()
	if t == null:
		return
	var pos := t.global_position
	for section in sections:
		if section.always_loaded:
			if section.status == WorldSection.Status.UNLOADED:
				_prepare_state(section)
				section.load_now()
			continue
		var d := section.distance_to(pos)
		match section.status:
			WorldSection.Status.UNLOADED:
				if _wants_loaded(section, pos) and _loading.size() < max_concurrent_loads:
					_prepare_state(section)
					section.request_load()
					if section.status == WorldSection.Status.LOADING:
						_loading.append(section)
			WorldSection.Status.LOADED:
				if d > _unload_distance(section):
					var state := section.unload()
					if state:
						section_states[section.section_id] = state


## Loading policy. Override for custom rules (e.g. preload along a road).
func _wants_loaded(section: WorldSection, position: Vector3) -> bool:
	return section.distance_to(position) <= _load_distance(section)


func _load_distance(section: WorldSection) -> float:
	return section.load_distance if section.load_distance > 0 else default_load_distance


func _unload_distance(section: WorldSection) -> float:
	var d := section.unload_distance if section.unload_distance > 0 else default_unload_distance
	return maxf(d, _load_distance(section) + 1.0)


func _prepare_state(section: WorldSection) -> void:
	if section_states.has(section.section_id):
		section.pending_state = section_states[section.section_id]
		section_states.erase(section.section_id)


func get_section(id: StringName) -> WorldSection:
	for s in sections:
		if s.section_id == id:
			return s
	return null


func get_loaded_sections() -> Array[WorldSection]:
	var result : Array[WorldSection] = []
	for s in sections:
		if s.is_loaded():
			result.append(s)
	return result


func _on_section_loaded(section: WorldSection) -> void:
	section_loaded.emit(section)


func _on_section_unloaded(section: WorldSection) -> void:
	section_unloaded.emit(section)


#region Save provider
func get_save_key() -> String:
	var scene := get_tree().current_scene
	return "world_sections:" + (str(scene.name) if scene else str(owner.name if owner else name))


func get_save_priority() -> int:
	return 20


func get_save_data() -> Variant:
	var data := {}
	for id in section_states:
		data[id] = section_states[id]
	for section in sections:
		if section.is_loaded():
			data[section.section_id] = section.capture_state()
	return data


func apply_save_data(data: Variant) -> void:
	if not data is Dictionary:
		return
	section_states.clear()
	for id in data:
		section_states[StringName(id)] = data[id]
	# Reload loaded sections so the saved state is applied to fresh content.
	for section in sections:
		if section.is_loaded():
			section.unload()
			_prepare_state(section)
			section.load_now()
#endregion
