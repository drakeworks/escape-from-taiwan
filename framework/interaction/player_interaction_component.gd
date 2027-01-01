extends Node3D
class_name PlayerInteractionComponent
## Detects interactable objects in front of the player and dispatches interaction input to them.
##
## An object is interactable when the collider hit by [member interaction_raycast] is in the
## "interactable" group and exposes an [code]interaction_nodes[/code] array of [InteractionComponent]s
## (see [CogitoObject]). Each component declares the input action it responds to.
##
## Gameplay modules extend this class rather than editing it (see
## modules/wieldables/wieldable_player_interaction_component.gd). Extension points:
## [method _handle_extra_input], [method _after_interaction], [method can_start_carrying],
## [method try_use_required_item], [method save] / [method set_state].

# Signals for UI/HUD use
signal interaction_prompt(interaction_text : String)
signal hint_prompt(hint_icon:Texture2D, hint_text: String)

# Signals for Interaction raycast system
signal interactive_object_detected(interaction_nodes: Array[Node])
signal nothing_detected()
signal started_carrying(interaction_node: Node)
signal stopped_carrying()
## Emitted after an interaction component was triggered by [param action].
signal interaction_performed(interaction_node: Node, action: String)

var look_vector : Vector3
var device_id : int = -1  #Used for displaying correct input prompts depending on input device.

## Raycast3D for interaction check.
@export var interaction_raycast : RayCast3D
## If above 0, overrides the raycast length (in metres) on ready. Use [method set_interaction_distance] at runtime.
@export var interaction_distance : float = -1.0
## Input actions this component dispatches to interaction components.
@export var interaction_actions : Array[String] = ["interact", "interact2"]
# Various variables used for interaction raycast checks.
var is_reset : bool  = true
var object_detected : bool
var interactable
var previous_interactable

## Node3D for carryables. Carryables will be pulled toward this position when being carried.
@export var carryable_position : Node3D
var is_carrying : bool = false
var carried_object = null  #Used for carryable handling.
var throw_power : float = 1.5
var player_rid


func _ready():
	object_detected = false
	if interaction_raycast and interaction_distance > 0:
		set_interaction_distance(interaction_distance)


func exclude_player(rid : RID):
	player_rid = rid
	interaction_raycast.add_exception_rid(rid)
	if interaction_distance > 0:
		set_interaction_distance(interaction_distance)


## Sets the maximum interaction distance in metres.
func set_interaction_distance(distance: float) -> void:
	interaction_distance = distance
	if interaction_raycast:
		interaction_raycast.target_position = Vector3(0, 0, -distance)


## Returns the interaction components of [param collider], or an empty array if it isn't interactable.
static func get_interaction_nodes_of(collider: Object) -> Array[Node]:
	var result : Array[Node] = []
	if collider == null or !(collider is Node) or !collider.is_in_group("interactable"):
		return result
	if "interaction_nodes" in collider and collider.interaction_nodes is Array:
		for node in collider.interaction_nodes:
			if is_instance_valid(node):
				result.append(node)
	return result


func _process(_delta):
	if interaction_raycast == null:
		return
	# when carrying object, disable all other prompts.
	if is_carrying:
		pass
	elif interaction_raycast.is_colliding():
		interactable = interaction_raycast.get_collider()
		is_reset = false
		if interactable != null and interactable.is_in_group("interactable") and !object_detected:
			interactive_object_enter(interactable)
		else:
			if interactable == null or !interactable.is_in_group("interactable") or interactable != previous_interactable:
				interactive_object_exit()
	else:
		if !is_reset:
			interactive_object_exit()
			is_reset = true


func interactive_object_enter(detected_object:Node3D):
	previous_interactable = detected_object
	interactive_object_detected.emit(get_interaction_nodes_of(detected_object))
	object_detected = true
	if detected_object.has_method("on_interaction_focus"):
		detected_object.on_interaction_focus(true, self)


func interactive_object_exit():
	nothing_detected.emit()
	object_detected = false
	if is_instance_valid(previous_interactable) and previous_interactable.has_method("on_interaction_focus"):
		previous_interactable.on_interaction_focus(false, self)


func _input(event):
	for action in interaction_actions:
		if event.is_action_pressed(action):
			_dispatch_interaction(action)
	_handle_extra_input(event)


