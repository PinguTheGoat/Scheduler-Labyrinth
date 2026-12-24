extends Control

signal battle_finished(stage_type: String, player_won: bool, player_hearts_remaining: int)
signal battle_cancelled(stage_type: String, player_hearts_remaining: int, enemy_hearts_remaining: int)

const FCFSGenerator = preload("res://systems/scheduling/fcfs_generator.gd")
const SJFGenerator = preload("res://systems/scheduling/sjf_generator.gd")
const PriorityGenerator = preload("res://systems/scheduling/priority_generator.gd")
const SRTFGenerator = preload("res://systems/scheduling/srtf_generator.gd")
const RoundRobinGenerator = preload("res://systems/scheduling/round_robin_generator.gd")

const HEART_FULL_TEXTURE: Texture2D = preload("res://ui/icons/heart_full.svg")
const HEART_EMPTY_TEXTURE: Texture2D = preload("res://ui/icons/heart_empty.svg")

const PORTRAIT_TEXTURES: Dictionary = {
	"slime": preload("res://ui/dialog/sprites/portraits/slime_portrait.png"),
	"sentinel": preload("res://ui/dialog/sprites/portraits/slime_portrait.png"),
	"necromancer": preload("res://ui/dialog/sprites/portraits/necromancer_portrait.png"),
	"phantom": preload("res://ui/dialog/sprites/portraits/necromancer_portrait.png"),
	"dragon": preload("res://ui/dialog/sprites/portraits/dragon_portrait.png")
}

const SKILL_PATHS: Array[String] = [
	"res://data/skills/cache_hint.tres",
	"res://data/skills/interrupt_freeze.tres",
	"res://data/skills/context_switch.tres",
	"res://data/skills/defrag_heal.tres"
]

@onready var stage_label: Label = %StageLabel
@onready var player_label: Label = %PlayerLabel
@onready var player_hearts_row: HBoxContainer = %PlayerHearts
@onready var streak_label: Label = %StreakLabel
@onready var enemy_label: Label = %EnemyLabel
@onready var enemy_hearts_row: HBoxContainer = %EnemyHearts
@onready var hero_sprite: Sprite2D = %HeroSprite
@onready var enemy_sprite: Sprite2D = %EnemySprite
@onready var battle_timer_label: Label = %BattleTimerLabel
@onready var skills_row: HBoxContainer = %SkillsRow
@onready var prompt_label: Label = %PromptLabel
@onready var process_table: VBoxContainer = %ProcessTable
@onready var process_scroll: ScrollContainer = %ProcessScroll
@onready var gantt_chart: Control = %GanttChart
@onready var feedback_label: Label = %FeedbackLabel
@onready var explanation_toggle: CheckButton = %ExplanationToggle
@onready var submit_button: Button = %SubmitButtonFloating
@onready var back_button: Button = %BackButton
@onready var explanation_button: Button = %ExplanationButton
@onready var explanation_overlay: PanelContainer = %ExplanationOverlay
@onready var explanation_text: RichTextLabel = %ExplanationText
@onready var explanation_back_button: Button = %ExplanationBackButton
@onready var stage_summary_overlay: PanelContainer = %StageSummaryOverlay
@onready var stage_summary_title: Label = %StageSummaryTitle
@onready var stage_summary_text: RichTextLabel = %StageSummaryText
@onready var stage_summary_continue_button: Button = %StageSummaryContinueButton
@onready var battle_timer: Timer = %BattleTimer
@onready var backdrop: ColorRect = $Backdrop
@onready var center_container: CenterContainer = $CenterContainer

@export var battle_time_limit_seconds: float = 35.0

var _stage_type: String = "fcfs"
var _stage_data: StageData
var _is_endless: bool = false
var _endless_wave: int = 1
var _endless_score: int = 0
var _player_hearts: int = 3
var _player_max_hearts: int = 3
var _enemy_hearts: int = 3
var _enemy_max_hearts: int = 3
var _current_problem: Dictionary = {}
var _answer_input: LineEdit
var _question_metric: String = "waiting"
var _awaiting_next_question: bool = false
var _last_answer_was_correct: bool = false
var _has_answer_result: bool = false
var _last_guess: String = ""
var _last_correct: String = ""
var _latest_explanation_text: String = ""
var _current_question_type: String = "fill_blank"
var _selected_answer_text: String = ""
var _choice_buttons: Array[Button] = []
var _dispatch_picks: Array[String] = []
var _dispatch_target_len: int = 3
var _dispatch_preview_label: Label
var _current_enemy_name: String = "Slime"
var _dialog_system: DialogSystemNode
var _pending_battle_end: bool = false
var _pending_battle_end_win: bool = false
var _battle_time_remaining_at_end: int = 0
var _correct_answers: int = 0
var _wrong_answers: int = 0
var _streak: int = 0
var _summary_ready: bool = false
var _summary_player_won: bool = false
var _last_tick_second: int = -1
var _freeze_timer: float = 0.0
var _skills: Array[OSSkillData] = []
var _skill_uses: Dictionary = {}
var _skill_buttons: Dictionary = {}
var _idle_time: float = 0.0
var _opening_cb: Callable
var _end_cb: Callable

