extends CanvasLayer

signal load_scene_started
signal new_scene_ready(target_name: String, offset: Vector2)
signal load_scene_finished
signal battle_stage_started(stage_type: String)
signal battle_stage_cleared(stage_type: String)
signal battle_stage_failed(stage_type: String)
signal enemy_battle_finished(stage_type: String, player_won: bool)
signal game_over_changed(is_game_over: bool)
signal hearts_changed(current_hearts: int, max_hearts: int)
signal shards_changed(collected_count: int, total_count: int)
signal overclock_changed(charge: int)
signal egg_discovered(egg_data: MysteryEggData)

const BATTLE_SCENE: PackedScene = preload("res://ui/battle/battle_scene.tscn")
const GAME_HUD_SCENE: PackedScene = preload("res://ui/hud/game_hud.tscn")
const PLAYER_SCENE: PackedScene = preload("res://entities/player/player.tscn")
const TRANSITION_SHADER: Shader = preload("res://shaders/screen_transition.gdshader")

const MAIN_MENU_SCENE: String = "res://ui/menu/main_menu.tscn"
const START_SCENE: String = "res://levels/forest/01_sanctuary.tscn"
const SAVE_FILE_PATH: String = "user://progress.cfg"
const TOTAL_SHARDS_IN_WORLD: int = 12
const TOTAL_EGGS_IN_WORLD: int = 6

const EGG_IDS: Array[String] = [
	"egg_01_obsidian",
	"egg_02_amber",
	"egg_03_emerald",
	"egg_04_amethyst",
	"egg_05_astral",
	"egg_06_volcanic"
]

const STAGE_ORDER: Array[String] = ["fcfs", "sjf", "priority", "srtf", "round_robin"]
const STAGE_LABELS: Dictionary = {
	"fcfs": "FCFS",
	"sjf": "SJF",
	"priority": "Priority",
	"srtf": "SRTF",
	"round_robin": "Round Robin"
}
const ROOM_TITLES: Dictionary = {
	"01_sanctuary.tscn": "01 // SANCTUARY",
	"02_fcfs_glade.tscn": "02 // FCFS GLADE",
	"03_sjf_canopy.tscn": "03 // SJF CANOPY",
	"04_priority_crypt.tscn": "04 // PRIORITY CRYPT",
	"05_srtf_hollow.tscn": "05 // SRTF HOLLOW",
	"06_dragon_sanctum.tscn": "06 // DRAGON SANCTUM"
}

var stage_data_map: Dictionary = {}
var egg_data_map: Dictionary = {}
var current_stage_index: int = 0
var player_hearts: int = 3
var max_player_hearts: int = 3
var wizard_quest_started: bool = false
var wizard_reward_claimed: bool = false
var wizard_dialogue_active: bool = false
var quest_menu_visible: bool = true
var game_over: bool = false
var overclock_charge: int = 0
var current_room_path: String = START_SCENE
var run_stats: RunStats = RunStats.new()

var _gameplay_ui_visible: bool = false
var _battle_instance: Control
var _battle_request_type: String = ""
var _stage_enemy_hearts: Dictionary = {}
var _pending_transition: Dictionary = {
	"new_scene": "",
	"target_area": "",
	"player_offset": Vector2.ZERO,
	"dir": "left"
}

var _hud: Control
var _transition_rect: ColorRect
var _modal_overlay: Node = null
var _run_timer_active: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_stage_resources()
	_load_egg_resources()
	_setup_hud_and_transition()
	_load_progress()
	_refresh_hud()
	await get_tree().process_frame
	load_scene_finished.emit()
	_ensure_player_processing_enabled()

func _process(delta: float) -> void:
	if _run_timer_active and _gameplay_ui_visible and not get_tree().paused and not game_over:
		run_stats.run_elapsed_seconds += delta

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and _gameplay_ui_visible and _battle_instance == null and not game_over:
			if _modal_overlay and is_instance_valid(_modal_overlay):
				_modal_overlay.queue_free()
				_modal_overlay = null
				return
			toggle_pause()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_TAB and wizard_quest_started and _gameplay_ui_visible and _battle_instance == null and not game_over:
			quest_menu_visible = not quest_menu_visible
			_refresh_hud()

