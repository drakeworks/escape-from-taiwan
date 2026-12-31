extends RefCounted
class_name ObjectiveWatcher
## Runtime listener of one active objective (WP-039): created by the objective type, connected to game
## signals (never polling), reports progress to the MissionManager, disconnected when the objective is
## done or the mission ends. Objective resources stay read-only.

var mm : Node
var mission_id : StringName
var objective : MissionObjective
var _connections : Array = []   # [signal, callable]


func _init(p_mm: Node, p_mission: StringName, p_objective: MissionObjective) -> void:
	mm = p_mm
	mission_id = p_mission
	objective = p_objective


## Called once when the objective becomes active; [param late] is true when it became active after
## earlier objectives of a sequential mission were done.
func start(_late: bool) -> void:
	pass


## Called when the player node changes (scene load).
func on_player(_player: Node) -> void:
	pass


func stop() -> void:
	for c in _connections:
		if (c[0] as Signal).is_connected(c[1]):
			(c[0] as Signal).disconnect(c[1])
	_connections.clear()


func listen(sig: Signal, callable: Callable) -> void:
	if !sig.is_connected(callable):
		sig.connect(callable)
	_connections.append([sig, callable])


func set_progress(value: int) -> void:
	mm.update_objective(mission_id, objective.id, value, false)


func add_progress(value := 1) -> void:
	mm.update_objective(mission_id, objective.id, value, true)


## Listens to MissionManager.report() events named [param event] whose key matches [param key]
## (empty key = any) and calls [param handler] with (amount, data).
func on_event(event: StringName, key: StringName, handler: Callable) -> void:
	listen(mm.event_reported, func(e: StringName, k: StringName, amount: int, data: Dictionary):
		if e == event and (key == &"" or k == key):
			handler.call(amount, data))
