class_name State
extends Node
## Base class for all states in a finite state machine.
##
## Subclass this and override the virtual methods. Call
## transitioned.emit("TargetStateName") to request a state change.

## Emitted when this state wants to transition to another state.
## The StateMachine listens for this and handles the switch.
signal transitioned(new_state_name: String)

## Reference to the character this state controls. Set by StateMachine on _ready().
var character: CharacterBody2D


## Called once when the StateMachine sets up this state.
func init() -> void:
	pass


## Called when entering this state. [msg] carries data from the previous state.
func enter(msg: Dictionary = {}) -> void:
	pass


## Called when leaving this state.
func exit() -> void:
	pass


## Called every frame (maps to _process). Return value unused.
func update(delta: float) -> void:
	pass


## Called every physics tick (maps to _physics_process). Put movement here.
func physics_update(delta: float) -> void:
	pass


## Called on unhandled input events.
func handle_input(event: InputEvent) -> void:
	pass
