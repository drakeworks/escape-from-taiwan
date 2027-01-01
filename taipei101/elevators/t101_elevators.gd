@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101Elevators
extends Node3D
## All lifts of the tower (see [T101LiftPlan]). Landings are built by the floor generators.
## Input: "t101_skip" fast-forwards the ride the player is on (or the cab they last called).

static var _lifts : Dictionary = {}
static var _last_called : T101Elevator
## Access rule for player calls (WP-049): Callable(lift: T101Elevator, floor: int) -> String, the reason
## the lift refuses ("" = allowed). Unset in the showcase and free roam: every lift works.
static var access_gate : Callable

signal player_boarded(lift: T101Elevator)


## KI-014 (D-246): where each lift stands, saved with the region (save_object_state): lift id -> floor.
var lift_floors := {}
## WP-241: the moving lift the player was in when the game was saved, and how high over its floor: it is loaded where it was going, and he with it (he was
## left behind in the shaft, and fell).
var rider_lift := ""
var rider_up := 0.0


func _ready() -> void:
	add_to_group(&"t101_elevators")
	add_to_group("save_object_state")
	_lifts.clear()
	for s in T101LiftPlan.shafts():
		if s.public:
			_lifts[s.id] = T101Elevator.create(self, s)
	CogitoSceneManager.game_loaded.connect(_take_rider_along)


func _take_rider_along(_slot: String) -> void:
	var l := get_lift(rider_lift) if rider_lift != "" else null
	rider_lift = ""
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	if l and p:
		p.global_position.y = l.cab_y + rider_up


## WP-190 (D-258, KI-054): the lift cars are hidden while the player is outside the tower and more than
## [constant HIDE_BEYOND] m from its middle: they stand in the core, behind walls, and drew 348 draw calls at
## the east plaza. Shown again as soon as the player comes nearer, goes inside, or rides a lift.
const HIDE_BEYOND := 45.0
var _vis_timer := 0.0


func _process(delta: float) -> void:
	_vis_timer -= delta
	if _vis_timer > 0.0:
		return
	_vis_timer = 0.25
	visible = !should_hide(get_tree())


static func should_hide(tree: SceneTree) -> bool:
	var p := tree.get_first_node_in_group(&"Player") as Node3D
	if p == null:
		return false
	var streamer := tree.get_first_node_in_group(&"t101_streamer")
	if streamer and streamer.has_method("player_inside") and streamer.player_inside():
		return false
	if lift_containing(p) != null:
		return false
	return Vector2(p.global_position.x, p.global_position.z).length() > HIDE_BEYOND


func save() -> Dictionary:
	var floors := {}
	for id in _lifts:
		var l : T101Elevator = _lifts[id]
		if is_instance_valid(l):
			floors[id] = l.resting_floor()
	rider_lift = ""
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	var riding := lift_containing(p) if p else null
	if riding and riding.is_moving():
		rider_lift = riding.shaft.id
		rider_up = clampf(p.global_position.y - riding.cab_y, 0.8, 1.2)
	return {"node_path": get_path(), "pos_x": position.x, "pos_y": position.y, "pos_z": position.z,
		"rot_x": rotation.x, "rot_y": rotation.y, "rot_z": rotation.z, "lift_floors": floors, "rider_lift": rider_lift, "rider_up": rider_up}


func set_state() -> void:
	for id in lift_floors:
		var l := get_lift(String(id))
		if l:
			l.park_at(int(lift_floors[id]))


func _exit_tree() -> void:
	_lifts.clear()
	_last_called = null


static func get_lift(id: String) -> T101Elevator:
	var l = _lifts.get(id)
	return l if is_instance_valid(l) else null


static func all_lifts() -> Array:
	return _lifts.values()


static func note_called(lift: T101Elevator) -> void:
	_last_called = lift


## The lift whose cab contains [param body], or null.
static func lift_containing(body: Node) -> T101Elevator:
	for l in _lifts.values():
		if is_instance_valid(l) and l.has_rider(body):
			return l
	return null


func _unhandled_input(event: InputEvent) -> void:
	if InputMap.has_action("t101_skip") and event.is_action_pressed("t101_skip"):
		var player := get_tree().get_first_node_in_group(&"Player")
		var l := lift_containing(player) if player else null
		if l == null:
			l = _last_called
		if l:
			l.skip()