## Sends [param action] to the carried object or to the interaction components under the crosshair.
func _dispatch_interaction(action: String) -> void:
	# if carrying an object, drop it.
	if is_carrying and is_instance_valid(carried_object) and carried_object.input_map_action == action:
		carried_object.throw(throw_power)
	elif is_carrying and !is_instance_valid(carried_object):
		stop_carrying()

	# Checks if raycast is hitting an interactable object that has an interaction for this input action.
	if interaction_raycast.is_colliding():
		interactable = interaction_raycast.get_collider()
		for node in get_interaction_nodes_of(interactable):
			if node.input_map_action == action and !node.is_disabled:
				node.interact(self)
				interaction_performed.emit(node, action)
	interactive_object_exit()
	_after_interaction(action)


## Extension point: called for every input event after interaction dispatch.
func _handle_extra_input(_event: InputEvent) -> void:
	pass


## Extension point: called after an interaction action was processed.
func _after_interaction(_action: String) -> void:
	pass


## Extension point: return false to forbid picking up carryables (e.g. while holding a tool).
func can_start_carrying() -> bool:
	return true


## Asks the owning player whether it can provide [param item] (a key, a tool…), consuming it if needed.
## The core framework has no item system, so this returns false unless the player implements
## [code]try_use_required_item(item, interaction_component) -> bool[/code] (see the inventory module).
func try_use_required_item(item: Resource) -> bool:
	var owner_node := get_parent()
	if item != null and owner_node and owner_node.has_method("try_use_required_item"):
		return owner_node.try_use_required_item(item, self)
	return false


## Helper function to always get raycast destination point
func get_interaction_raycast_tip(distance_offset : float) -> Vector3:
	var cam := get_viewport().get_camera_3d()
	var forward : Vector3 = cam.get_global_transform().basis.z if cam else interaction_raycast.global_transform.basis.z
	return interaction_raycast.global_position + (interaction_raycast.target_position.z - distance_offset) * forward


## Room kept between something put down and the wall it would have gone through.
const DROP_ROOM := 0.35
## How far under it there must be something to lie on.
const DROP_FLOOR := 3.2


## Where something put down is let go of: an arm's length ahead, or this side of whatever is in the way (facing a wall it went through it, and fell
## into the street or out of the world for good).
func get_drop_point(distance_offset : float) -> Vector3:
	var from := interaction_raycast.global_position
	var to := get_interaction_raycast_tip(distance_offset)
	var way := to - from
	if way.length() < 0.01:
		return to
	var q := PhysicsRayQueryParameters3D.create(from, to + way.normalized() * DROP_ROOM, 1)
	var body := get_parent() as CollisionObject3D
	if body:
		q.exclude = [body.get_rid()]
	var space := interaction_raycast.get_world_3d().direct_space_state
	var hit := space.intersect_ray(q)
	if !hit.is_empty():
		to = from + way.normalized() * maxf(0.0, from.distance_to(hit.position) - DROP_ROOM)
	# Over a railing or a quay's edge: at his own feet rather than down there.
	q.from = to
	q.to = to + Vector3.DOWN * DROP_FLOOR
	if space.intersect_ray(q).is_empty():
		return from + Vector3(way.x, 0, way.z).normalized() * 0.05
	return to


### Carryable Management
func start_carrying(_carried_object):
	is_carrying = true
	carried_object = _carried_object
	started_carrying.emit(_carried_object)


func stop_carrying():
	is_carrying = false
	carried_object = null
	stopped_carrying.emit()


# Function called by interactables if they need to send a hint. The signal sent here gets picked up by the HUD.
func send_hint(hint_icon: Texture2D, hint_text: String):
	hint_prompt.emit(hint_icon,hint_text)


## Returns the world-space point the camera centre is aimed at, up to [param max_range] metres.
func get_camera_collision(max_range: float) -> Vector3:
	var viewport = get_viewport().get_visible_rect().size
	var camera = get_viewport().get_camera_3d()

	var ray_origin = camera.project_ray_origin(viewport/2)
	var ray_end = ray_origin + camera.project_ray_normal(viewport/2) * max_range

	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	if player_rid:
		query.exclude = [player_rid]
	var intersection = get_world_3d().direct_space_state.intersect_ray(query)

	if not intersection.is_empty():
		return intersection.position
	return ray_end


## State saved with the player (see CogitoSceneManager). Subclasses add their keys.
func save() -> Dictionary:
	return {}


## Called after the saved keys were applied with set().
func set_state():
	pass