func _ready() -> void:
	battle_timer.timeout.connect(_on_battle_timer_timeout)
	submit_button.pressed.connect(_on_submit_pressed)
	explanation_toggle.toggled.connect(_on_explanation_toggle_toggled)
	back_button.pressed.connect(_on_back_pressed)
	explanation_button.pressed.connect(_on_explanation_pressed)
	explanation_back_button.pressed.connect(_on_explanation_back_pressed)
	stage_summary_continue_button.pressed.connect(_on_stage_summary_continue_pressed)

	explanation_toggle.button_pressed = GameConfig.enable_detailed_explanations
	explanation_overlay.visible = false
	stage_summary_overlay.visible = false
	explanation_button.disabled = true
	_load_skills()
	_init_dialogue_system()

func _process(delta: float) -> void:
	_idle_time += delta
	if hero_sprite:
		hero_sprite.position.y = 22.0 + sin(_idle_time * 3.0) * 1.2
	if enemy_sprite:
		enemy_sprite.position.y = 22.0 + cos(_idle_time * 2.5) * 1.4

	if _freeze_timer > 0.0:
		_freeze_timer = maxf(0.0, _freeze_timer - delta)
		if _freeze_timer <= 0.0 and battle_timer and not battle_timer.is_stopped():
			battle_timer.paused = false
	_sync_timer_label()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER:
		if explanation_overlay.visible or stage_summary_overlay.visible:
			return
		if _awaiting_next_question:
			_next_or_endless_question()
			get_viewport().set_input_as_handled()
		elif _current_question_type == "fill_blank" and _answer_input and _answer_input.text.strip_edges().is_valid_int():
			_submit_answer()
			get_viewport().set_input_as_handled()
		elif _current_question_type == "dispatch" and _dispatch_picks.size() == _dispatch_target_len:
			_submit_answer()
			get_viewport().set_input_as_handled()
	elif GameConfig.enable_keyboard_shortcuts and (_current_question_type == "multiple_choice" or _current_question_type == "ordering"):
		for i in range(mini(GameConfig.keyboard_shortcut_keys.size(), _choice_buttons.size())):
			if key_event.keycode == GameConfig.keyboard_shortcut_keys[i]:
				_on_choice_button_pressed(str(_choice_buttons[i].text))
				get_viewport().set_input_as_handled()
				break

func _load_skills() -> void:
	_skills.clear()
	for path in SKILL_PATHS:
		if ResourceLoader.exists(path):
			var sk := load(path) as OSSkillData
			if sk:
				_skills.append(sk)

func _build_skill_bar() -> void:
	for c in skills_row.get_children():
		c.queue_free()
	_skill_buttons.clear()
	for sk in _skills:
		var btn := Button.new()
		btn.text = sk.short_label
		btn.tooltip_text = "%s (%d OC)\n%s" % [sk.display_name, sk.overclock_cost, sk.description]
		btn.custom_minimum_size = Vector2(36, 15)
		btn.add_theme_font_size_override("font_size", 9)
		btn.pressed.connect(_on_skill_pressed.bind(sk))
		skills_row.add_child(btn)
		_skill_buttons[sk.skill_id] = btn
	_refresh_skill_bar()

func _refresh_skill_bar() -> void:
	for sk in _skills:
		var btn := _skill_buttons.get(sk.skill_id) as Button
		if btn == null:
			continue
		var used: int = int(_skill_uses.get(sk.skill_id, 0))
		var can_afford: bool = SceneManager.overclock_charge >= sk.overclock_cost
		var extra_uses: int = 1 if (sk.skill_id == "cache_hint" and SceneManager.has_egg_buff("bonus_oc")) else 0
		var not_used_up: bool = used < (sk.uses_per_battle + extra_uses)
		var heal_blocked: bool = sk.skill_id == "defrag_heal" and _player_hearts >= _player_max_hearts
		btn.disabled = _awaiting_next_question or not can_afford or not not_used_up or heal_blocked
		btn.text = "%s(%d)" % [sk.short_label, sk.overclock_cost]

func _on_skill_pressed(sk: OSSkillData) -> void:
	if _awaiting_next_question or SceneManager.overclock_charge < sk.overclock_cost:
		return
	var used: int = int(_skill_uses.get(sk.skill_id, 0))
	var extra_uses: int = 1 if (sk.skill_id == "cache_hint" and SceneManager.has_egg_buff("bonus_oc")) else 0
	if used >= (sk.uses_per_battle + extra_uses):
		return

	SceneManager.overclock_charge -= sk.overclock_cost
	_skill_uses[sk.skill_id] = used + 1
	AudioManager.play_sfx("skill_use")

	match sk.skill_id:
		"cache_hint":
			var procs: Array = _current_problem.get("processes", [])
			var b_idx: int = int(_current_problem.get("blank_index", 0))
			var b_name: String = String(procs[b_idx]["name"]) if b_idx < procs.size() else "P1"
			gantt_chart.call("highlight_process", b_name)
			feedback_label.text = "[HINT] Focus on %s | %s" % [b_name, _stage_data.formula_summary if _stage_data else "TAT=CT-AT, WT=TAT-BT"]
			feedback_label.add_theme_color_override("font_color", Color(0.32, 0.78, 0.85, 1.0))
		"interrupt_freeze":
			_freeze_timer = 12.0
			if battle_timer and not battle_timer.is_stopped():
				battle_timer.paused = true
			feedback_label.text = "[FREEZE] Clock suspended for 12s!"
			feedback_label.add_theme_color_override("font_color", Color(0.45, 0.68, 0.96, 1.0))
		"context_switch":
			feedback_label.text = "[REROLL] Context switched to a new schedule!"
			feedback_label.add_theme_color_override("font_color", Color(0.95, 0.76, 0.31, 1.0))
			_generate_question()
		"defrag_heal":
			_player_hearts = mini(_player_max_hearts, _player_hearts + 1)
			AudioManager.play_sfx("heal")
			feedback_label.text = "[DEFRAG] Restored +1 Player Heart!"
			feedback_label.add_theme_color_override("font_color", Color(0.35, 0.85, 0.56, 1.0))
			_sync_heart_rows()

	_sync_streak_and_oc()
	_refresh_skill_bar()

