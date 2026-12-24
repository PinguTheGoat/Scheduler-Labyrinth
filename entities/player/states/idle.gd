class_name PlayerStateIdle
extends PlayerState

func enter() -> void:
	player.animation_player.play("idle")
	if player.previous_state == fall:
		player.squash_stretch(Vector2(1.20, 0.82), 0.14)
		player.emit_dust()
		player.play_sfx("land")

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("dash") and player.can_dash():
		return dash
	if event.is_action_pressed("jump"):
		return jump
	return next_state

func process(_delta: float) -> PlayerState:
	if absf(player.direction.x) > 0.05:
		return run
	elif player.direction.y > 0.5:
		return crouch
	return next_state

func physics_process(delta: float) -> PlayerState:
	player.apply_horizontal_movement(delta, true)
	if not player.is_on_floor():
		return fall
	return next_state