func _load_stage_resources() -> void:
	stage_data_map.clear()
	for sid in STAGE_ORDER:
		var path := "res://data/stages/%s.tres" % sid
		if ResourceLoader.exists(path):
			var res := load(path) as StageData
			if res:
				stage_data_map[sid] = res

func get_stage_data(stage_id: String) -> StageData:
	return stage_data_map.get(stage_id.to_lower(), null) as StageData

func _load_egg_resources() -> void:
	egg_data_map.clear()
	for eid in EGG_IDS:
		var path := "res://data/eggs/%s.tres" % eid
		if ResourceLoader.exists(path):
			var res := load(path) as MysteryEggData
			if res:
				egg_data_map[eid] = res

func get_egg_data(egg_id: String) -> MysteryEggData:
	return egg_data_map.get(egg_id, null) as MysteryEggData

func is_egg_found(egg_id: String) -> bool:
	return run_stats.eggs_found.has(egg_id)

func has_egg_buff(buff_id: String) -> bool:
	for eid in run_stats.eggs_found:
		var ed := get_egg_data(eid)
		if ed and ed.buff_id == buff_id:
			return true
	return false

func discover_egg(egg_id: String) -> void:
	if run_stats.eggs_found.has(egg_id):
		return
	run_stats.eggs_found.append(egg_id)
	var ed := get_egg_data(egg_id)
	if ed:
		match ed.buff_id:
			"max_heart":
				max_player_hearts += 1
				player_hearts = mini(max_player_hearts, player_hearts + 1)
				hearts_changed.emit(player_hearts, max_player_hearts)
			"bonus_oc":
				overclock_charge = mini(overclock_charge + 2, 9)
				overclock_changed.emit(overclock_charge)
		egg_discovered.emit(ed)
		if _hud and _hud.has_method("show_discovery_banner"):
			_hud.call("show_discovery_banner", "MYSTERY EGG FOUND: %s" % ed.display_name.to_upper(), ed.buff_summary)
	_refresh_hud()
	save_progress()

func _setup_hud_and_transition() -> void:
	_hud = GAME_HUD_SCENE.instantiate()
	add_child(_hud)
	_hud.quest_toggle_requested.connect(_on_quest_toggle_pressed)
	_hud.pause_resume_requested.connect(_on_pause_resume_pressed)
	_hud.pause_codex_requested.connect(_on_pause_codex_pressed)
	_hud.pause_settings_requested.connect(_on_pause_settings_pressed)
	_hud.pause_restart_room_requested.connect(restart_to_start_scene)
	_hud.pause_main_menu_requested.connect(return_to_main_menu)
	_hud.game_over_retry_requested.connect(restart_run)
	_hud.game_over_menu_requested.connect(return_to_main_menu)

	_transition_rect = ColorRect.new()
	_transition_rect.name = "TransitionRect"
	_transition_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_transition_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_rect.visible = false
	var mat := ShaderMaterial.new()
	mat.shader = TRANSITION_SHADER
	mat.set_shader_parameter("progress", 0.0)
	_transition_rect.material = mat
	add_child(_transition_rect)

	_set_gameplay_ui_visible(false)

func _refresh_hud() -> void:
	if _hud == null:
		return
	var in_battle: bool = _battle_instance != null
	_hud.call("set_gameplay_visible", _gameplay_ui_visible, in_battle, wizard_dialogue_active)
	_hud.call("update_hearts", player_hearts, max_player_hearts)
	_hud.call("update_resources", run_stats.shards_collected.size(), TOTAL_SHARDS_IN_WORLD, overclock_charge, run_stats.eggs_found.size(), TOTAL_EGGS_IN_WORLD)
	_hud.call("update_quest_tracker", wizard_quest_started, quest_menu_visible, _build_tracker_text())
	_hud.call("set_game_over_visible", game_over)

func update_dash_hud(ratio_ready: float) -> void:
	if _hud:
		_hud.call("update_dash_cooldown", ratio_ready)

func _set_gameplay_ui_visible(should_show: bool) -> void:
	_gameplay_ui_visible = should_show
	_refresh_hud()

