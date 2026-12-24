extends CharacterBody2D

@export var interact_distance: float = 72.0

const ENDING_OUTRO_SCENE: String = "res://ui/ending/ending_outro.tscn"

var _player_in_range: bool = false
var _dialogue_active: bool = false
var _line_index: int = -1
var _dialogue_lines: Array[String] = []
var _launch_outro_after_dialogue: bool = false
var _quest_menu_visible_before_dialogue: bool = true

var _dialog_system: DialogSystemNode
var _prompt_label: Label
@onready var _animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var _signal_connected: bool = false
var _can_interact: bool = true
var _dialogue_finished_callable: Callable
var _interaction_disabled_until_frame: int = -1

func _ready() -> void:
	_ensure_dialog_system()
	_setup_world_prompt()

func _process(_delta: float) -> void:
	_update_player_range()
	_update_prompt()

	if _player_in_range and not _dialogue_active and _can_interact and Input.is_action_just_pressed("action") and get_tree().get_frame() > _interaction_disabled_until_frame:
		_can_interact = false
		_start_interaction()
		get_tree().root.set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("action"):
		return
	if not _dialogue_active and _player_in_range and _can_interact and get_tree().get_frame() > _interaction_disabled_until_frame:
		_can_interact = false
		_start_interaction()
		get_tree().root.set_input_as_handled()

func _setup_world_prompt() -> void:
	_prompt_label = Label.new()
	_prompt_label.text = "[E] Talk to Wizard"
	_prompt_label.visible = false
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 11)
	_prompt_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45, 1.0))
	_prompt_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_prompt_label.add_theme_constant_override("shadow_offset_x", 1)
	_prompt_label.add_theme_constant_override("shadow_offset_y", 1)
	_prompt_label.position = Vector2(-46, -36)
	add_child(_prompt_label)

func _ensure_dialog_system() -> void:
	if _dialog_system and is_instance_valid(_dialog_system):
		return
	_dialog_system = get_tree().root.get_node_or_null("DialogSystem") as DialogSystemNode
	if _dialog_system == null:
		var packed := load("res://ui/dialog/dialog_system.tscn") as PackedScene
		if packed:
			_dialog_system = packed.instantiate() as DialogSystemNode
			_dialog_system.name = "DialogSystem"
			get_tree().root.add_child.call_deferred(_dialog_system)

func _update_player_range() -> void:
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	if player == null:
		_player_in_range = false
		return
	if _animated_sprite:
		_animated_sprite.flip_h = player.global_position.x < global_position.x
	_player_in_range = global_position.distance_to(player.global_position) <= interact_distance

func _update_prompt() -> void:
	if _prompt_label:
		_prompt_label.visible = _player_in_range and not _dialogue_active

func _start_interaction() -> void:
	var stage_count: int = SceneManager.STAGE_ORDER.size()
	var stage_index: int = SceneManager.current_stage_index

	if not SceneManager.wizard_quest_started:
		SceneManager.wizard_quest_started = true
		SceneManager.save_progress()
		_start_dialogue([
			"Traveler, the Kernel Labyrinth is out of balance!",
			"Clear the five scheduling trials: FCFS, SJF, Priority, SRTF, and Round Robin.",
			"Collect Data Shards along the way to power your OS Skills, and return to me when all five fall."
		])
		return

	if stage_index < stage_count:
		var remaining := _remaining_stages_text(stage_index)
		_start_dialogue([
			"Your trials continue, traveler.",
			"Remaining guardians: %s." % remaining,
			"Return once all five CPU scheduling guardians are defeated."
		])
		return

	if not SceneManager.wizard_reward_claimed:
		SceneManager.wizard_reward_claimed = true
		SceneManager.save_progress()
		_launch_outro_after_dialogue = true
		var egg_bonus: String = " And you uncovered all 6 Mystery Eggs — true Seeker of Hidden Kernels!" if SceneManager.run_stats.eggs_found.size() >= SceneManager.TOTAL_EGGS_IN_WORLD else ""
		_start_dialogue([
			"All five scheduling trials mastered!" + egg_bonus + " I grant you...",
			"...the Kernel Master's Friendship Badge!"
		])
		return

	_start_dialogue([
		"You already carry the Friendship Badge.",
		"Guard the Kernel well, hero of scheduling."
	])

