class_name Player
extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera: Camera2D = $Camera2D
@onready var dust_particles: CPUParticles2D = $DustParticles

@export var move_speed: float = 160.0
@export var ground_accel: float = 1400.0
@export var ground_decel: float = 1600.0
@export var air_accel: float = 950.0
@export var air_decel: float = 600.0
@export var max_fall_velocity: float = 560.0
@export var dash_cooldown: float = 0.65
@export var max_air_jumps: int = 1

var states: Array[PlayerState] = []
var current_state: PlayerState:
	get: return states.front() if not states.is_empty() else null
var previous_state: PlayerState:
	get: return states[1] if states.size() > 1 else null

var direction: Vector2 = Vector2.ZERO
var facing: int = 1
var gravity: float = 980.0
var gravity_multiplier: float = 1.0
var dash_cooldown_timer: float = 0.0
var air_jumps_remaining: int = 1
var _scale_tween: Tween

func _ready() -> void:
	var existing: Node = get_tree().get_first_node_in_group("Player")
	if existing != null and existing != self:
		queue_free()
		return
	initialize_states()
	call_deferred("safe_reparent", get_tree().root)

func safe_reparent(new_parent: Node) -> void:
	if new_parent == null:
		return
	if get_parent() != new_parent:
		reparent(new_parent)
	if not is_in_group("Player"):
		add_to_group("Player")
	set_process(true)
	set_physics_process(true)
	set_process_unhandled_input(true)
	visible = true

func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		change_state(current_state.handle_input(event))

func _process(delta: float) -> void:
	update_direction()
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	var ratio: float = 1.0 - (dash_cooldown_timer / maxf(0.01, dash_cooldown))
	var sm := get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("update_dash_hud"):
		sm.call("update_dash_hud", ratio)

	if camera:
		var target_x: float = float(facing) * 28.0
		camera.offset.x = lerpf(camera.offset.x, target_x, clampf(delta * 5.0, 0.0, 1.0))

	if current_state:
		change_state(current_state.process(delta))

func _physics_process(delta: float) -> void:
	var effective_grav_mult: float = gravity_multiplier
	if absf(velocity.y) < 42.0 and not is_on_floor():
		effective_grav_mult *= 0.65
	velocity.y += gravity * delta * effective_grav_mult
	velocity.y = clampf(velocity.y, -1000.0, max_fall_velocity)
	move_and_slide()
	if is_on_floor():
		reset_air_jumps()
	if current_state:
		change_state(current_state.physics_process(delta))

func initialize_states() -> void:
	states = []
	for c in $States.get_children():
		if c is PlayerState:
			states.append(c)
			c.player = self
	if states.is_empty():
		return
	for state in states:
		state.init()
	current_state.enter()

func change_state(new_state: PlayerState) -> void:
	if new_state == null or new_state == current_state:
		return
	if current_state:
		current_state.exit()
	states.push_front(new_state)
	current_state.enter()
	states.resize(3)

func update_direction() -> void:
	var x_axis: float = Input.get_axis("left", "right")
	var y_axis: float = Input.get_axis("up", "down")
	direction = Vector2(x_axis, y_axis)
	if x_axis < -0.1:
		facing = -1
		sprite.flip_h = true
	elif x_axis > 0.1:
		facing = 1
		sprite.flip_h = false

func can_dash() -> bool:
	return dash_cooldown_timer <= 0.0

func can_air_jump() -> bool:
	return air_jumps_remaining > 0

func consume_air_jump() -> void:
	air_jumps_remaining = maxi(0, air_jumps_remaining - 1)

func reset_air_jumps() -> void:
	air_jumps_remaining = max_air_jumps

func spawn_double_jump_ring() -> void:
	var parent_node := get_parent()
	if parent_node == null:
		return
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(12):
		var ang := float(i) * TAU / 12.0
		pts.append(Vector2(cos(ang) * 10.0, sin(ang) * 4.0))
	ring.polygon = pts
	ring.color = Color(0.55, 0.90, 1.0, 0.85)
	ring.global_position = global_position + Vector2(0.0, -2.0)
	ring.scale = Vector2(0.55, 0.4)
	ring.z_index = 2
	parent_node.add_child(ring)
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(1.9, 0.75), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(ring.queue_free)

func start_dash_cooldown() -> void:
	var sm := get_node_or_null("/root/SceneManager")
	var mult: float = 0.80 if (sm and sm.has_method("has_egg_buff") and sm.call("has_egg_buff", "fast_dash")) else 1.0
	dash_cooldown_timer = dash_cooldown * mult

func apply_horizontal_movement(delta: float, is_grounded: bool) -> void:
	var accel: float = ground_accel if is_grounded else air_accel
	var decel: float = ground_decel if is_grounded else air_decel
	if absf(direction.x) > 0.05:
		velocity.x = move_toward(velocity.x, direction.x * move_speed, accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)

func squash_stretch(target_scale: Vector2, duration: float = 0.16) -> void:
	if sprite == null:
		return
	if _scale_tween and _scale_tween.is_valid():
		_scale_tween.kill()
	sprite.scale = target_scale
	_scale_tween = create_tween()
	_scale_tween.tween_property(sprite, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func emit_dust() -> void:
	if dust_particles:
		dust_particles.restart()
		dust_particles.emitting = true

func play_sfx(sfx_name: String, pitch_jitter: float = 0.06, base_pitch: float = 1.0) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_sfx"):
		audio.call("play_sfx", sfx_name, pitch_jitter, base_pitch)