func _build_tracker_text() -> String:
	var lines: Array[String] = ["Trials:"]
	for i in range(STAGE_ORDER.size()):
		var sid: String = STAGE_ORDER[i]
		var done: bool = current_stage_index > i
		var mark: String = "[x]" if done else "[ ]"
		lines.append("%s %s" % [mark, String(STAGE_LABELS.get(sid, sid))])
	if current_stage_index >= STAGE_ORDER.size():
		lines.append("[x] Claim Badge" if wizard_reward_claimed else "[ ] Claim Badge")
	return "\n".join(lines)

func show_main_menu() -> void:
	get_tree().paused = false
	_run_timer_active = false
	if _hud:
		_hud.call("set_pause_visible", false)
	_set_gameplay_ui_visible(false)
	_play_bgm("title")

func start_new_game() -> void:
	restart_run()

func continue_game() -> void:
	_load_progress()
	get_tree().paused = false
	if _hud:
		_hud.call("set_pause_visible", false)
	_set_gameplay_ui_visible(true)
	_run_timer_active = true
	var target_room: String = current_room_path if ResourceLoader.exists(current_room_path) else START_SCENE
	transition_scene(target_room, "BackToForest", Vector2.ZERO, "left")

func return_to_main_menu() -> void:
	get_tree().paused = false
	_run_timer_active = false
	if _hud:
		_hud.call("set_pause_visible", false)
	_set_gameplay_ui_visible(false)
	if _battle_instance:
		_battle_instance.queue_free()
		_battle_instance = null
	var player: Node = get_tree().get_first_node_in_group("Player")
	if player:
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)
		if player is CanvasItem:
			(player as CanvasItem).visible = false
		player.queue_free()
	save_progress()
	await _play_transition_in()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
	_play_bgm("title")
	await _play_transition_out()

func toggle_pause() -> void:
	if game_over or not _gameplay_ui_visible or _battle_instance != null:
		return
	if get_tree().paused:
		_on_pause_resume_pressed()
		return
	get_tree().paused = true
	if _hud:
		_hud.call("set_pause_visible", true)

func resume_game() -> void:
	_on_pause_resume_pressed()

func _on_pause_resume_pressed() -> void:
	get_tree().paused = false
	if _hud:
		_hud.call("set_pause_visible", false)

func _on_pause_codex_pressed() -> void:
	_open_pause_modal("res://ui/menu/codex_modal.tscn")

func _on_pause_settings_pressed() -> void:
	_open_pause_modal("res://ui/menu/settings_modal.tscn")

func _open_pause_modal(scene_path: String) -> void:
	if _modal_overlay and is_instance_valid(_modal_overlay):
		_modal_overlay.queue_free()
	if not ResourceLoader.exists(scene_path):
		return
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	_modal_overlay = packed.instantiate()
	_modal_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_modal_overlay)

func _on_quest_toggle_pressed() -> void:
	quest_menu_visible = not quest_menu_visible
	_refresh_hud()

func get_stage_index(stage_type: String) -> int:
	return STAGE_ORDER.find(stage_type.to_lower())

func is_stage_cleared(stage_type: String) -> bool:
	var idx: int = get_stage_index(stage_type)
	if idx < 0:
		return false
	return current_stage_index > idx

func is_shard_collected(shard_id: String) -> bool:
	return run_stats.shards_collected.has(shard_id)

func collect_shard(shard_id: String) -> void:
	if not run_stats.shards_collected.has(shard_id):
		run_stats.shards_collected.append(shard_id)
	overclock_charge = mini(overclock_charge + 1, 9)
	shards_changed.emit(run_stats.shards_collected.size(), TOTAL_SHARDS_IN_WORLD)
	overclock_changed.emit(overclock_charge)
	_refresh_hud()
	save_progress()

func heal_player_full() -> void:
	player_hearts = max_player_hearts
	hearts_changed.emit(player_hearts, max_player_hearts)
	_refresh_hud()
	save_progress()

func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_FILE_PATH)