func setup_battle(stage_type: String, player_hearts: int = -1, enemy_hearts: int = -1) -> void:
	_is_endless = false
	_disable_world_player()
	_stage_type = stage_type.to_lower()
	_stage_data = SceneManager.get_stage_data(_stage_type)

	var base_time: float = _stage_data.time_limit_seconds if _stage_data else 35.0
	var egg_time_bonus: float = 10.0 if SceneManager.has_egg_buff("bonus_time") else 0.0
	battle_time_limit_seconds = (base_time * GameConfig.timer_multiplier) + egg_time_bonus
	if SceneManager.has_egg_buff("preempt_oc"):
		SceneManager.overclock_charge = mini(9, SceneManager.overclock_charge + 2)
	_player_max_hearts = maxi(GameConfig.starting_player_hearts, SceneManager.max_player_hearts)
	_player_hearts = _player_max_hearts if player_hearts < 0 else clampi(player_hearts, 1, _player_max_hearts)

	var base_ehp: int = _stage_data.base_enemy_hearts if _stage_data else 3
	_enemy_hearts = GameConfig.get_scaled_enemy_hearts(base_ehp) if enemy_hearts < 0 else enemy_hearts
	_enemy_max_hearts = maxi(base_ehp, _enemy_hearts)
	_current_enemy_name = _stage_data.enemy_name if _stage_data else _stage_type.to_upper()

	_reset_battle_ui_state()
	_setup_enemy_portrait()
	_build_skill_bar()

	center_container.visible = false
	_ensure_dialog_system()
	if _dialog_system:
		_opening_cb = Callable(self, "_on_opening_dialogue_finished")
		if not _dialog_system.is_connected("dialogue_finished", _opening_cb):
			_dialog_system.connect("dialogue_finished", _opening_cb)
	backdrop.visible = false
	var intro_txt: String = _stage_data.intro_lines[0] if (_stage_data and not _stage_data.intro_lines.is_empty()) else "Let us begin the scheduling trial!"
	_show_battle_dialogue(intro_txt, 0.0, 3)

func setup_endless_battle() -> void:
	_is_endless = true
	_endless_wave = 1
	_endless_score = 0
	_player_max_hearts = 3
	_player_hearts = 3
	_enemy_max_hearts = 1
	_enemy_hearts = 1
	_reset_battle_ui_state()
	_build_skill_bar()
	back_button.text = "EXIT"
	_pick_endless_stage()
	center_container.visible = true
	backdrop.visible = true
	battle_timer.start(battle_time_limit_seconds)
	_generate_question()

func _pick_endless_stage() -> void:
	var idx: int = (_endless_wave - 1) % SceneManager.STAGE_ORDER.size()
	_stage_type = SceneManager.STAGE_ORDER[idx]
	_stage_data = SceneManager.get_stage_data(_stage_type)
	_current_enemy_name = _stage_data.enemy_name if _stage_data else _stage_type.to_upper()
	battle_time_limit_seconds = maxf(20.0, 40.0 - float(_endless_wave) * 1.2)
	_setup_enemy_portrait()

func _reset_battle_ui_state() -> void:
	player_label.text = "HERO"
	enemy_label.text = _current_enemy_name.to_upper()
	_awaiting_next_question = false
	_last_answer_was_correct = false
	_has_answer_result = false
	_latest_explanation_text = ""
	_selected_answer_text = ""
	_dispatch_picks.clear()
	_clear_choice_buttons()
	_correct_answers = 0
	_wrong_answers = 0
	_streak = 0
	_freeze_timer = 0.0
	_last_tick_second = -1
	_skill_uses.clear()
	_summary_ready = false
	_pending_battle_end = false
	feedback_label.text = ""
	explanation_button.disabled = true
	explanation_overlay.visible = false
	stage_summary_overlay.visible = false
	battle_timer.stop()
	battle_timer.paused = false
	_sync_heart_rows()
	_sync_streak_and_oc()
	_sync_timer_label()

func _setup_enemy_portrait() -> void:
	if enemy_sprite == null:
		return
	var pkey: String = _stage_data.portrait_key if _stage_data else "slime"
	enemy_sprite.texture = PORTRAIT_TEXTURES.get(pkey, PORTRAIT_TEXTURES["slime"])
	enemy_sprite.hframes = 4
	enemy_sprite.frame = 3
	if pkey == "sentinel":
		enemy_sprite.modulate = Color(0.45, 0.95, 0.65, 1.0)
	elif pkey == "phantom":
		enemy_sprite.modulate = Color(0.45, 0.90, 1.0, 0.88)
	else:
		enemy_sprite.modulate = Color.WHITE

