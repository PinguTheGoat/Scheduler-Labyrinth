extends RefCounted

const Solver = preload("res://systems/scheduling/scheduler_solver.gd")

static func generate(difficulty_scale: float = 1.0, custom_rng: RandomNumberGenerator = null) -> Dictionary:
	var rng: RandomNumberGenerator = custom_rng
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()

	var process_count: int = 5 if difficulty_scale >= 1.25 else 4
	var processes: Array[Dictionary] = []
	for i in range(process_count):
		processes.append({
			"name": "P%d" % (i + 1),
			"arrival": rng.randi_range(0, 4),
			"burst": rng.randi_range(1, 7)
		})

	# Force at least two processes at t=0 with distinct bursts so SJF choice is visible.
	processes[0]["arrival"] = 0
	processes[1]["arrival"] = 0
	if int(processes[0]["burst"]) == int(processes[1]["burst"]):
		processes[1]["burst"] = int(processes[0]["burst"]) + 2

	var result: Dictionary = Solver.solve_sjf(processes)
	var blank_index: int = rng.randi_range(0, process_count - 1)
	var blank_name: String = String(result["processes"][blank_index]["name"])

	result["difficulty_tip"] = "SJF: Pick the ready process (AT <= current time) with the smallest Burst Time."
	result["blank_index"] = blank_index
	result["gantt_blank_index"] = _pick_non_idle_gantt_index(result["gantt"], rng)
	result["correct_answer"] = result["waiting_times"][blank_name]
	return result

static func _pick_non_idle_gantt_index(gantt: Array, rng: RandomNumberGenerator) -> int:
	var indices: Array[int] = []
	for i in range(gantt.size()):
		if String(gantt[i]["label"]) != "IDLE":
			indices.append(i)
	if indices.is_empty():
		return 0
	return indices[rng.randi_range(0, indices.size() - 1)]
