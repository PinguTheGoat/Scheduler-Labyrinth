class_name PlayerStateRun
extends PlayerState

var _step_timer: float = 0.0

func enter() -> void:
	player.animation_player.play("run")
	_step_timer = 0.12
	if player.previous_state == fall:
		player.squash_stretch(Vector2(1.18, 0.84), 0.14)
		player.emit_dust()
		player.play_sfx("land")

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("dash") and player.can_dash():
		return dash
	if event.is_action_pressed("jump"):
		return jump
	return next_state

func process(delta: float) -> PlayerState:
	_step_timer -= delta
	if _step_timer <= 0.0:
		_step_timer = 0.24
		player.play_sfx("step")
	if absf(player.direction.x) <= 0.05:
		return idle
	elif player.direction.y > 0.5:
		return crouch
	return next_state

func physics_process(delta: float) -> PlayerState:
	player.apply_horizontal_movement(delta, true)
	if not player.is_on_floor():
		return fall
	return next_state
