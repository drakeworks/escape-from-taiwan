@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name StateMachine
extends Node
## Generic finite state machine. Add [State] nodes as children; the machine forwards process,
## physics and unhandled input to the active state only.
##
## [codeblock]
## Enemy (CharacterBody3D)
## └─ StateMachine   (initial_state = Idle)
##    ├─ Idle   (extends State)
##    └─ Wander (extends State)
## [/codeblock]
## States change with [method transition_to] (or [method State.transition_to] from inside a state).

signal state_changed(previous_state: StringName, new_state: StringName)

## State entered on ready. Defaults to the first State child.
@export var initial_state : State
## The node the states act on. Defaults to the parent.
@export var target : Node
## Print transitions to the output.
@export var debug_log : bool = false

var current_state : State
var states : Dictionary = {} # StringName -> State


func _ready() -> void:
	if target == null:
		target = get_parent()
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.state_machine = self
			child.target = target
	if initial_state == null:
		for child in get_children():
			if child is State:
				initial_state = child
				break
	if initial_state:
		# Defer so the target and siblings are ready before the first enter().
		_start.call_deferred()


func _start() -> void:
	if current_state == null and initial_state:
		current_state = initial_state
		current_state.enter(&"", {})
		state_changed.emit(&"", current_state.name)


## Switches to the state named [param state_name]. [param data] is passed to [method State.enter].
func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	if !states.has(state_name):
		push_warning("StateMachine %s: no state named %s" % [get_path(), state_name])
		return
	var previous : StringName = &""
	if current_state:
		previous = current_state.name
		current_state.exit(state_name)
	current_state = states[state_name]
	if debug_log:
		print("%s: %s -> %s" % [target.name if target else name, previous, state_name])
	current_state.enter(previous, data)
	state_changed.emit(previous, state_name)


func get_current_state_name() -> StringName:
	return current_state.name if current_state else &""


func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)
