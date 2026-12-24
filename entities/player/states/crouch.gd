class_name PlayerStateCrouch
extends PlayerState

@export var deceleration_rate: float = 10.0

func enter() -> void:
	player.animation_player.play("crouch")

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("dash") and player.can_dash():
		return dash
	if event.is_action_pressed("jump"):
		return jump
	return next_state

func process(_delta: float) -> PlayerState:
	if player.direction.y <= 0.5:
		return idle
	return next_state

func physics_process(delta: float) -> PlayerState:
	player.velocity.x -= player.velocity.x * deceleration_rate * delta
	if not player.is_on_floor():
		return fall
	return next_state
