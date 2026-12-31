@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name WorldSection
extends Node3D
## A streamable piece of the world. Place it where the content belongs and point [member section_scene]
## at a scene containing the geometry, objects and (optionally) a navigation region for that area.
## A [WorldStreamer] loads and unloads it based on the distance between [member bounds_size] and the
## streaming target (usually the player).
##
## While loaded, the instanced content is a child named "Content" and belongs to the group
## [code]world_section_content[/code]; its persistent objects ("Persist" / "save_object_state" groups)
## are saved per section by the streamer, so their state survives unloading and save games.

signal section_loaded(section: WorldSection)
signal section_unloaded(section: WorldSection)

enum Status { UNLOADED, LOADING, LOADED }

@export_file("*.tscn") var section_scene : String
## Size of the section's box, centred on this node. Distances are measured to this box.
@export var bounds_size : Vector3 = Vector3(64, 32, 64)
## Load when the target is closer than this to the bounds (metres). <= 0 uses the streamer's default.
@export var load_distance : float = -1.0
## Unload when the target is further than this (must be larger than load_distance). <= 0 uses the streamer's default.
@export var unload_distance : float = -1.0
## Never unload this section (e.g. the hub area).
@export var always_loaded : bool = false
## Stable id used for saving. Defaults to the node name.
@export var section_id : StringName

var status : Status = Status.UNLOADED
var content : Node3D
## Saved state applied to the next instance of the content (set by the streamer).
var pending_state : CogitoSceneState


func _ready() -> void:
	if section_id == &"":
		section_id = StringName(name)
	add_to_group(&"world_section")


func get_bounds() -> AABB:
	return AABB(global_position - bounds_size * 0.5, bounds_size)


## Distance from [param point] to this section's box (0 inside).
func distance_to(point: Vector3) -> float:
	var box := get_bounds()
	var closest := Vector3(
		clampf(point.x, box.position.x, box.end.x),
		clampf(point.y, box.position.y, box.end.y),
		clampf(point.z, box.position.z, box.end.z))
	return closest.distance_to(point)


func is_loaded() -> bool:
	return status == Status.LOADED


## Starts loading on a background thread. Call [method poll_loading] until it returns true.
func request_load() -> void:
	if status != Status.UNLOADED or section_scene == "":
		return
	var err := ResourceLoader.load_threaded_request(section_scene)
	if err != OK:
		push_error("WorldSection %s: cannot load %s (%s)" % [name, section_scene, error_string(err)])
		return
	status = Status.LOADING


## Returns true once the content is instanced.
func poll_loading() -> bool:
	if status == Status.LOADED:
		return true
	if status != Status.LOADING:
		return false
	var s := ResourceLoader.load_threaded_get_status(section_scene)
	if s == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return false
	if s != ResourceLoader.THREAD_LOAD_LOADED:
		push_error("WorldSection %s: loading %s failed." % [name, section_scene])
		status = Status.UNLOADED
		return false
	_instantiate(ResourceLoader.load_threaded_get(section_scene))
	return true


## Loads synchronously (used for always-loaded sections and tests).
func load_now() -> void:
	if status == Status.LOADED or section_scene == "":
		return
	if status == Status.LOADING:
		# Finish the threaded request rather than starting a second load.
		_instantiate(ResourceLoader.load_threaded_get(section_scene))
		return
	_instantiate(load(section_scene))


func _instantiate(packed: PackedScene) -> void:
	content = packed.instantiate()
	content.name = "Content"
	content.add_to_group(CogitoSceneState.SECTION_CONTENT_GROUP)
	add_child(content)
	status = Status.LOADED
	if pending_state:
		pending_state.apply(get_tree(), content)
		pending_state = null
	section_loaded.emit(self)


## Captures the content's persistent state (if any).
func capture_state() -> CogitoSceneState:
	if !is_loaded():
		return null
	var state := CogitoSceneState.new()
	state.capture(get_tree(), content)
	return state


## Frees the content. Returns its captured state so the streamer can keep it.
func unload() -> CogitoSceneState:
	if status == Status.LOADING:
		# Let the thread finish, then discard.
		ResourceLoader.load_threaded_get(section_scene)
		status = Status.UNLOADED
		return null
	if !is_loaded():
		return null
	var state := capture_state()
	content.remove_from_group(CogitoSceneState.SECTION_CONTENT_GROUP)
	remove_child(content)
	content.queue_free()
	content = null
	status = Status.UNLOADED
	section_unloaded.emit(self)
	return state
