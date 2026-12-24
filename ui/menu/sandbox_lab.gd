extends Control

const Solver = preload("res://systems/scheduling/scheduler_solver.gd")
const MAIN_MENU_SCENE: String = "res://ui/menu/main_menu.tscn"

@onready var algo_btn: Button = %AlgoBtn
@onready var quantum_btn: Button = %QuantumBtn
@onready var random_btn: Button = %RandomBtn
@onready var add_btn: Button = %AddBtn
@onready var remove_btn: Button = %RemoveBtn
@onready var back_btn: Button = %BackBtn
@onready var process_rows: VBoxContainer = %ProcessRows
@onready var gantt_chart: Control = %SandboxGantt
@onready var metrics_label: Label = %MetricsLabel

const ALGOS: Array[String] = ["FCFS", "SJF", "Priority", "SRTF", "Round Robin"]

var _algo_idx: int = 0
var _quantum: int = 2
var _processes: Array[Dictionary] = [
	{"name": "P1", "arrival": 0, "burst": 5, "priority": 2},
	{"name": "P2", "arrival": 1, "burst": 3, "priority": 1},
	{"name": "P3", "arrival": 2, "burst": 4, "priority": 3}
]

func _ready() -> void:
	algo_btn.pressed.connect(_on_algo_pressed)
	quantum_btn.pressed.connect(_on_quantum_pressed)
	random_btn.pressed.connect(_on_random_pressed)
	add_btn.pressed.connect(_on_add_pressed)
	remove_btn.pressed.connect(_on_remove_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	_recompute()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_on_back_pressed()
		get_viewport().set_input_as_handled()

func _on_algo_pressed() -> void:
	AudioManager.play_ui("ui_click")
	_algo_idx = (_algo_idx + 1) % ALGOS.size()
	_recompute()

func _on_quantum_pressed() -> void:
	AudioManager.play_ui("ui_click")
	_quantum = (_quantum % 5) + 1
	_recompute()

func _on_random_pressed() -> void:
	AudioManager.play_ui("ui_click")
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for p in _processes:
		p["arrival"] = rng.randi_range(0, 5)
		p["burst"] = rng.randi_range(1, 8)
		p["priority"] = rng.randi_range(1, 6)
	_recompute()

func _on_add_pressed() -> void:
	if _processes.size() >= 5:
		return
	AudioManager.play_ui("ui_click")
	_processes.append({"name": "P%d" % (_processes.size() + 1), "arrival": 1, "burst": 3, "priority": 2})
	_recompute()

func _on_remove_pressed() -> void:
	if _processes.size() <= 2:
		return
	AudioManager.play_ui("ui_click")
	_processes.pop_back()
	_recompute()

func _on_back_pressed() -> void:
	AudioManager.play_ui("ui_click")
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _recompute() -> void:
	var algo_name: String = ALGOS[_algo_idx]
	algo_btn.text = "ALGO: %s" % algo_name
	quantum_btn.visible = algo_name == "Round Robin"
	quantum_btn.text = "Q=%d" % _quantum
	add_btn.disabled = _processes.size() >= 5
	remove_btn.disabled = _processes.size() <= 2

	var res: Dictionary = {}
	match algo_name:
		"FCFS":
			res = Solver.solve_fcfs(_processes)
		"SJF":
			res = Solver.solve_sjf(_processes)
		"Priority":
			res = Solver.solve_priority(_processes)
		"SRTF":
			res = Solver.solve_srtf(_processes)
		"Round Robin":
			res = Solver.solve_round_robin(_processes, _quantum)

	_rebuild_table(res)
	if gantt_chart:
		gantt_chart.call("set_chart", res["gantt"], -1)
		gantt_chart.call("reveal_blank")

	metrics_label.text = "AVG WT: %.2f   |   AVG TAT: %.2f   |   CONTEXT SWITCHES: %d" % [
		float(res.get("avg_waiting", 0.0)),
		float(res.get("avg_turnaround", 0.0)),
		int(res.get("context_switches", 0))
	]

func _rebuild_table(res: Dictionary) -> void:
	for c in process_rows.get_children():
		c.queue_free()

	var ct_map: Dictionary = res.get("completion_times", {})
	var tat_map: Dictionary = res.get("turnaround_times", {})
	var wt_map: Dictionary = res.get("waiting_times", {})

	for i in range(_processes.size()):
		var p: Dictionary = _processes[i]
		var pname: String = String(p["name"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		process_rows.add_child(row)

		var name_lbl := Label.new()
		name_lbl.custom_minimum_size = Vector2(26, 0)
		name_lbl.text = pname
		name_lbl.add_theme_color_override("font_color", Color(0.95, 0.76, 0.31, 1))
		row.add_child(name_lbl)

		row.add_child(_make_stepper("AT", i, "arrival", 0, 12))
		row.add_child(_make_stepper("BT", i, "burst", 1, 12))
		row.add_child(_make_stepper("PR", i, "priority", 1, 9))

		var out_lbl := Label.new()
		out_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		out_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		out_lbl.add_theme_font_size_override("font_size", 11)
		out_lbl.text = "CT:%s  TAT:%s  WT:%s" % [
			str(ct_map.get(pname, 0)),
			str(tat_map.get(pname, 0)),
			str(wt_map.get(pname, 0))
		]
		row.add_child(out_lbl)

func _make_stepper(prefix: String, idx: int, field: String, min_v: int, max_v: int) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 1)

	var minus := Button.new()
	minus.text = "-"
	minus.custom_minimum_size = Vector2(14, 16)
	minus.add_theme_font_size_override("font_size", 10)
	minus.pressed.connect(func() -> void:
		_processes[idx][field] = maxi(min_v, int(_processes[idx][field]) - 1)
		_recompute()
	)

	var val := Label.new()
	val.custom_minimum_size = Vector2(36, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.add_theme_font_size_override("font_size", 11)
	val.text = "%s:%d" % [prefix, int(_processes[idx][field])]

	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(14, 16)
	plus.add_theme_font_size_override("font_size", 10)
	plus.pressed.connect(func() -> void:
		_processes[idx][field] = mini(max_v, int(_processes[idx][field]) + 1)
		_recompute()
	)

	box.add_child(minus)
	box.add_child(val)
	box.add_child(plus)
	return box