func _disable_world_player() -> void:
	var player: Node = get_tree().get_first_node_in_group("Player")
	if player:
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)

func _on_opening_dialogue_finished() -> void:
	if _dialog_system:
		if _dialog_system.is_connected("dialogue_finished", _opening_cb):
			_dialog_system.disconnect("dialogue_finished", _opening_cb)
		_dialog_system.force_hide()
	backdrop.visible = true
	center_container.visible = true
	battle_timer.start(battle_time_limit_seconds)
	_sync_timer_label()
	_generate_question()

func _next_or_endless_question() -> void:
	if _is_endless:
		_endless_wave += 1
		_pick_endless_stage()
		battle_timer.start(battle_time_limit_seconds)
	_generate_question()

func _generate_question() -> void:
	_awaiting_next_question = false
	_last_answer_was_correct = false
	_has_answer_result = false
	_latest_explanation_text = ""
	_selected_answer_text = ""
	_dispatch_picks.clear()
	_clear_choice_buttons()

	_current_problem = _generate_problem()
	if _current_problem.is_empty():
		feedback_label.text = "Unable to generate problem."
		return

	if _is_endless:
		stage_label.text = "WAVE %d // %s (SCORE %d)" % [_endless_wave, _stage_type.to_upper(), _endless_score]
	else:
		var stage_num: int = maxi(1, SceneManager.get_stage_index(_stage_type) + 1)
		stage_label.text = "STAGE %d // %s" % [stage_num, String(_current_problem.get("algorithm", _stage_type))]

	enemy_label.text = _current_enemy_name.to_upper()
	_sync_heart_rows()
	_sync_streak_and_oc()
	_build_process_table(_current_problem)
	gantt_chart.call("set_chart", _current_problem["gantt"], int(_current_problem["gantt_blank_index"]))

	prompt_label.text = String(_current_problem.get("question_prompt", "Solve the scheduling table."))
	feedback_label.text = ""
	explanation_button.disabled = true
	explanation_overlay.visible = false
	submit_button.disabled = false

	match _current_question_type:
		"fill_blank":
			submit_button.text = "SUBMIT ANSWER [ENTER]"
		"dispatch":
			submit_button.text = "SUBMIT ORDER (%d/%d)" % [_dispatch_picks.size(), _dispatch_target_len]
		_:
			submit_button.text = "SELECT CHOICE [1-4]"

	_build_question_choices(_current_problem)
	_refresh_skill_bar()
	if _current_question_type == "fill_blank" and _answer_input:
		_answer_input.editable = true
		_answer_input.grab_focus()

func _generate_problem() -> Dictionary:
	var diff_scale: float = GameConfig.question_difficulty_scale + (0.15 * float(_endless_wave / 4) if _is_endless else 0.0)
	var problem: Dictionary = {}
	match _stage_type:
		"fcfs":
			problem = FCFSGenerator.generate(diff_scale)
		"sjf":
			problem = SJFGenerator.generate(diff_scale)
		"priority":
			problem = PriorityGenerator.generate(diff_scale)
		"srtf":
			problem = SRTFGenerator.generate(diff_scale)
		"round_robin":
			problem = RoundRobinGenerator.generate(diff_scale)
		_:
			problem = FCFSGenerator.generate(diff_scale)

	if problem.is_empty():
		return problem

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var modes: Array[String] = ["fill_blank", "multiple_choice", "dispatch", "ordering"]
	_current_question_type = modes[rng.randi_range(0, modes.size() - 1)]

	var processes: Array = problem["processes"]
	var blank_index: int = int(problem["blank_index"])
	var blank_name: String = String(processes[blank_index]["name"])

	match _current_question_type:
		"dispatch":
			_question_metric = "dispatch"
			var order: Array = problem.get("dispatch_order", [])
			_dispatch_target_len = mini(4, order.size())
			var target_slice: Array[String] = []
			for i in range(_dispatch_target_len):
				target_slice.append(String(order[i]))
			problem["correct_answer"] = " -> ".join(target_slice)
			problem["question_prompt"] = "Click processes in the first %d CPU execution steps:" % _dispatch_target_len
		"ordering":
			_question_metric = "ordering"
			problem["correct_answer"] = String(problem.get("first_process", "P1"))
			problem["question_prompt"] = "Which process is dispatched FIRST by the CPU?"
		_:
			var metrics: Array[String] = ["waiting", "turnaround", "completion"]
			_question_metric = metrics[rng.randi_range(0, metrics.size() - 1)]
			match _question_metric:
				"completion":
					problem["correct_answer"] = int(problem["completion_times"].get(blank_name, 0))
				"turnaround":
					problem["correct_answer"] = int(problem["turnaround_times"].get(blank_name, 0))
				_:
					problem["correct_answer"] = int(problem["waiting_times"].get(blank_name, 0))

			if _current_question_type == "multiple_choice":
				problem["question_prompt"] = "Select %s's %s Time (or press 1-4):" % [blank_name, _metric_label(_question_metric)]
			else:
				problem["question_prompt"] = "Enter %s's missing %s Time in the table:" % [blank_name, _metric_label(_question_metric)]

	problem["question_metric"] = _question_metric
	return problem

