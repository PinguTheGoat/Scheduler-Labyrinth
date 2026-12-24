extends Control

const SETTINGS_MODAL_SCENE: PackedScene = preload("res://ui/menu/settings_modal.tscn")
const CODEX_MODAL_SCENE: PackedScene = preload("res://ui/menu/codex_modal.tscn")
const SANDBOX_LAB_SCENE: String = "res://ui/menu/sandbox_lab.tscn"
const SRC: int = 1

@onready var sky_layer: TileMapLayer = %SkyLayer
@onready var parallax_far: Parallax2D = %ParallaxFar
@onready var far_layer: TileMapLayer = %FarLayer
@onready var parallax_mid: Parallax2D = %ParallaxMid
@onready var mid_layer: TileMapLayer = %MidLayer
@onready var terrace_layer: TileMapLayer = %TerraceLayer
@onready var hero_sprite: Sprite2D = %HeroPreview
@onready var shard_preview: Sprite2D = %ShardPreview
@onready var continue_btn: Button = %ContinueBtn
@onready var new_game_btn: Button = %NewGameBtn
@onready var endless_btn: Button = %EndlessBtn
@onready var sandbox_btn: Button = %SandboxBtn
@onready var codex_btn: Button = %CodexBtn
@onready var settings_btn: Button = %SettingsBtn
@onready var quit_btn: Button = %QuitBtn
@onready var intel_title_label: Label = %IntelTitle
@onready var intel_body_label: Label = %IntelBody
@onready var gantt_ticker: Control = %GanttTicker
@onready var cursor_label: Label = %CursorLabel
@onready var accent_bar: ColorRect = %AccentBar

var _menu_buttons: Array[Button] = []
var _active_modal: Node = null
var _hero_time: float = 0.0
var _ticker_time: float = 0.0
var _btn_base_x: Dictionary = {}

func _ready() -> void:
	_build_diorama()
	SceneManager.show_main_menu()
	_refresh_menu_state()
	_wire_buttons()
	_focus_initial_button()

func _process(delta: float) -> void:
	if parallax_far:
		parallax_far.scroll_offset.x -= 6.0 * delta
	if parallax_mid:
		parallax_mid.scroll_offset.x -= 14.0 * delta
	_hero_time += delta
	if hero_sprite:
		hero_sprite.position.y = 148.0 + sin(_hero_time * 2.4) * 1.0
	if shard_preview:
		shard_preview.position.y = 146.0 + cos(_hero_time * 3.0) * 2.5
	_ticker_time += delta
	if gantt_ticker and gantt_ticker.has_method("set_ticker_phase"):
		gantt_ticker.call("set_ticker_phase", _ticker_time)

func _build_diorama() -> void:
	# 1. Full twilight sky gradient (col 30, rows 7..15)
	if sky_layer:
		sky_layer.clear()
		for x in range(0, 16):
			for y in range(0, 9):
				sky_layer.set_cell(Vector2i(x, y), SRC, Vector2i(30, 7 + y))

	# 2. Far parallax complete pine forest (tiled across 480px repeat width = 15 tiles)
	if far_layer:
		far_layer.clear()
		for tx in [0, 4, 8, 12]:
			_paint_small_pine(far_layer, tx, 8)
		for tx in [2, 10]:
			_paint_tall_pine(far_layer, tx, 8)

	# 3. Mid parallax complete pine forest
	if mid_layer:
		mid_layer.clear()
		for tx in [1, 6, 11]:
			_paint_tall_pine(mid_layer, tx, 8)
		for tx in [4, 9, 13]:
			_paint_small_pine(mid_layer, tx, 8)

	# 4. Foreground stone overlook terrace + ruined castle battlement
	if terrace_layer:
		terrace_layer.clear()
		# Left castle ruin behind hero
		_paint_castle_ruin(terrace_layer, 1, 2, 6)
		# Walkable stone bridge overlook (x=0..7, y=6) + stone foundation (y=7..8)
		for x in range(0, 8):
			var col_idx: int = 0 if x == 0 else (5 if x == 7 else (1 + (x % 4)))
			terrace_layer.set_cell(Vector2i(x, 6), SRC, Vector2i(col_idx, 6))
			terrace_layer.set_cell(Vector2i(x, 7), SRC, Vector2i(col_idx, 9))
			terrace_layer.set_cell(Vector2i(x, 8), SRC, Vector2i(col_idx, 12))
		# Decorative foliage & boulders
		terrace_layer.set_cell(Vector2i(0, 5), SRC, Vector2i(20, 7))
		terrace_layer.set_cell(Vector2i(5, 5), SRC, Vector2i(16, 7))
		terrace_layer.set_cell(Vector2i(6, 5), SRC, Vector2i(20, 6))

func _paint_small_pine(layer: TileMapLayer, x0: int, y_base: int) -> void:
	for dx in range(3):
		for dy in range(7):
			layer.set_cell(Vector2i(x0 + dx, y_base - 6 + dy), SRC, Vector2i(23 + dx, 9 + dy))

func _paint_tall_pine(layer: TileMapLayer, x0: int, y_base: int) -> void:
	for dx in range(5):
		layer.set_cell(Vector2i(x0 + dx, y_base - 9), SRC, Vector2i(25 + dx, 6))
	for dx in range(4):
		for dy in range(9):
			layer.set_cell(Vector2i(x0 + dx, y_base - 8 + dy), SRC, Vector2i(25 + dx, 7 + dy))

