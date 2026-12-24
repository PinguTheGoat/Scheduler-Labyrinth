extends Control

@onready var report_panel: PanelContainer = %ReportPanel
@onready var grade_label: Label = %GradeLabel
@onready var stats_label: RichTextLabel = %StatsLabel
@onready var continue_btn: Button = %ReportContinueBtn
@onready var credits_text: RichTextLabel = %CreditsText
@onready var hint_label: Label = %HintLabel

@export var scroll_speed: float = 26.0
@export var auto_return_delay: float = 5.0

var _showing_report: bool = true
var _finished_roll: bool = false
var _finish_timer: float = 0.0

func _ready() -> void:
	SceneManager._set_gameplay_ui_visible(false)
	SceneManager.quest_menu_visible = false
	AudioManager.play_bgm("victory")

	_populate_report_card()
	credits_text.visible = false
	hint_label.visible = false
	report_panel.visible = true
	continue_btn.pressed.connect(_start_credits)
	continue_btn.grab_focus()

func _populate_report_card() -> void:
	var st: RunStats = SceneManager.run_stats
	var grade: String = st.compute_grade()
	grade_label.text = "RANK: %s" % grade

	var mins := floori(st.run_elapsed_seconds / 60.0)
	var secs := int(st.run_elapsed_seconds) % 60
	var lines: Array[String] = [
		"[color=#55d694]Accuracy:[/color] %d%% (%d/%d)" % [st.get_accuracy_percent(), st.correct_answers, st.correct_answers + st.wrong_answers],
		"[color=#f2c14e]Best Streak:[/color] %d   |   [color=#52c7d9]Shards:[/color] %d/%d   |   [color=#e09ef8]Eggs:[/color] %d/%d" % [st.best_streak, st.shards_collected.size(), SceneManager.TOTAL_SHARDS_IN_WORLD, st.eggs_found.size(), SceneManager.TOTAL_EGGS_IN_WORLD],
		"[color=#ede8da]Clear Time:[/color] %02d:%02d   |   [color=#e85d6c]Kernel Panics:[/color] %d" % [mins, secs, st.deaths],
		"",
		"[color=#f2c14e]Algorithm Mastery:[/color]"
	]
	if st.eggs_found.size() >= SceneManager.TOTAL_EGGS_IN_WORLD:
		lines.insert(3, "[color=#f2c14e]SECRET TITLE: SEEKER OF HIDDEN KERNELS[/color]")
	for sid in SceneManager.STAGE_ORDER:
		var lbl: String = String(SceneManager.STAGE_LABELS.get(sid, sid))
		var tot: int = int(st.per_algo_total.get(sid, 0))
		var acc: int = st.get_algo_accuracy(sid)
		lines.append("  %-12s %s" % [lbl + ":", "%d%% (%d qs)" % [acc, tot] if tot > 0 else "Cleared"])
	stats_label.text = "\n".join(lines)

func _start_credits() -> void:
	AudioManager.play_ui("ui_click")
	_showing_report = false
	report_panel.visible = false
	credits_text.text = _build_credits_text()
	credits_text.position.y = size.y + 18.0
	credits_text.visible = true

func _process(delta: float) -> void:
	if _showing_report:
		return
	if _finished_roll:
		_finish_timer += delta
		if _finish_timer >= auto_return_delay:
			_return_to_main_menu()
		return

	credits_text.position.y -= scroll_speed * delta
	var content_height: float = maxf(float(credits_text.get_content_height()), credits_text.size.y)
	if credits_text.position.y + content_height < -30.0:
		_finished_roll = true
		hint_label.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if _showing_report:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
			_return_to_main_menu()
			get_viewport().set_input_as_handled()

func _return_to_main_menu() -> void:
	SceneManager.return_to_main_menu()

func _build_credits_text() -> String:
	var lines: Array[String] = [
		"[center][font_size=22][color=#f2c14e][b]Scheduler's Labyrinth[/b][/color][/font_size][/center]",
		"[center][font_size=12][color=#52c7d9]A Journey Through OS CPU Scheduling[/color][/font_size][/center]",
		"",
		"[center][font_size=15][b]The Final Reward[/b][/font_size][/center]",
		"[center][font_size=12]You earned the Kernel Master's Friendship Badge.[/font_size][/center]",
		"",
		"[center][font_size=15][b]Created By[/b][/font_size][/center]",
		"[center][font_size=12]Developed by Lebron Catubao[/font_size][/center]",
		"[center][font_size=12]Documented by Group 3[/font_size][/center]",
		"",
		"[center][font_size=15][b]Sprite Credits[/b][/font_size][/center]",
		"[center][font_size=11]Michael Games  |  Cethiel  |  CreativeKind[/font_size][/center]",
		"[center][font_size=11]CharmedWheat  |  rvros[/font_size][/center]",
		"",
		"[center][font_size=16][color=#f2c14e][b]Thanks for Playing![/b][/color][/font_size][/center]"
	]
	return "\n".join(lines)