func _build_process_table(problem: Dictionary) -> void:
	for c in process_table.get_children():
		if is_instance_valid(c):
			c.queue_free()
	_answer_input = null
	_dispatch_preview_label = null

	var processes: Array = problem["processes"]
	var waiting_times: Dictionary = problem["waiting_times"]
	var turnaround_times: Dictionary = problem["turnaround_times"]
	var completion_times: Dictionary = problem.get("completion_times", {})
	var has_priority: bool = _stage_type == "priority"
	var show_input: bool = _current_question_type == "fill_blank"

	var headers: Array[String] = ["P", "AT", "BT"]
	if has_priority:
		headers.append("PR")
	headers.append_array(["CT", "TAT", "WT"])
	_add_table_row(headers, true, false, -1)

	var blank_index: int = int(problem["blank_index"])
	var hide_results: bool = _current_question_type == "dispatch" or _current_question_type == "ordering"

	for i in range(processes.size()):
		var p: Dictionary = processes[i]
		var pname: String = String(p["name"])
		var row_vals: Array[String] = [pname, str(p["arrival"]), str(p["burst"])]
		if has_priority:
			row_vals.append(str(p.get("priority", 1)))

		var ct_str: String = "-" if hide_results else str(int(completion_times.get(pname, 0)))
		var tat_str: String = "-" if hide_results else str(int(turnaround_times.get(pname, 0)))
		var wt_str: String = "-" if hide_results else str(int(waiting_times.get(pname, 0)))

		var ct_col: int = row_vals.size()
		row_vals.append("?" if (not hide_results and i == blank_index and _question_metric == "completion") else ct_str)
		var tat_col: int = row_vals.size()
		row_vals.append("?" if (not hide_results and i == blank_index and _question_metric == "turnaround") else tat_str)
		var wt_col: int = row_vals.size()
		row_vals.append("?" if (not hide_results and i == blank_index and _question_metric == "waiting") else wt_str)

		var input_col: int = -1
		if i == blank_index and show_input:
			match _question_metric:
				"completion": input_col = ct_col
				"turnaround": input_col = tat_col
				_: input_col = wt_col

		_add_table_row(row_vals, false, i == blank_index and show_input, input_col)

func _add_table_row(values: Array, is_header: bool, has_input: bool, input_col: int) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 2)
	process_table.add_child(row)

	for i in range(values.size()):
		if has_input and i == input_col:
			var le := LineEdit.new()
			le.placeholder_text = "?"
			le.alignment = HORIZONTAL_ALIGNMENT_CENTER
			le.custom_minimum_size = Vector2(34, 15)
			le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			le.max_length = 3
			le.add_theme_font_size_override("font_size", 10)
			le.text_submitted.connect(func(_t: String) -> void: _submit_answer())
			row.add_child(le)
			_answer_input = le
			continue

		var lbl := Label.new()
		lbl.text = str(values[i])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.custom_minimum_size = Vector2(28, 13)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 10)
		if is_header:
			lbl.add_theme_color_override("font_color", Color(0.95, 0.76, 0.31, 1.0))
		elif i == 0:
			lbl.add_theme_color_override("font_color", Color(0.32, 0.78, 0.85, 1.0))
		row.add_child(lbl)

func _build_question_choices(problem: Dictionary) -> void:
	if _current_question_type == "fill_blank":
		return

	if _current_question_type == "dispatch":
		var bar := HBoxContainer.new()
		bar.add_theme_constant_override("separation", 3)
		process_table.add_child(bar)

		_dispatch_preview_label = Label.new()
		_dispatch_preview_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_dispatch_preview_label.add_theme_font_size_override("font_size", 11)
		_dispatch_preview_label.add_theme_color_override("font_color", Color(0.95, 0.76, 0.31, 1.0))
		_dispatch_preview_label.text = "ORDER: (click below)"
		bar.add_child(_dispatch_preview_label)

		var undo_btn := Button.new()
		undo_btn.text = "UNDO"
		undo_btn.custom_minimum_size = Vector2(36, 16)
		undo_btn.add_theme_font_size_override("font_size", 10)
		undo_btn.pressed.connect(_on_dispatch_undo)
		bar.add_child(undo_btn)

		var grid := HBoxContainer.new()
		grid.add_theme_constant_override("separation", 3)
		process_table.add_child(grid)
		for p in problem["processes"]:
			var pname: String = String(p["name"])
			var b := Button.new()
			b.text = pname
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 17)
			b.add_theme_font_size_override("font_size", 11)
			b.pressed.connect(_on_dispatch_pick.bind(pname))
			grid.add_child(b)
			_choice_buttons.append(b)
		return

	var choices: Array[String] = []
	var correct_text: String = str(problem["correct_answer"])
	if _current_question_type == "ordering":
		for p in problem["processes"]:
			choices.append(String(p["name"]))
		choices.shuffle()
		if choices.size() > 4:
			choices = choices.slice(0, 4)
		if not choices.has(correct_text):
			choices[0] = correct_text
		choices.shuffle()
	else:
		choices = _build_numeric_choices(correct_text)

	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 4)
	process_table.add_child(grid)
	for i in range(choices.size()):
		var c_text: String = choices[i]
		var b := Button.new()
		b.text = c_text
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 18)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(_on_choice_button_pressed.bind(c_text))
		grid.add_child(b)
		_choice_buttons.append(b)