func delete_save_file() -> void:
	if FileAccess.file_exists(SAVE_FILE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_FILE_PATH))
	_reset_run_state(false)

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("run", "current_stage_index", current_stage_index)
	cfg.set_value("run", "player_hearts", player_hearts)
	cfg.set_value("run", "max_player_hearts", max_player_hearts)
	cfg.set_value("run", "wizard_quest_started", wizard_quest_started)
	cfg.set_value("run", "wizard_reward_claimed", wizard_reward_claimed)
	cfg.set_value("run", "quest_menu_visible", quest_menu_visible)
	cfg.set_value("run", "overclock_charge", overclock_charge)
	cfg.set_value("run", "current_room_path", current_room_path)
	for sid in STAGE_ORDER:
		cfg.set_value("enemy_hp", sid, int(_stage_enemy_hearts.get(sid, -1)))
	cfg.set_value("stats", "correct_answers", run_stats.correct_answers)
	cfg.set_value("stats", "wrong_answers", run_stats.wrong_answers)
	cfg.set_value("stats", "best_streak", run_stats.best_streak)
	cfg.set_value("stats", "deaths", run_stats.deaths)
	cfg.set_value("stats", "shards_collected", run_stats.shards_collected)
	cfg.set_value("stats", "eggs_found", run_stats.eggs_found)
	cfg.set_value("stats", "stages_cleared", run_stats.stages_cleared)
	cfg.set_value("stats", "endless_high_score", run_stats.endless_high_score)
	cfg.set_value("stats", "endless_best_streak", run_stats.endless_best_streak)
	cfg.set_value("stats", "per_algo_correct", run_stats.per_algo_correct)
	cfg.set_value("stats", "per_algo_total", run_stats.per_algo_total)
	cfg.set_value("stats", "run_elapsed_seconds", run_stats.run_elapsed_seconds)
	cfg.save(SAVE_FILE_PATH)

func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_FILE_PATH) != OK:
		return
	current_stage_index = clampi(int(cfg.get_value("run", "current_stage_index", 0)), 0, STAGE_ORDER.size())
	max_player_hearts = maxi(1, int(cfg.get_value("run", "max_player_hearts", GameConfig.starting_player_hearts)))
	player_hearts = clampi(int(cfg.get_value("run", "player_hearts", max_player_hearts)), 1, max_player_hearts)
	wizard_quest_started = bool(cfg.get_value("run", "wizard_quest_started", false))
	wizard_reward_claimed = bool(cfg.get_value("run", "wizard_reward_claimed", false))
	quest_menu_visible = bool(cfg.get_value("run", "quest_menu_visible", true))
	overclock_charge = int(cfg.get_value("run", "overclock_charge", 0))
	current_room_path = String(cfg.get_value("run", "current_room_path", START_SCENE))
	_stage_enemy_hearts.clear()
	for sid in STAGE_ORDER:
		var hp: int = int(cfg.get_value("enemy_hp", sid, -1))
		if hp >= 0:
			_stage_enemy_hearts[sid] = hp

	run_stats.correct_answers = int(cfg.get_value("stats", "correct_answers", 0))
	run_stats.wrong_answers = int(cfg.get_value("stats", "wrong_answers", 0))
	run_stats.best_streak = int(cfg.get_value("stats", "best_streak", 0))
	run_stats.deaths = int(cfg.get_value("stats", "deaths", 0))
	run_stats.shards_collected.assign(cfg.get_value("stats", "shards_collected", []))
	run_stats.eggs_found.assign(cfg.get_value("stats", "eggs_found", []))
	run_stats.stages_cleared.assign(cfg.get_value("stats", "stages_cleared", []))
	run_stats.endless_high_score = int(cfg.get_value("stats", "endless_high_score", 0))
	run_stats.endless_best_streak = int(cfg.get_value("stats", "endless_best_streak", 0))
	run_stats.per_algo_correct = cfg.get_value("stats", "per_algo_correct", {})
	run_stats.per_algo_total = cfg.get_value("stats", "per_algo_total", {})
	run_stats.run_elapsed_seconds = float(cfg.get_value("stats", "run_elapsed_seconds", 0.0))

func restart_to_start_scene() -> void:
	get_tree().paused = false
	if _hud:
		_hud.call("set_pause_visible", false)
	_set_gameplay_ui_visible(true)
	_run_timer_active = true
	transition_scene(START_SCENE, "BackToForest", Vector2.ZERO, "left")

func restart_run() -> void:
	_reset_run_state(true)
	restart_to_start_scene()

