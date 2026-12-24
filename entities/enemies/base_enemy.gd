class_name BaseSchedulerEnemy
extends Node2D

const DISSOLVE_SHADER: Shader = preload("res://shaders/dissolve.gdshader")

@export var stage_id: String = "fcfs"
@export var prerequisite_stage_id: String = ""
@export var prerequisite_enemy_name: String = ""
@export var sprites_face_right: bool = true
@export var float_bob_amplitude: float = 0.0
@export var float_bob_speed: float = 2.4
@export var death_fade_duration: float = 0.45

@onready var encounter_area: Area2D = $EncounterArea
@onready var status_label: Label = $StatusLabel
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var _awaiting_result: bool = false
var _is_defeated: bool = false
var _player_in_range: bool = false
var _death_playing: bool = false
var _is_fading_out: bool = false
var _stage_data: StageData
var _base_sprite_y: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	_stage_data = SceneManager.get_stage_data(stage_id)
	if SceneManager.is_stage_cleared(stage_id):
		queue_free()
		return

	scale = Vector2(absf(scale.x), absf(scale.y))
	if animated_sprite:
		_base_sprite_y = animated_sprite.position.y
		if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")

	if not SceneManager.enemy_battle_finished.is_connected(_on_enemy_battle_finished):
		SceneManager.enemy_battle_finished.connect(_on_enemy_battle_finished)
	encounter_area.body_entered.connect(_on_body_entered)
	encounter_area.body_exited.connect(_on_body_exited)
	if animated_sprite:
		animated_sprite.animation_finished.connect(_on_animation_finished)

	_style_status_label()
	_update_status_label()

func _process(delta: float) -> void:
	_time += delta
	if float_bob_amplitude > 0.0 and animated_sprite and not _death_playing:
		animated_sprite.position.y = _base_sprite_y + sin(_time * float_bob_speed) * float_bob_amplitude
	_update_facing_to_player()

func _unhandled_input(event: InputEvent) -> void:
	if _is_defeated or _awaiting_result or not _player_in_range:
		return
	if event.is_action_pressed("action"):
		if not _can_challenge():
			status_label.text = _locked_prompt()
			return
		_start_battle()
		get_viewport().set_input_as_handled()

func _can_challenge() -> bool:
	if not SceneManager.wizard_quest_started:
		return false
	if not prerequisite_stage_id.is_empty() and not SceneManager.is_stage_cleared(prerequisite_stage_id):
		return false
	return true

func _locked_prompt() -> String:
	if not SceneManager.wizard_quest_started:
		return "Speak to the Wizard first"
	if not prerequisite_enemy_name.is_empty():
		return "Defeat %s first" % prerequisite_enemy_name
	return "Trial locked"

func _on_body_entered(body: Node2D) -> void:
	if _is_defeated or not body.is_in_group("Player"):
		return
	_player_in_range = true
	if not _awaiting_result:
		status_label.text = "[E] Challenge %s" % _enemy_display_name() if _can_challenge() else _locked_prompt()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	_player_in_range = false
	if not _awaiting_result and not _is_defeated:
		_update_status_label()

func _start_battle() -> void:
	if _is_defeated or _awaiting_result:
		return
	_awaiting_result = true
	encounter_area.monitoring = false
	status_label.text = "Engaging..."
	SceneManager.start_enemy_battle(stage_id)

func _on_enemy_battle_finished(finished_stage: String, player_won: bool) -> void:
	if not _awaiting_result or finished_stage != stage_id:
		return
	_awaiting_result = false
	if player_won:
		_is_defeated = true
		_death_playing = true
		encounter_area.monitoring = false
		status_label.text = "Defeated"
		if animated_sprite and animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("death"):
			animated_sprite.play("death")
		else:
			_play_dissolve_and_free()
		return

	if SceneManager.game_over:
		status_label.text = "Game Over"
		encounter_area.monitoring = false
		return

	encounter_area.monitoring = true
	_update_status_label()

func _enemy_display_name() -> String:
	return _stage_data.enemy_name if _stage_data else stage_id.to_upper()

func _update_status_label() -> void:
	if _is_defeated:
		status_label.text = "Defeated"
	else:
		var algo: String = _stage_data.algorithm_name if _stage_data else stage_id.to_upper()
		status_label.text = "%s (%s)" % [_enemy_display_name(), algo]

func _style_status_label() -> void:
	if status_label == null:
		return
	status_label.add_theme_font_size_override("font_size", 11)
	status_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45, 1.0))
	status_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	status_label.add_theme_constant_override("shadow_offset_x", 1)
	status_label.add_theme_constant_override("shadow_offset_y", 1)

func _on_animation_finished() -> void:
	if _death_playing and animated_sprite.animation == "death":
		_play_dissolve_and_free()

func _play_dissolve_and_free() -> void:
	if _is_fading_out:
		return
	_is_fading_out = true
	if animated_sprite:
		var mat := ShaderMaterial.new()
		mat.shader = DISSOLVE_SHADER
		mat.set_shader_parameter("edge_color", _stage_data.accent_color if _stage_data else Color(0.95, 0.72, 0.24, 1.0))
		animated_sprite.material = mat
		var tw := create_tween()
		tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("progress", v), 0.0, 1.0, death_fade_duration)
		await tw.finished
	queue_free()

func _update_facing_to_player() -> void:
	if animated_sprite == null:
		return
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	if player == null:
		return
	if sprites_face_right:
		animated_sprite.flip_h = player.global_position.x < global_position.x
	else:
		animated_sprite.flip_h = player.global_position.x > global_position.x
