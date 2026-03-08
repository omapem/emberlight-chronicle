extends CharacterBody2D
## Sola — Player character controller (Phase 0: basic movement)
##
## Handles 8-directional movement with acceleration and deceleration.
## This will be replaced by a state machine in Phase 1.

const SPEED := 120.0
const ACCELERATION := 800.0
const FRICTION := 600.0

var facing_direction := Vector2.DOWN


func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)

	if input_vector != Vector2.ZERO:
		input_vector = input_vector.normalized()
		facing_direction = input_vector
		velocity = velocity.move_toward(input_vector * SPEED, ACCELERATION * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)

	move_and_slide()
