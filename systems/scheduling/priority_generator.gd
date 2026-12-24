extends RefCounted

const Solver = preload("res://systems/scheduling/scheduler_solver.gd")

static func generate(difficulty_scale: float = 1.0, custom_rng: RandomNumberGenerator = null) -> Dictionary:
	var rng: RandomNumberGenerator = custom_rng
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()

	var process_count: int = 5 if difficulty_scale >= 1.25 else rng.randi_range(4, 5)
	var processes: Array[Dictionary] = []
	for i in range(process_count):
		processes.append({
			"name": "P%d" % (i + 1),
			"arrival": rng.randi_range(0, 5),
			"burst": rng.randi_range(2, 7),
			"priority": rng.randi_range(1, 6)
		})

	# Force an arrival tie with distinct priorities.
	processes[0]["arrival"] = 0
	processes[1]["arrival"] = 0
	if int(processes[0]["priority"]) == int(processes[1]["priority"]):
		processes[1]["priority"] = clampi(int(processes[0]["priority"]) + 1, 1, 6)

	var result: Dictionary = Solver.solve_priority(processes)
	var blank_index: int = rng.randi_range(0, process_count - 1)
	var blank_name: String = String(result["processes"][blank_index]["name"])

	result["difficulty_tip"] = "Priority: Lower PR number = higher priority among arrived tasks."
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
