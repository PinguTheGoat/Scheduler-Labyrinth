class_name PlayerStateFall
extends PlayerState

@export var fall_gravity_multiplier: float = 1.18
@export var coyote_time: float = 0.125
@export var jump_buffer_time: float = 0.18

var coyote_timer: float = 0.0
var buffer_timer: float = 0.0

func enter() -> void:
	player.animation_player.play("jump")
	player.animation_player.pause()
	player.gravity_multiplier = fall_gravity_multiplier
	coyote_timer = 0.0 if (player.previous_state == jump or player.previous_state == dash) else coyote_time

func exit() -> void:
	player.gravity_multiplier = 1.0
	buffer_timer = 0.0

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("dash") and player.can_dash():
		return dash
	if event.is_action_pressed("jump"):
		if coyote_timer > 0.0:
			jump.is_air_jump = false
			return jump
		elif player.can_air_jump():
			player.consume_air_jump()
			jump.is_air_jump = true
			return jump
		buffer_timer = jump_buffer_time
	return next_state

func process(delta: float) -> PlayerState:
	coyote_timer -= delta
	buffer_timer -= delta
	var frame: float = remap(player.velocity.y, 0.0, player.max_fall_velocity, 0.5, 1.0)
	player.animation_player.seek(clampf(frame, 0.5, 1.0), true)
	return next_state

func physics_process(delta: float) -> PlayerState:
	if player.is_on_floor():
		player.reset_air_jumps()
		if buffer_timer > 0.0:
			jump.is_air_jump = false
			return jump
		return idle
	player.apply_horizontal_movement(delta, false)
	return next_state