func _on_dispatch_pick(pname: String) -> void:
	if _awaiting_next_question or _dispatch_picks.size() >= _dispatch_target_len:
		return
	AudioManager.play_ui("ui_click")
	_dispatch_picks.append(pname)
	_sync_dispatch_preview()

func _on_dispatch_undo() -> void:
	if _awaiting_next_question or _dispatch_picks.is_empty():
		return
	AudioManager.play_ui("ui_hover")
	_dispatch_picks.pop_back()
	_sync_dispatch_preview()

func _sync_dispatch_preview() -> void:
	if _dispatch_preview_label:
		_dispatch_preview_label.text = "ORDER: " + (" -> ".join(_dispatch_picks) if not _dispatch_picks.is_empty() else "(click below)")
	submit_button.text = "SUBMIT ORDER (%d/%d)" % [_dispatch_picks.size(), _dispatch_target_len]

func _build_numeric_choices(correct_text: String) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var cv: int = int(correct_text)
	var cands: Array[int] = [cv]
	while cands.size() < 4:
		var cand: int = maxi(0, cv + rng.randi_range(-4, 4))
		if not cands.has(cand):
			cands.append(cand)
	cands.shuffle()
	var out: Array[String] = []
	for v in cands:
		out.append(str(v))
	return out

func _on_choice_button_pressed(choice_text: String) -> void:
	AudioManager.play_ui("ui_click")
	_selected_answer_text = choice_text
	_submit_answer()

func _clear_choice_buttons() -> void:
	for b in _choice_buttons:
		if is_instance_valid(b):
			b.queue_free()
	_choice_buttons.clear()

func _on_submit_pressed() -> void:
	_submit_answer()

func _submit_answer() -> void:
	if _awaiting_next_question:
		_next_or_endless_question()
		return
	if submit_button.disabled:
		return

	var answer_text: String = ""
	if _current_question_type == "fill_blank":
		if _answer_input == null:
			return
		answer_text = _answer_input.text.strip_edges()
		if not answer_text.is_valid_int():
			feedback_label.text = "[ERROR] Enter a valid whole number."
			feedback_label.add_theme_color_override("font_color", Color(0.91, 0.36, 0.42, 1.0))
			return
	elif _current_question_type == "dispatch":
		if _dispatch_picks.size() < _dispatch_target_len:
			feedback_label.text = "[ERROR] Pick %d steps before submitting." % _dispatch_target_len
			feedback_label.add_theme_color_override("font_color", Color(0.91, 0.36, 0.42, 1.0))
			return
		answer_text = " -> ".join(_dispatch_picks)
	else:
		answer_text = _selected_answer_text.strip_edges()
		if answer_text.is_empty():
			return

	var correct_text: String = str(_current_problem["correct_answer"])
	_last_guess = answer_text
	_last_correct = correct_text
	_last_answer_was_correct = (answer_text == correct_text)
	_has_answer_result = true

	submit_button.disabled = true
	if _answer_input:
		_answer_input.editable = false
	for b in _choice_buttons:
		if is_instance_valid(b):
			b.disabled = true

	gantt_chart.call("reveal_blank")
	SceneManager.run_stats.record_answer(_stage_type, _last_answer_was_correct)

	if _last_answer_was_correct:
		_correct_answers += 1
		_streak += 1
		var dmg: int = 2 if (_streak >= 3 and not _is_endless) else 1
		_enemy_hearts = maxi(0, _enemy_hearts - dmg)
		SceneManager.overclock_charge = mini(9, SceneManager.overclock_charge + 1)
		GameConfig.scale_up_difficulty()

		if _is_endless:
			_endless_score += 100 * _streak
			SceneManager.run_stats.endless_high_score = maxi(SceneManager.run_stats.endless_high_score, _endless_score)
			SceneManager.run_stats.endless_best_streak = maxi(SceneManager.run_stats.endless_best_streak, _streak)

		if dmg >= 2:
			AudioManager.play_sfx("crit_hit")
			feedback_label.text = "[CRIT x%d!] Overclock strike deals %d DMG!" % [_streak, dmg]
		else:
			AudioManager.play_sfx("attack_hit")
			feedback_label.text = "[OK] Direct hit! %s loses 1 HP." % _current_enemy_name
		feedback_label.add_theme_color_override("font_color", Color(0.35, 0.85, 0.56, 1.0))
		_play_hero_attack_fx(dmg)
	else:
		_wrong_answers += 1
		_streak = 0
		_player_hearts = maxi(0, _player_hearts - 1)
		GameConfig.scale_down_difficulty()
		AudioManager.play_sfx("player_hurt")
		feedback_label.text = "[MISS] Correct: %s" % correct_text
		feedback_label.add_theme_color_override("font_color", Color(0.91, 0.36, 0.42, 1.0))
		_play_enemy_attack_fx()

	if _current_question_type == "fill_blank" and _answer_input:
		_answer_input.text = correct_text

	_latest_explanation_text = _build_explanation_text(_last_answer_was_correct, answer_text, correct_text)
	explanation_button.disabled = false
	_sync_heart_rows()
	_sync_streak_and_oc()

	await get_tree().process_frame
	if not is_inside_tree():
		return

	if _player_hearts <= 0:
		_finish_battle(false)
		return

	if not _is_endless and _enemy_hearts <= 0:
		_finish_battle(true)
		return

	_awaiting_next_question = true
	submit_button.text = "NEXT WAVE [ENTER]" if _is_endless else "NEXT PROBLEM [ENTER]"
	submit_button.disabled = false
	submit_button.grab_focus()
	_refresh_skill_bar()

