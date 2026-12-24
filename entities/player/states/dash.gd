class_name PlayerStateDash
extends PlayerState

@export var dash_speed: float = 340.0
@export var dash_duration: float = 0.14

var _timer: float = 0.0
var _ghost_timer: float = 0.0

func enter() -> void:
	_timer = dash_duration
	_ghost_timer = 0.0
	player.start_dash_cooldown()
	player.gravity_multiplier = 0.0
	player.velocity.y = 0.0
	player.velocity.x = float(player.facing) * dash_speed
	player.squash_stretch(Vector2(1.22, 0.80), 0.14)
	player.emit_dust()
	player.play_sfx("dash")
	_spawn_ghost()

func exit() -> void:
	player.gravity_multiplier = 1.0
	player.velocity.x *= 0.55

func process(delta: float) -> PlayerState:
	_timer -= delta
	_ghost_timer -= delta
	if _ghost_timer <= 0.0:
		_ghost_timer = 0.035
		_spawn_ghost()
	if _timer <= 0.0:
		return idle if player.is_on_floor() else fall
	return next_state

func physics_process(_delta: float) -> PlayerState:
	player.velocity.y = 0.0
	player.velocity.x = float(player.facing) * dash_speed
	return next_state

func _spawn_ghost() -> void:
	if player.sprite == null or player.get_parent() == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = player.sprite.texture
	ghost.hframes = player.sprite.hframes
	ghost.vframes = player.sprite.vframes
	ghost.frame = player.sprite.frame
	ghost.flip_h = player.sprite.flip_h
	ghost.global_position = player.sprite.global_position
	var sm := player.get_node_or_null("/root/SceneManager")
	var is_gold: bool = sm != null and sm.has_method("has_egg_buff") and sm.call("has_egg_buff", "golden_aura")
	ghost.modulate = Color(0.98, 0.82, 0.32, 0.65) if is_gold else Color(0.35, 0.85, 0.96, 0.55)
	ghost.z_index = player.z_index - 1
	player.get_parent().add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.18)
	tw.tween_callback(ghost.queue_free)