func _reset_run_state(write_save: bool) -> void:
	GameConfig.reset()
	current_stage_index = 0
	max_player_hearts = GameConfig.starting_player_hearts
	player_hearts = max_player_hearts
	wizard_quest_started = false
	wizard_reward_claimed = false
	wizard_dialogue_active = false
	quest_menu_visible = true
	overclock_charge = 0
	current_room_path = START_SCENE
	_stage_enemy_hearts.clear()
	run_stats.reset_campaign()
	_set_game_over(false)
	if _hud:
		_hud.call("set_pause_visible", false)
	if write_save:
		save_progress()
	_refresh_hud()

func _set_game_over(value: bool) -> void:
	game_over = value
	game_over_changed.emit(game_over)
	_refresh_hud()
	if game_over:
		get_tree().paused = true
		if _hud:
			_hud.call("set_pause_visible", false)
		save_progress()
	var player: Node = get_tree().get_first_node_in_group("Player")
	if player:
		player.set_process(not game_over)
		player.set_physics_process(not game_over)
		player.set_process_unhandled_input(not game_over)

func _ensure_player_processing_enabled() -> void:
	var player: Node = get_tree().get_first_node_in_group("Player")
	if player:
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_unhandled_input(true)
		if player is CanvasItem:
			(player as CanvasItem).visible = true

func start_enemy_battle(requested_stage: String = "") -> void:
	if _battle_instance != null:
		return
	if game_over:
		enemy_battle_finished.emit("none", false)
		return
	_set_gameplay_ui_visible(true)

	var stage_type: String = requested_stage.to_lower().strip_edges()
	if stage_type == "" or get_stage_index(stage_type) < 0:
		if current_stage_index >= STAGE_ORDER.size():
			enemy_battle_finished.emit("none", true)
			return
		stage_type = STAGE_ORDER[current_stage_index]

	_battle_request_type = "encounter"
	var enemy_hearts_for_stage: int = int(_stage_enemy_hearts.get(stage_type, -1))
	battle_stage_started.emit(stage_type)

	var stage_res := get_stage_data(stage_type)
	_play_bgm(stage_res.bgm_track if stage_res else "battle")

	_battle_instance = BATTLE_SCENE.instantiate()
	add_child(_battle_instance)
	_battle_instance.battle_finished.connect(_on_battle_finished)
	_battle_instance.battle_cancelled.connect(_on_battle_cancelled)
	_battle_instance.setup_battle(stage_type, player_hearts, enemy_hearts_for_stage)
	_refresh_hud()

func start_endless_battle() -> void:
	if _battle_instance != null:
		return
	_battle_request_type = "endless"
	_set_gameplay_ui_visible(false)
	_play_bgm("boss")

	_battle_instance = BATTLE_SCENE.instantiate()
	add_child(_battle_instance)
	_battle_instance.battle_finished.connect(_on_endless_finished)
	_battle_instance.battle_cancelled.connect(_on_endless_cancelled)
	_battle_instance.setup_endless_battle()

func transition_scene(new_scene: String, target_area: String, player_offset: Vector2, _dir: String) -> void:
	load_scene_started.emit()
	_set_gameplay_ui_visible(true)
	if _hud:
		_hud.call("set_pause_visible", false)
	get_tree().paused = false
	current_room_path = new_scene
	save_progress()

	await _play_transition_in()

	var requested: Error = ResourceLoader.load_threaded_request(new_scene, "PackedScene", false)
	if requested == OK or requested == ERR_BUSY:
		var progress: Array = []
		while true:
			var status: int = ResourceLoader.load_threaded_get_status(new_scene, progress)
			if status == ResourceLoader.THREAD_LOAD_LOADED:
				break
			if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				break
			await get_tree().process_frame
		var loaded_resource: Resource = ResourceLoader.load_threaded_get(new_scene)
		if loaded_resource is PackedScene:
			get_tree().change_scene_to_packed(loaded_resource as PackedScene)
		else:
			get_tree().change_scene_to_file(new_scene)
	else:
		get_tree().change_scene_to_file(new_scene)

	await get_tree().tree_changed
	await get_tree().process_frame
	_position_player_at_target_area(target_area, player_offset)
	new_scene_ready.emit(target_area, player_offset)
	await get_tree().process_frame
	_position_player_at_target_area(target_area, player_offset)
	_ensure_player_processing_enabled()

	_play_bgm("forest")
	var file_name := new_scene.get_file()
	if ROOM_TITLES.has(file_name) and _hud:
		_hud.call("show_biome_banner", ROOM_TITLES[file_name])

	await _play_transition_out()
	load_scene_finished.emit()

