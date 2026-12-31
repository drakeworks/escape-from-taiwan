class_name State
extends Node
## Base class for [StateMachine] states. Override the virtual methods you need.

## Set by the owning StateMachine.
var state_machine : StateMachine
## The node this state controls (the StateMachine's target).
var target : Node


## Called when the state becomes active. [param previous_state] is empty for the initial state.
func enter(_previous_state: StringName, _data: Dictionary) -> void:
	pass


## Called when the state is left.
func exit(_next_state: StringName) -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass


func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	state_machine.transition_to(state_name, data)


func is_active() -> bool:
	return state_machine != null and state_machine.current_state == self