func _play_hero_attack_fx(dmg: int) -> void:
	if hero_sprite:
		var tw := create_tween()
		tw.tween_property(hero_sprite, "position:x", 32.0, 0.08)
		tw.tween_property(hero_sprite, "position:x", 18.0, 0.14)
	if enemy_sprite and enemy_sprite.material is ShaderMaterial:
		var mat := enemy_sprite.material as ShaderMaterial
		mat.set_shader_parameter("flash_amount", 1.0)
		var ftw := create_tween()
		ftw.tween_method(func(v: float) -> void: mat.set_shader_parameter("flash_amount", v), 1.0, 0.0, 0.22)
	VisualEffects.float_damage(enemy_sprite.get_parent(), -dmg, Vector2(10, -4), Color(0.95, 0.76, 0.31, 1.0))

func _play_enemy_attack_fx() -> void:
	if enemy_sprite:
		var tw := create_tween()
		tw.tween_property(enemy_sprite, "position:x", 6.0, 0.08)
		tw.tween_property(enemy_sprite, "position:x", 20.0, 0.14)
	if hero_sprite:
		VisualEffects.flash(hero_sprite, Color(1.0, 0.35, 0.35, 1.0), 0.25)
	VisualEffects.float_damage(hero_sprite.get_parent(), -1, Vector2(10, -4), Color(0.91, 0.36, 0.42, 1.0))

func _finish_battle(did_win: bool) -> void:
	_battle_time_remaining_at_end = maxi(0, int(ceil(battle_timer.time_left)))
	battle_timer.stop()
	_pending_battle_end = true
	_pending_battle_end_win = did_win

	if _is_endless:
		_show_stage_summary(false)
		return

	if did_win:
		AudioManager.play_sfx("stage_clear")

	center_container.visible = false
	_ensure_dialog_system()
	if _dialog_system:
		_end_cb = Callable(self, "_on_battle_end_dialogue_finished")
		if not _dialog_system.is_connected("dialogue_finished", _end_cb):
			_dialog_system.connect("dialogue_finished", _end_cb)
	var line: String = (_stage_data.defeat_line if did_win else _stage_data.fail_line) if _stage_data else ("Victory!" if did_win else "Defeated!")
	var frame: int = _stage_data.defeated_portrait_frame if (_stage_data and did_win) else 3
	_show_battle_dialogue(line, 0.0, frame)

func _on_battle_end_dialogue_finished() -> void:
	if not _pending_battle_end:
		return
	if _dialog_system:
		if _dialog_system.is_connected("dialogue_finished", _end_cb):
			_dialog_system.disconnect("dialogue_finished", _end_cb)
		_dialog_system.force_hide()
	backdrop.visible = true
	var did_win := _pending_battle_end_win
	_pending_battle_end = false
	_show_stage_summary(did_win)

func _show_stage_summary(player_won: bool) -> void:
	_summary_ready = true
	_summary_player_won = player_won
	center_container.visible = false
	if _is_endless:
		stage_summary_title.text = "ENDLESS ARENA OVER"
		stage_summary_text.text = "Waves Cleared: %d\nFinal Score: %d\nBest Score: %d\nAccuracy: %d/%d" % [
			_endless_wave - 1, _endless_score, SceneManager.run_stats.endless_high_score, _correct_answers, _correct_answers + _wrong_answers
		]
		stage_summary_continue_button.text = "RETURN TO MENU"
	else:
		stage_summary_title.text = "STAGE CLEAR" if player_won else "TRIAL FAILED"
		var total: int = _correct_answers + _wrong_answers
		var acc: int = 100 if total <= 0 else int(round((float(_correct_answers) / float(total)) * 100.0))
		var takeaway: String = _stage_data.takeaway if _stage_data else ""
		stage_summary_text.text = "[color=#f2c14e]Enemy:[/color] %s (%s)\n[color=#55d694]Answers:[/color] %d/%d (%d%% accuracy)\n[color=#52c7d9]Time Remaining:[/color] %02d:%02d\n\n%s" % [
			_current_enemy_name, _stage_type.to_upper(), _correct_answers, total, acc,
			floori(float(_battle_time_remaining_at_end) / 60.0), _battle_time_remaining_at_end % 60, takeaway
		]
		stage_summary_continue_button.text = "CONTINUE" if player_won else "RETRY"
	stage_summary_overlay.visible = true
	stage_summary_continue_button.grab_focus()

func _on_stage_summary_continue_pressed() -> void:
	if not _summary_ready:
		return
	stage_summary_overlay.visible = false
	_summary_ready = false
	if _is_endless:
		battle_finished.emit("endless", false, _endless_score)
		return
	battle_finished.emit(_stage_type, _summary_player_won, _player_hearts if _summary_player_won else 0)

func _on_back_pressed() -> void:
	battle_timer.stop()
	battle_cancelled.emit(_stage_type, _player_hearts, _enemy_hearts)