func _paint_castle_ruin(layer: TileMapLayer, x0: int, y0: int, y1: int) -> void:
	for dx in range(4):
		layer.set_cell(Vector2i(x0 + dx, y0), SRC, Vector2i(11 + dx, 6))
		for y in range(y0 + 1, y1 + 1):
			layer.set_cell(Vector2i(x0 + dx, y), SRC, Vector2i(11 + dx, 7 + ((y - y0) % 5)))

func _wire_buttons() -> void:
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	endless_btn.pressed.connect(_on_endless_pressed)
	sandbox_btn.pressed.connect(_on_sandbox_pressed)
	codex_btn.pressed.connect(_on_codex_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

	_menu_buttons = [continue_btn, new_game_btn, endless_btn, sandbox_btn, codex_btn, settings_btn, quit_btn]
	await get_tree().process_frame
	for btn in _menu_buttons:
		_btn_base_x[btn] = btn.position.x
		btn.focus_entered.connect(_on_button_focused.bind(btn))
		btn.mouse_entered.connect(func() -> void:
			if btn.visible:
				btn.grab_focus()
		)

func _refresh_menu_state() -> void:
	var has_save: bool = SceneManager.has_save_file()
	continue_btn.visible = has_save
	var best_score: int = SceneManager.run_stats.endless_high_score
	endless_btn.text = "ENDLESS ARENA  [%d]" % best_score if best_score > 0 else "ENDLESS ARENA"
	_update_intel_card(continue_btn if has_save else new_game_btn)

func _focus_initial_button() -> void:
	if continue_btn.visible:
		continue_btn.grab_focus()
		_on_button_focused(continue_btn)
	else:
		new_game_btn.grab_focus()
		_on_button_focused(new_game_btn)

func _on_button_focused(btn: Button) -> void:
	_play_ui("ui_hover")
	for b in _menu_buttons:
		var base_x: float = float(_btn_base_x.get(b, b.position.x))
		var target_x: float = base_x - 6.0 if b == btn else base_x
		var tw := create_tween()
		tw.tween_property(b, "position:x", target_x, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if cursor_label and btn.visible:
		cursor_label.global_position = Vector2(btn.global_position.x - 14.0, btn.global_position.y + 3.0)
	if accent_bar and btn.visible:
		accent_bar.global_position = Vector2(btn.global_position.x - 4.0, btn.global_position.y + 2.0)
		accent_bar.size.y = btn.size.y - 4.0
	_update_intel_card(btn)

func _update_intel_card(btn: Button) -> void:
	if intel_title_label == null or intel_body_label == null:
		return
	match btn:
		continue_btn:
			var st_idx := mini(SceneManager.current_stage_index + 1, SceneManager.STAGE_ORDER.size())
			intel_title_label.text = "CONTINUE ADVENTURE"
			intel_body_label.text = "Stage %d/%d  |  Shards %d/%d  |  Eggs %d/%d" % [
				st_idx, SceneManager.STAGE_ORDER.size(),
				SceneManager.run_stats.shards_collected.size(), SceneManager.TOTAL_SHARDS_IN_WORLD,
				SceneManager.run_stats.eggs_found.size(), SceneManager.TOTAL_EGGS_IN_WORLD
			]
		new_game_btn:
			intel_title_label.text = "NEW CAMPAIGN"
			intel_body_label.text = "6 interconnected rooms, 5 CPU bosses & 6 hidden Mystery Eggs."
		endless_btn:
			intel_title_label.text = "ENDLESS ARENA"
			intel_body_label.text = "Arcade survival across all 5 algorithms. Best Score: %d" % SceneManager.run_stats.endless_high_score
		sandbox_btn:
			intel_title_label.text = "SANDBOX LAB"
			intel_body_label.text = "Edit custom AT, BT, PR & Quantum and watch live Gantt charts."
		codex_btn:
			intel_title_label.text = "OS GRIMOIRE"
			intel_body_label.text = "Scheduling rules, formulas & Mystery Egg riddles (%d/%d found)." % [
				SceneManager.run_stats.eggs_found.size(), SceneManager.TOTAL_EGGS_IN_WORLD
			]
		settings_btn:
			intel_title_label.text = "SETTINGS"
			intel_body_label.text = "Audio, Difficulty (%s), VFX & Save management." % GameConfig.get_difficulty_label()
		quit_btn:
			intel_title_label.text = "QUIT GAME"
			intel_body_label.text = "Return to desktop."

func _on_continue_pressed() -> void:
	_play_ui("ui_click")
	SceneManager.continue_game()

func _on_new_game_pressed() -> void:
	_play_ui("ui_click")
	SceneManager.start_new_game()

func _on_endless_pressed() -> void:
	_play_ui("ui_click")
	SceneManager.start_endless_battle()

func _on_sandbox_pressed() -> void:
	_play_ui("ui_click")
	get_tree().change_scene_to_file(SANDBOX_LAB_SCENE)

func _on_codex_pressed() -> void:
	_play_ui("ui_click")
	_open_modal(CODEX_MODAL_SCENE)

func _on_settings_pressed() -> void:
	_play_ui("ui_click")
	_open_modal(SETTINGS_MODAL_SCENE)

func _on_quit_pressed() -> void:
	_play_ui("ui_click")
	get_tree().quit()

func _open_modal(packed: PackedScene) -> void:
	if _active_modal and is_instance_valid(_active_modal):
		_active_modal.queue_free()
	_active_modal = packed.instantiate()
	add_child(_active_modal)
	_active_modal.tree_exited.connect(func() -> void:
		_refresh_menu_state()
		_focus_initial_button()
	)

func _play_ui(sfx_name: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_ui"):
		audio.call("play_ui", sfx_name)