func _position_player_at_target_area(target_area: String, player_offset: Vector2) -> void:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		return
	var effective_target_name: String = target_area.strip_edges()
	if effective_target_name == "":
		effective_target_name = "BackToForest"
	var target_node: Node = scene_root.find_child(effective_target_name, true, false)
	if target_node == null and effective_target_name != "BackToForest":
		target_node = scene_root.find_child("BackToForest", true, false)
	if target_node == null:
		target_node = scene_root.find_child("LevelTransition", true, false)
	if target_node == null or not target_node is Node2D:
		return
	var player: Node = get_tree().get_first_node_in_group("Player")
	if player == null and current_room_path.begins_with("res://levels/"):
		player = PLAYER_SCENE.instantiate()
		get_tree().root.add_child(player)
	if player == null or not player is Node2D:
		return
	(player as Node2D).global_position = (target_node as Node2D).global_position + player_offset

func _on_battle_finished(stage_type: String, player_won: bool, player_hearts_remaining: int) -> void:
	if _battle_instance:
		_battle_instance.queue_free()
		_battle_instance = null
	_ensure_player_processing_enabled()
	_play_bgm("forest")

	if player_won:
		_stage_enemy_hearts.erase(stage_type)
		player_hearts = clampi(player_hearts_remaining, 1, max_player_hearts)
		var won_idx: int = get_stage_index(stage_type)
		if won_idx >= 0:
			current_stage_index = maxi(current_stage_index, won_idx + 1)
		else:
			current_stage_index += 1
		if not run_stats.stages_cleared.has(stage_type):
			run_stats.stages_cleared.append(stage_type)
		battle_stage_cleared.emit(stage_type)
		if _battle_request_type == "encounter":
			enemy_battle_finished.emit(stage_type, true)
		_battle_request_type = ""
		save_progress()
		_refresh_hud()
		return

	player_hearts = maxi(0, player_hearts_remaining)
	if player_hearts <= 0:
		run_stats.deaths += 1
		_battle_request_type = ""
		_set_game_over(true)
		return

	battle_stage_failed.emit(stage_type)
	if _battle_request_type == "encounter":
		enemy_battle_finished.emit(stage_type, false)
	_battle_request_type = ""
	save_progress()
	_refresh_hud()

func _on_battle_cancelled(stage_type: String, player_hearts_remaining: int, enemy_hearts_remaining: int) -> void:
	if _battle_instance:
		_battle_instance.queue_free()
		_battle_instance = null
	_ensure_player_processing_enabled()
	_play_bgm("forest")
	player_hearts = clampi(player_hearts_remaining, 0, max_player_hearts)
	_stage_enemy_hearts[stage_type.to_lower()] = maxi(0, enemy_hearts_remaining)
	if _battle_request_type == "encounter":
		enemy_battle_finished.emit(stage_type, false)
	_battle_request_type = ""
	save_progress()
	_refresh_hud()

func _on_endless_finished(_stage_type: String, _player_won: bool, _score: int) -> void:
	if _battle_instance:
		_battle_instance.queue_free()
		_battle_instance = null
	_battle_request_type = ""
	save_progress()
	_play_bgm("title")

func _on_endless_cancelled(_stage_type: String, _p: int, _e: int) -> void:
	if _battle_instance:
		_battle_instance.queue_free()
		_battle_instance = null
	_battle_request_type = ""
	save_progress()
	_play_bgm("title")

func _play_bgm(track: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio and audio.has_method("play_bgm"):
		audio.call("play_bgm", track)

func _play_transition_in() -> void:
	if _transition_rect == null or not (_transition_rect.material is ShaderMaterial):
		return
	_transition_rect.visible = true
	var mat := _transition_rect.material as ShaderMaterial
	mat.set_shader_parameter("progress", 0.0)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("progress", v), 0.0, 1.0, 0.22)
	await tw.finished

func _play_transition_out() -> void:
	if _transition_rect == null or not (_transition_rect.material is ShaderMaterial):
		return
	var mat := _transition_rect.material as ShaderMaterial
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("progress", v), 1.0, 0.0, 0.25)
	await tw.finished
	_transition_rect.visible = false
