extends Control

const Solver = preload("res://systems/scheduling/scheduler_solver.gd")

@onready var tab_bar: TabBar = %TabBar
@onready var title_label: Label = %EntryTitle
@onready var body_label: RichTextLabel = %EntryBody
@onready var gantt_preview: Control = %GanttPreview
@onready var close_btn: Button = %CloseBtn

const ENTRIES: Array[Dictionary] = [
	{
		"tab": "FCFS",
		"title": "First-Come, First-Served (Non-Preemptive)",
		"algo": "fcfs",
		"body": "[color=#f2c14e]Rule:[/color] Processes run strictly in Arrival Time order (tie-break by ID).\n[color=#52c7d9]Pros:[/color] Simple, fair queue, zero starvation.\n[color=#e85d6c]Pitfall — Convoy Effect:[/color] A long CPU-bound task arriving first delays all short tasks behind it."
	},
	{
		"tab": "SJF",
		"title": "Shortest Job First (Non-Preemptive)",
		"algo": "sjf",
		"body": "[color=#f2c14e]Rule:[/color] Among processes already arrived (AT <= t), dispatch the smallest Burst Time.\n[color=#52c7d9]Pros:[/color] Provably minimizes average waiting time for non-preemptive schedules.\n[color=#e85d6c]Pitfall:[/color] Long jobs can starve if short jobs keep arriving."
	},
	{
		"tab": "Priority",
		"title": "Priority Scheduling (Non-Preemptive)",
		"algo": "priority",
		"body": "[color=#f2c14e]Rule:[/color] Among arrived processes, lowest PR number = highest priority (PR 1 > PR 2 > PR 3).\n[color=#52c7d9]Pros:[/color] Critical OS/real-time tasks run ahead of background work.\n[color=#e85d6c]Pitfall — Starvation:[/color] Low-priority tasks may wait forever without aging."
	},
	{
		"tab": "SRTF",
		"title": "Shortest Remaining Time First (Preemptive SJF)",
		"algo": "srtf",
		"body": "[color=#f2c14e]Rule:[/color] If a newly arrived process has BT strictly less than the running task's remaining time, preempt immediately!\n[color=#52c7d9]Pros:[/color] Optimal average waiting time across all schedules.\n[color=#e85d6c]Pitfall:[/color] Higher context-switch overhead than SJF."
	},
	{
		"tab": "Round Robin",
		"title": "Round Robin (Preemptive, Time Quantum Q=2)",
		"algo": "round_robin",
		"body": "[color=#f2c14e]Rule:[/color] Each ready task runs up to Q units. New arrivals at time t enter the queue BEFORE an expired task requeues.\n[color=#52c7d9]Pros:[/color] Responsive and starvation-free; powers modern time-sharing OSes.\n[color=#e85d6c]Pitfall:[/color] Too small Q causes excessive context switches."
	},
	{
		"tab": "Formulas",
		"title": "Core CPU Scheduling Formulas",
		"algo": "formulas",
		"body": "[color=#f2c14e]Arrival Time (AT):[/color] When the process enters the ready queue.\n[color=#f2c14e]Burst Time (BT):[/color] Total CPU time the process needs.\n[color=#55d694]Completion Time (CT):[/color] Time when the process finishes on the Gantt chart.\n[color=#52c7d9]Turnaround Time (TAT):[/color] CT - AT\n[color=#f2c14e]Waiting Time (WT):[/color] TAT - BT  (equivalently CT - AT - BT)"
	},
	{
		"tab": "Mystery Eggs",
		"title": "Hidden Mystery Eggs (Relics of the Labyrinth)",
		"algo": "eggs",
		"body": ""
	}
]

func _ready() -> void:
	for entry in ENTRIES:
		tab_bar.add_tab(String(entry["tab"]))
	tab_bar.tab_changed.connect(_on_tab_changed)
	close_btn.pressed.connect(_on_close_pressed)
	_show_entry(0)
	close_btn.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_on_close_pressed()
		get_viewport().set_input_as_handled()

func _on_tab_changed(idx: int) -> void:
	AudioManager.play_ui("ui_hover")
	_show_entry(idx)

func _show_entry(idx: int) -> void:
	var entry: Dictionary = ENTRIES[clampi(idx, 0, ENTRIES.size() - 1)]
	title_label.text = String(entry["title"])
	if String(entry["algo"]) == "eggs":
		var lines: Array[String] = []
		for eid in SceneManager.EGG_IDS:
			var ed := SceneManager.get_egg_data(eid)
			if ed == null:
				continue
			if SceneManager.is_egg_found(eid):
				lines.append("[color=#55d694][FOUND] %s[/color] — [color=#f2c14e]%s[/color]" % [ed.display_name, ed.buff_summary])
			else:
				lines.append("[color=#8f9bb3][???] Hidden Relic[/color] — %s" % ed.room_hint)
		body_label.text = "\n".join(lines)
		if gantt_preview:
			gantt_preview.visible = false
		return

	if gantt_preview:
		gantt_preview.visible = true
	body_label.text = String(entry["body"])

	var sample: Array[Dictionary] = [
		{"name": "P1", "arrival": 0, "burst": 6, "priority": 3},
		{"name": "P2", "arrival": 1, "burst": 2, "priority": 1},
		{"name": "P3", "arrival": 2, "burst": 3, "priority": 2}
	]
	var res: Dictionary = {}
	match String(entry["algo"]):
		"fcfs":
			res = Solver.solve_fcfs(sample)
		"sjf":
			res = Solver.solve_sjf(sample)
		"priority":
			res = Solver.solve_priority(sample)
		"srtf":
			res = Solver.solve_srtf(sample)
		"round_robin", "formulas":
			res = Solver.solve_round_robin(sample, 2)

	if gantt_preview and not res.is_empty():
		gantt_preview.call("set_chart", res["gantt"], -1)
		gantt_preview.call("reveal_blank")

func _on_close_pressed() -> void:
	AudioManager.play_ui("ui_click")
	queue_free()
