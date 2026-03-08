class_name StateMachine
extends Node
## Manages state transitions for a CharacterBody2D.
##
## Add State nodes as children of this node. Set [initial_state] in the
## inspector to the state that should be active when the scene loads.

## The state to start in. Assign in the editor inspector.
@export var initial_state: State

var current_state: State
var states: Dictionary = {}


func _ready() -> void:
	# Wait for the owner (the root of the scene, e.g. Player) to be ready.
	await owner.ready

	# Register all child State nodes.
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.transitioned.connect(_on_state_transitioned)
			child.character = owner
			child.init()

	# Enter the initial state.
	if initial_state:
		current_state = initial_state
		current_state.enter()
	else:
		push_warning("StateMachine has no initial_state set!")


func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)


func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


## Transition to a new state by name. [msg] is forwarded to the new state's enter().
func transition_to(target_state_name: String, msg: Dictionary = {}) -> void:
	var key := target_state_name.to_lower()
	if not states.has(key):
		push_warning("State '%s' not found in StateMachine." % target_state_name)
		return

	current_state.exit()
	current_state = states[key]
	current_state.enter(msg)


func _on_state_transitioned(new_state_name: String) -> void:
	transition_to(new_state_name)
