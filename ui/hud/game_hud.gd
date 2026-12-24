extends Control

signal pause_resume_requested
signal pause_codex_requested
signal pause_settings_requested
signal pause_restart_room_requested
signal pause_main_menu_requested
signal game_over_retry_requested
signal game_over_menu_requested
signal quest_toggle_requested

const HEART_FULL_TEXTURE: Texture2D = preload("res://ui/icons/heart_full.svg")
const HEART_EMPTY_TEXTURE: Texture2D = preload("res://ui/icons/heart_empty.svg")

@onready var top_bar: Control = $TopBar
@onready var hearts_row: HBoxContainer = %HeartsRow
@onready var dash_bar: ProgressBar = %DashBar
@onready var shards_label: Label = %ShardsLabel
@onready var eggs_label: Label = %EggsLabel
@onready var overclock_label: Label = %OverclockLabel
@onready var quest_toggle_button: Button = %QuestToggleButton
@onready var quest_panel: PanelContainer = %QuestPanel
@onready var quest_label: Label = %QuestLabel
@onready var biome_banner: PanelContainer = %BiomeBanner
@onready var biome_label: Label = %BiomeLabel
@onready var vignette_rect: ColorRect = $VignetteRect

@onready var pause_overlay: Control = $PauseOverlay
@onready var pause_resume_btn: Button = %PauseResumeBtn
@onready var pause_codex_btn: Button = %PauseCodexBtn
@onready var pause_settings_btn: Button = %PauseSettingsBtn
@onready var pause_restart_btn: Button = %PauseRestartBtn
@onready var pause_menu_btn: Button = %PauseMenuBtn

@onready var game_over_overlay: Control = $GameOverOverlay
@onready var game_over_restart_btn: Button = %GameOverRestartBtn
@onready var game_over_menu_btn: Button = %GameOverMenuBtn

var _last_hearts: int = -1
var _banner_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	quest_toggle_button.pressed.connect(func() -> void:
		_play_ui_click()
		quest_toggle_requested.emit()
	)
	pause_resume_btn.pressed.connect(func() -> void:
		_play_ui_click()
		pause_resume_requested.emit()
	)
	pause_codex_btn.pressed.connect(func() -> void:
		_play_ui_click()
		pause_codex_requested.emit()
	)
	pause_settings_btn.pressed.connect(func() -> void:
		_play_ui_click()
		pause_settings_requested.emit()
	)
	pause_restart_btn.pressed.connect(func() -> void:
		_play_ui_click()
		pause_restart_room_requested.emit()
	)
	pause_menu_btn.pressed.connect(func() -> void:
		_play_ui_click()
		pause_main_menu_requested.emit()
	)
	game_over_restart_btn.pressed.connect(func() -> void:
		_play_ui_click()
		game_over_retry_requested.emit()
	)
	game_over_menu_btn.pressed.connect(func() -> void:
		_play_ui_click()
		game_over_menu_requested.emit()
	)

	biome_banner.visible = false
	pause_overlay.visible = false
	game_over_overlay.visible = false

func set_gameplay_visible(should_show: bool, in_battle: bool, wizard_dialogue: bool) -> void:
	visible = should_show
	top_bar.visible = should_show and not in_battle and not wizard_dialogue
	if vignette_rect:
		vignette_rect.visible = should_show

func update_hearts(current_hearts: int, max_hearts: int) -> void:
	if hearts_row == null:
		return
	while hearts_row.get_child_count() < max_hearts:
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(14, 14)
		hearts_row.add_child(icon)
	while hearts_row.get_child_count() > max_hearts:
		var child := hearts_row.get_child(hearts_row.get_child_count() - 1)
		child.queue_free()

	for i in range(max_hearts):
		var icon := hearts_row.get_child(i) as TextureRect
		if icon:
			icon.texture = HEART_FULL_TEXTURE if i < current_hearts else HEART_EMPTY_TEXTURE

	if _last_hearts >= 0 and current_hearts < _last_hearts:
		for i in range(current_hearts, mini(_last_hearts, hearts_row.get_child_count())):
			var icon := hearts_row.get_child(i) as Control
			if icon:
				var tw := create_tween()
				tw.tween_property(icon, "scale", Vector2(1.25, 1.25), 0.08)
				tw.tween_property(icon, "scale", Vector2.ONE, 0.1)
	_last_hearts = current_hearts

	if vignette_rect and vignette_rect.material is ShaderMaterial:
		var mat := vignette_rect.material as ShaderMaterial
		mat.set_shader_parameter("danger_amount", 1.0 if current_hearts == 1 else 0.0)

func update_dash_cooldown(ratio_ready: float) -> void:
	if dash_bar:
		dash_bar.value = clampf(ratio_ready, 0.0, 1.0) * 100.0

func update_resources(shards: int, total_shards: int, overclock: int, eggs: int = 0, total_eggs: int = 6) -> void:
	if shards_label:
		shards_label.text = "SHARDS %d/%d" % [shards, total_shards]
	if eggs_label:
		eggs_label.text = "EGGS %d/%d" % [eggs, total_eggs]
	if overclock_label:
		overclock_label.text = "OC %d" % overclock

func show_discovery_banner(title: String, subtitle: String = "") -> void:
	var full_text := title if subtitle.is_empty() else "%s  —  %s" % [title, subtitle]
	show_biome_banner(full_text)

func update_quest_tracker(quest_started: bool, menu_visible: bool, tracker_text: String) -> void:
	quest_toggle_button.visible = quest_started
	quest_toggle_button.text = "QUEST [-]" if menu_visible else "QUEST [+]"
	quest_panel.visible = quest_started and menu_visible
	quest_label.text = tracker_text

func show_biome_banner(title: String) -> void:
	if biome_banner == null or biome_label == null:
		return
	biome_label.text = title
	biome_banner.visible = true
	biome_banner.modulate.a = 0.0
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(biome_banner, "modulate:a", 1.0, 0.25)
	_banner_tween.tween_interval(1.8)
	_banner_tween.tween_property(biome_banner, "modulate:a", 0.0, 0.4)
	_banner_tween.tween_callback(func() -> void: biome_banner.visible = false)

func set_pause_visible(show_pause: bool) -> void:
	pause_overlay.visible = show_pause
	if show_pause:
		pause_resume_btn.grab_focus()

func set_game_over_visible(show_go: bool) -> void:
	game_over_overlay.visible = show_go
	if show_go:
		game_over_restart_btn.grab_focus()

func _play_ui_click() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_ui"):
		audio.call("play_ui", "ui_click")
