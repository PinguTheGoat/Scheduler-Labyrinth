extends Control

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var difficulty_btn: Button = %DifficultyBtn
@onready var shake_check: CheckButton = %ShakeCheck
@onready var explain_check: CheckButton = %ExplainCheck
@onready var reset_save_btn: Button = %ResetSaveBtn
@onready var close_btn: Button = %CloseBtn

var _confirm_reset: bool = false

func _ready() -> void:
	master_slider.value = GameConfig.master_volume * 100.0
	music_slider.value = GameConfig.music_volume * 100.0
	sfx_slider.value = GameConfig.sfx_volume * 100.0
	shake_check.button_pressed = GameConfig.enable_screen_shake
	explain_check.button_pressed = GameConfig.enable_detailed_explanations
	_sync_difficulty_text()

	master_slider.value_changed.connect(func(v: float) -> void:
		GameConfig.master_volume = v / 100.0
		AudioManager.set_bus_volume(&"Master", GameConfig.master_volume)
		GameConfig.save_settings()
	)
	music_slider.value_changed.connect(func(v: float) -> void:
		GameConfig.music_volume = v / 100.0
		AudioManager.set_bus_volume(&"Music", GameConfig.music_volume)
		GameConfig.save_settings()
	)
	sfx_slider.value_changed.connect(func(v: float) -> void:
		GameConfig.sfx_volume = v / 100.0
		GameConfig.ui_volume = v / 100.0
		AudioManager.set_bus_volume(&"SFX", GameConfig.sfx_volume)
		AudioManager.set_bus_volume(&"UI", GameConfig.ui_volume)
		GameConfig.save_settings()
	)
	difficulty_btn.pressed.connect(_on_difficulty_pressed)
	shake_check.toggled.connect(func(on: bool) -> void:
		GameConfig.enable_screen_shake = on
		GameConfig.save_settings()
	)
	explain_check.toggled.connect(func(on: bool) -> void:
		GameConfig.enable_detailed_explanations = on
		GameConfig.save_settings()
	)
	reset_save_btn.pressed.connect(_on_reset_save_pressed)
	close_btn.pressed.connect(_on_close_pressed)
	close_btn.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_on_close_pressed()
		get_viewport().set_input_as_handled()

func _on_difficulty_pressed() -> void:
	AudioManager.play_ui("ui_click")
	var next_preset: int = (GameConfig.difficulty_preset + 1) % 3
	GameConfig.apply_preset(next_preset, true)
	_sync_difficulty_text()

func _sync_difficulty_text() -> void:
	difficulty_btn.text = "DIFFICULTY: %s" % GameConfig.get_difficulty_label().to_upper()

func _on_reset_save_pressed() -> void:
	AudioManager.play_ui("ui_click")
	if not _confirm_reset:
		_confirm_reset = true
		reset_save_btn.text = "CLICK AGAIN TO CONFIRM"
		return
	SceneManager.delete_save_file()
	_confirm_reset = false
	reset_save_btn.text = "SAVE CLEARED"
	reset_save_btn.disabled = true

func _on_close_pressed() -> void:
	AudioManager.play_ui("ui_click")
	queue_free()