func _on_explanation_toggle_toggled(enabled: bool) -> void:
	GameConfig.enable_detailed_explanations = enabled
	GameConfig.save_settings()
	if _has_answer_result:
		_latest_explanation_text = _build_explanation_text(_last_answer_was_correct, _last_guess, _last_correct)
		explanation_text.text = _latest_explanation_text

func _on_explanation_pressed() -> void:
	if _latest_explanation_text.is_empty():
		return
	explanation_text.text = _latest_explanation_text
	explanation_overlay.visible = true
	if battle_timer and not battle_timer.is_stopped():
		battle_timer.paused = true

func _on_explanation_back_pressed() -> void:
	explanation_overlay.visible = false
	if battle_timer and battle_timer.paused and _freeze_timer <= 0.0:
		battle_timer.paused = false

func _on_battle_timer_timeout() -> void:
	if _pending_battle_end:
		return
	_player_hearts = maxi(0, _player_hearts - 1)
	AudioManager.play_sfx("player_hurt")
	_sync_heart_rows()
	if _player_hearts <= 0:
		_finish_battle(false)
	else:
		battle_cancelled.emit(_stage_type, _player_hearts, _enemy_hearts)

func _sync_heart_rows() -> void:
	_sync_heart_row(player_hearts_row, _player_hearts, _player_max_hearts)
	_sync_heart_row(enemy_hearts_row, _enemy_hearts, _enemy_max_hearts)

func _sync_heart_row(container: HBoxContainer, cur: int, max_h: int) -> void:
	if container == null:
		return
	for c in container.get_children():
		c.queue_free()
	for i in range(maxi(0, max_h)):
		var icon := TextureRect.new()
		icon.texture = HEART_FULL_TEXTURE if i < cur else HEART_EMPTY_TEXTURE
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(12, 12)
		container.add_child(icon)

func _sync_streak_and_oc() -> void:
	if streak_label:
		streak_label.text = "STREAK x%d | OC %d" % [_streak, SceneManager.overclock_charge]

func _sync_timer_label() -> void:
	if battle_timer_label == null:
		return
	if _freeze_timer > 0.0:
		battle_timer_label.text = "FROZEN %.0fs" % ceil(_freeze_timer)
		battle_timer_label.add_theme_color_override("font_color", Color(0.45, 0.72, 0.98, 1.0))
		return
	var rem: int = int(ceil(battle_time_limit_seconds))
	if battle_timer and not battle_timer.is_stopped():
		rem = maxi(0, int(ceil(battle_timer.time_left)))
	battle_timer_label.text = "TIME %02d:%02d" % [floori(float(rem) / 60.0), rem % 60]
	if rem <= 10 and rem > 0 and battle_timer and not battle_timer.is_stopped() and not battle_timer.paused:
		if rem != _last_tick_second:
			_last_tick_second = rem
			AudioManager.play_sfx("timer_tick", 0.02)
		battle_timer_label.add_theme_color_override("font_color", Color(0.95, 0.35, 0.40, 1.0))
	elif rem <= 20:
		battle_timer_label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.32, 1.0))
	else:
		battle_timer_label.add_theme_color_override("font_color", Color(0.93, 0.91, 0.85, 1.0))

func _build_explanation_text(is_correct: bool, guess: String, correct: String) -> String:
	var lines: Array[String] = []
	var detailed: bool = GameConfig.enable_detailed_explanations or is_correct
	lines.append("Your answer: %s   |   Correct: %s" % [guess, correct])
	var gantt: Array = _current_problem.get("gantt", [])
	if detailed and not gantt.is_empty():
		var parts: Array[String] = []
		for s in gantt:
			parts.append("%s[%d-%d]" % [String(s["label"]), int(s["start"]), int(s["end"])])
		lines.append("Gantt: " + "  ".join(parts))

	var procs: Array = _current_problem.get("processes", [])
	var wt: Dictionary = _current_problem.get("waiting_times", {})
	var tat: Dictionary = _current_problem.get("turnaround_times", {})
	var ct: Dictionary = _current_problem.get("completion_times", {})
	lines.append("")
	for p in procs:
		var pname: String = String(p["name"])
		lines.append("%s (AT=%d, BT=%d) -> CT=%d, TAT=%d, WT=%d" % [
			pname, int(p["arrival"]), int(p["burst"]),
			int(ct.get(pname, 0)), int(tat.get(pname, 0)), int(wt.get(pname, 0))
		])
	return "\n".join(lines)

func _metric_label(metric: String) -> String:
	match metric:
		"completion": return "Completion"
		"turnaround": return "Turnaround"
		_: return "Waiting"

func _init_dialogue_system() -> void:
	_ensure_dialog_system()

func _ensure_dialog_system() -> void:
	if _dialog_system and is_instance_valid(_dialog_system):
		return
	_dialog_system = get_tree().root.get_node_or_null("DialogSystem") as DialogSystemNode
	if _dialog_system == null:
		var packed := load("res://ui/dialog/dialog_system.tscn") as PackedScene
		if packed:
			_dialog_system = packed.instantiate() as DialogSystemNode
			_dialog_system.name = "DialogSystem"
			get_tree().root.add_child(_dialog_system)
			_dialog_system.force_hide()

func _show_battle_dialogue(text: String, duration: float = 0.0, portrait_frame: int = 3) -> void:
	_ensure_dialog_system()
	if _dialog_system:
		_dialog_system.show_dialogue(text, _current_enemy_name, null, duration, portrait_frame)
