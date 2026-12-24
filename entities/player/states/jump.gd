class_name PlayerStateJump
extends PlayerState

@export var jump_velocity: float = 430.0
@export var air_jump_velocity: float = 395.0

var is_air_jump: bool = false

func enter() -> void:
	if is_air_jump:
		is_air_jump = false
		_do_air_jump()
		return
	player.animation_player.play("jump")
	player.animation_player.pause()
	player.velocity.y = -jump_velocity
	player.squash_stretch(Vector2(0.84, 1.18), 0.16)
	player.emit_dust()
	player.play_sfx("jump")

func _do_air_jump() -> void:
	player.animation_player.play("jump")
	player.animation_player.pause()
	player.animation_player.seek(0.0, true)
	player.velocity.y = -air_jump_velocity
	player.squash_stretch(Vector2(0.80, 1.22), 0.16)
	player.emit_dust()
	player.spawn_double_jump_ring()
	player.play_sfx("jump", 0.04, 1.24)

func handle_input(event: InputEvent) -> PlayerState:
	if event.is_action_pressed("dash") and player.can_dash():
		return dash
	if event.is_action_pressed("jump") and player.can_air_jump():
		player.consume_air_jump()
		_do_air_jump()
		return next_state
	if event.is_action_released("jump") and player.velocity.y < 0.0:
		player.velocity.y *= 0.5
		return fall
	return next_state

func process(_delta: float) -> PlayerState:
	var frame: float = remap(player.velocity.y, -jump_velocity, 0.0, 0.0, 0.5)
	player.animation_player.seek(clampf(frame, 0.0, 0.5), true)
	return next_state

func physics_process(delta: float) -> PlayerState:
	if player.is_on_floor() and player.velocity.y >= 0.0:
		return idle
	elif player.velocity.y >= 0.0:
		return fall
	player.apply_horizontal_movement(delta, false)
	return next_state
