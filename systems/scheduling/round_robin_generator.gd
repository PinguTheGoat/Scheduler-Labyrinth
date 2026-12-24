extends RefCounted

const Solver = preload("res://systems/scheduling/scheduler_solver.gd")

static func generate(difficulty_scale: float = 1.0, custom_rng: RandomNumberGenerator = null) -> Dictionary:
	var rng: RandomNumberGenerator = custom_rng
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()

	var process_count: int = 5 if difficulty_scale >= 1.25 else rng.randi_range(4, 5)
	var quantum: int = 3 if (difficulty_scale >= 1.3 and rng.randf() > 0.5) else 2
	var processes: Array[Dictionary] = []
	for i in range(process_count):
		processes.append({
			"name": "P%d" % (i + 1),
			"arrival": rng.randi_range(0, 4),
			"burst": rng.randi_range(3, 8)
		})

	# Ensure at least one arrival at 0 and one multi-slice process.
	processes[0]["arrival"] = 0
	processes[0]["burst"] = maxi(int(processes[0]["burst"]), quantum * 2 + 1)

	var result: Dictionary = Solver.solve_round_robin(processes, quantum)
	var blank_name: String = _pick_multi_slice_process_name(result["gantt"], result["processes"], rng)
	var blank_index: int = 0
	for i in range(result["processes"].size()):
		if String(result["processes"][i]["name"]) == blank_name:
			blank_index = i
			break

	result["difficulty_tip"] = "Round Robin (Q=%d): New arrivals enter the queue BEFORE an expired slice requeues." % quantum
	result["blank_index"] = blank_index
	result["gantt_blank_index"] = _pick_non_idle_gantt_index(result["gantt"], rng)
	result["correct_answer"] = result["waiting_times"][blank_name]
	return result

static func _pick_multi_slice_process_name(gantt: Array, processes: Array, rng: RandomNumberGenerator) -> String:
	var slice_count: Dictionary = {}
	for slot in gantt:
		var lbl: String = String(slot.get("label", ""))
		if lbl == "" or lbl == "IDLE":
			continue
		slice_count[lbl] = int(slice_count.get(lbl, 0)) + 1

	var candidates: Array[String] = []
	for p in processes:
		var pname: String = String(p["name"])
		if int(slice_count.get(pname, 0)) >= 2:
			candidates.append(pname)
	if candidates.is_empty():
		return String(processes[rng.randi_range(0, processes.size() - 1)]["name"])
	return candidates[rng.randi_range(0, candidates.size() - 1)]

static func _pick_non_idle_gantt_index(gantt: Array, rng: RandomNumberGenerator) -> int:
	var indices: Array[int] = []
	for i in range(gantt.size()):
		if String(gantt[i]["label"]) != "IDLE":
			indices.append(i)
	if indices.is_empty():
		return 0
	return indices[rng.randi_range(0, indices.size() - 1)]
