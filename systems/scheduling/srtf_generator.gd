extends RefCounted

const Solver = preload("res://systems/scheduling/scheduler_solver.gd")

static func generate(difficulty_scale: float = 1.0, custom_rng: RandomNumberGenerator = null) -> Dictionary:
	var rng: RandomNumberGenerator = custom_rng
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()

	var process_count: int = 5 if difficulty_scale >= 1.25 else 4
	var processes: Array[Dictionary] = [
		{"name": "P1", "arrival": 0, "burst": rng.randi_range(6, 9)},
		{"name": "P2", "arrival": rng.randi_range(1, 2), "burst": rng.randi_range(2, 3)},
		{"name": "P3", "arrival": rng.randi_range(2, 4), "burst": rng.randi_range(1, 2)},
		{"name": "P4", "arrival": rng.randi_range(4, 6), "burst": rng.randi_range(3, 5)},
	]
	if process_count >= 5:
		processes.append({"name": "P5", "arrival": rng.randi_range(3, 6), "burst": rng.randi_range(2, 4)})

	var result: Dictionary = Solver.solve_srtf(processes)
	var blank_index: int = rng.randi_range(0, process_count - 1)
	var blank_name: String = String(result["processes"][blank_index]["name"])

	result["difficulty_tip"] = "SRTF: Preemptive SJF! If a new arrival has BT < current remaining, switch immediately."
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
