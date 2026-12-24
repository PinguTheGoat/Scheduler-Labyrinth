extends Node

enum DifficultyPreset { STORY = 0, STANDARD = 1, KERNEL_PANIC = 2 }

const SETTINGS_FILE_PATH: String = "user://settings.cfg"

signal settings_changed

var difficulty_preset: int = DifficultyPreset.STANDARD
var starting_player_hearts: int = 3
var starting_enemy_hearts: int = 3
var base_enemy_hearts: int = 3
var max_enemy_hearts: int = 5
var timer_multiplier: float = 1.0

var reveal_duration: float = 1.8
var enable_detailed_explanations: bool = true
var question_difficulty_scale: float = 1.0

var enable_screen_shake: bool = true
var enable_floating_damage: bool = true
var enable_animations: bool = true

var enable_keyboard_shortcuts: bool = true
var keyboard_shortcut_keys: Array[int] = [KEY_1, KEY_2, KEY_3, KEY_4]

var difficulty_multiplier_per_win: float = 1.08
var difficulty_multiplier_per_loss: float = 0.92
var min_difficulty: float = 0.75
var max_difficulty: float = 1.65

var master_volume: float = 0.85
var music_volume: float = 0.65
var sfx_volume: float = 0.85
var ui_volume: float = 0.85

func _ready() -> void:
	add_to_group("autoload")
	load_settings()
	apply_preset(difficulty_preset, false)

func apply_preset(preset: int, save_after: bool = true) -> void:
	difficulty_preset = clampi(preset, DifficultyPreset.STORY, DifficultyPreset.KERNEL_PANIC)
	match difficulty_preset:
		DifficultyPreset.STORY:
			starting_player_hearts = 4
			timer_multiplier = 1.35
			base_enemy_hearts = 2
		DifficultyPreset.KERNEL_PANIC:
			starting_player_hearts = 2
			timer_multiplier = 0.75
			base_enemy_hearts = 4
		_:
			starting_player_hearts = 3
			timer_multiplier = 1.0
			base_enemy_hearts = 3
	starting_enemy_hearts = base_enemy_hearts
	if save_after:
		save_settings()
	settings_changed.emit()

func reset() -> void:
	apply_preset(difficulty_preset, false)
	question_difficulty_scale = 1.0

func scale_up_difficulty() -> void:
	question_difficulty_scale = minf(max_difficulty, question_difficulty_scale * difficulty_multiplier_per_win)

func scale_down_difficulty() -> void:
	question_difficulty_scale = maxf(min_difficulty, question_difficulty_scale * difficulty_multiplier_per_loss)

func get_scaled_enemy_hearts(stage_base_hearts: int = -1) -> int:
	var base: int = base_enemy_hearts if stage_base_hearts < 0 else stage_base_hearts
	var preset_bonus: int = 0
	if difficulty_preset == DifficultyPreset.STORY:
		preset_bonus = -1
	elif difficulty_preset == DifficultyPreset.KERNEL_PANIC:
		preset_bonus = 1
	var scaled: int = int(round(float(base + preset_bonus) * clampf(question_difficulty_scale, 0.85, 1.35)))
	return clampi(scaled, 2, max_enemy_hearts)

func get_difficulty_percentage() -> int:
	return int(round(question_difficulty_scale * 100.0))

func get_difficulty_label() -> String:
	match difficulty_preset:
		DifficultyPreset.STORY:
			return "Story"
		DifficultyPreset.KERNEL_PANIC:
			return "Kernel Panic"
		_:
			return "Standard"

func get_keyboard_shortcut_for_answer(index: int) -> int:
	if index >= 0 and index < keyboard_shortcut_keys.size():
		return keyboard_shortcut_keys[index]
	return -1

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("gameplay", "difficulty_preset", difficulty_preset)
	cfg.set_value("gameplay", "detailed_explanations", enable_detailed_explanations)
	cfg.set_value("vfx", "screen_shake", enable_screen_shake)
	cfg.set_value("vfx", "floating_damage", enable_floating_damage)
	cfg.set_value("vfx", "animations", enable_animations)
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "ui", ui_volume)
	cfg.save(SETTINGS_FILE_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_FILE_PATH) != OK:
		return
	difficulty_preset = int(cfg.get_value("gameplay", "difficulty_preset", DifficultyPreset.STANDARD))
	enable_detailed_explanations = bool(cfg.get_value("gameplay", "detailed_explanations", true))
	enable_screen_shake = bool(cfg.get_value("vfx", "screen_shake", true))
	enable_floating_damage = bool(cfg.get_value("vfx", "floating_damage", true))
	enable_animations = bool(cfg.get_value("vfx", "animations", true))
	master_volume = float(cfg.get_value("audio", "master", 0.85))
	music_volume = float(cfg.get_value("audio", "music", 0.65))
	sfx_volume = float(cfg.get_value("audio", "sfx", 0.85))
	ui_volume = float(cfg.get_value("audio", "ui", 0.85))