func _remaining_stages_text(stage_index: int) -> String:
	var remaining: Array[String] = []
	for i in range(stage_index, SceneManager.STAGE_ORDER.size()):
		var key: String = SceneManager.STAGE_ORDER[i]
		remaining.append(String(SceneManager.STAGE_LABELS.get(key, key)))
	return ", ".join(remaining)

func _start_dialogue(lines: Array[String]) -> void:
	_dialogue_lines = lines
	_line_index = -1
	_dialogue_active = true
	SceneManager.wizard_dialogue_active = true
	_quest_menu_visible_before_dialogue = SceneManager.quest_menu_visible
	SceneManager.quest_menu_visible = false
	SceneManager._refresh_hud()
	_set_player_input_enabled(false)
	_interaction_disabled_until_frame = get_tree().get_frame() + 3

	_ensure_dialog_system()
	if _dialog_system and not _signal_connected:
		_dialogue_finished_callable = Callable(self, "_on_dialogue_finished")
		_dialog_system.connect("dialogue_finished", _dialogue_finished_callable)
		_signal_connected = true
	_advance_dialogue()

func _advance_dialogue() -> void:
	if not _dialogue_active:
		return
	_line_index += 1
	if _line_index >= _dialogue_lines.size():
		_close_dialogue()
		return
	_ensure_dialog_system()
	if _dialog_system == null:
		_close_dialogue()
		return
	var frame := 1 if (_launch_outro_after_dialogue and _line_index == 1) else 3
	_dialog_system.show_dialogue(_dialogue_lines[_line_index], "Wizard", null, 0.0, frame)
	if _launch_outro_after_dialogue and _line_index == 1:
		_show_developer_badge()

func _close_dialogue() -> void:
	var should_launch_outro: bool = _launch_outro_after_dialogue
	_launch_outro_after_dialogue = false
	_dialogue_active = false
	_can_interact = true
	SceneManager.wizard_dialogue_active = false
	SceneManager.quest_menu_visible = true if should_launch_outro else _quest_menu_visible_before_dialogue
	SceneManager.save_progress()
	SceneManager._refresh_hud()
	_interaction_disabled_until_frame = get_tree().get_frame() + 2

	if _dialog_system and _signal_connected:
		_dialog_system.disconnect("dialogue_finished", _dialogue_finished_callable)
		_signal_connected = false
	if _dialog_system:
		_dialog_system.force_hide()

	if not should_launch_outro:
		_set_player_input_enabled(true)
		return

	var player := get_tree().get_first_node_in_group("Player")
	if player:
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)
		if player is CanvasItem:
			(player as CanvasItem).visible = false
		player.queue_free()
	await get_tree().process_frame
	get_tree().change_scene_to_file(ENDING_OUTRO_SCENE)

func _on_dialogue_finished() -> void:
	if _dialogue_active:
		_advance_dialogue()

func _set_player_input_enabled(enabled: bool) -> void:
	var player := get_tree().get_first_node_in_group("Player")
	if player:
		player.set_process(enabled)
		player.set_physics_process(enabled)
		player.set_process_unhandled_input(enabled)

func _show_developer_badge() -> void:
	_ensure_dialog_system()
	if _dialog_system == null:
		return
	var developer_sprite := _dialog_system.get_node_or_null("DialogUI/Sprite2D") as Sprite2D
	if developer_sprite == null:
		return
	developer_sprite.visible = true
	developer_sprite.scale = Vector2(0.08, 0.08)
	developer_sprite.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween := create_tween().set_parallel(true)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(developer_sprite, "scale", Vector2(0.26, 0.26), 0.6)
	tween.tween_property(developer_sprite, "modulate:a", 1.0, 0.4)
