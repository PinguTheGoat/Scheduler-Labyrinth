class_name SchedulerSolver
extends RefCounted

static func solve_fcfs(input_processes: Array[Dictionary]) -> Dictionary:
	var procs: Array[Dictionary] = _clone_processes(input_processes)
	procs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["arrival"]) == int(b["arrival"]):
			return String(a["name"]) < String(b["name"])
		return int(a["arrival"]) < int(b["arrival"])
	)

	var gantt: Array[Dictionary] = []
	var completion: Dictionary = {}
	var turnaround: Dictionary = {}
	var waiting: Dictionary = {}
	var current_time: int = 0

	for p in procs:
		var at: int = int(p["arrival"])
		var bt: int = int(p["burst"])
		var pname: String = String(p["name"])
		if current_time < at:
			gantt.append({"label": "IDLE", "start": current_time, "end": at})
			current_time = at
		var start: int = current_time
		var end: int = current_time + bt
		gantt.append({"label": pname, "start": start, "end": end})
		completion[pname] = end
		turnaround[pname] = end - at
		waiting[pname] = start - at
		current_time = end

	return _finalize_result("FCFS", procs, gantt, completion, turnaround, waiting, 0)

static func solve_sjf(input_processes: Array[Dictionary]) -> Dictionary:
	var procs: Array[Dictionary] = _clone_processes(input_processes)
	var remaining: Array[Dictionary] = procs.duplicate(true)
	var gantt: Array[Dictionary] = []
	var completion: Dictionary = {}
	var turnaround: Dictionary = {}
	var waiting: Dictionary = {}
	var current_time: int = 0

	while not remaining.is_empty():
		var available: Array[Dictionary] = []
		for p in remaining:
			if int(p["arrival"]) <= current_time:
				available.append(p)

		if available.is_empty():
			var next_at: int = _min_arrival(remaining)
			if current_time < next_at:
				gantt.append({"label": "IDLE", "start": current_time, "end": next_at})
				current_time = next_at
			continue

		available.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a["burst"]) == int(b["burst"]):
				if int(a["arrival"]) == int(b["arrival"]):
					return String(a["name"]) < String(b["name"])
				return int(a["arrival"]) < int(b["arrival"])
			return int(a["burst"]) < int(b["burst"])
		)

		var chosen: Dictionary = available[0]
		remaining.erase(chosen)
		var pname: String = String(chosen["name"])
		var at: int = int(chosen["arrival"])
		var bt: int = int(chosen["burst"])
		var start: int = current_time
		var end: int = current_time + bt
		gantt.append({"label": pname, "start": start, "end": end})
		completion[pname] = end
		turnaround[pname] = end - at
		waiting[pname] = start - at
		current_time = end

	procs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a["name"]) < String(b["name"])
	)
	return _finalize_result("SJF (Non-preemptive)", procs, gantt, completion, turnaround, waiting, 0)

static func solve_priority(input_processes: Array[Dictionary]) -> Dictionary:
	var procs: Array[Dictionary] = _clone_processes(input_processes)
	var remaining: Array[Dictionary] = procs.duplicate(true)
	var gantt: Array[Dictionary] = []
	var completion: Dictionary = {}
	var turnaround: Dictionary = {}
	var waiting: Dictionary = {}
	var current_time: int = 0

	while not remaining.is_empty():
		var available: Array[Dictionary] = []
		for p in remaining:
			if int(p["arrival"]) <= current_time:
				available.append(p)

		if available.is_empty():
			var next_at: int = _min_arrival(remaining)
			if current_time < next_at:
				gantt.append({"label": "IDLE", "start": current_time, "end": next_at})
				current_time = next_at
			continue

		available.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var pa: int = int(a.get("priority", 1))
			var pb: int = int(b.get("priority", 1))
			if pa == pb:
				if int(a["arrival"]) == int(b["arrival"]):
					return String(a["name"]) < String(b["name"])
				return int(a["arrival"]) < int(b["arrival"])
			return pa < pb
		)

		var chosen: Dictionary = available[0]
		remaining.erase(chosen)
		var pname: String = String(chosen["name"])
		var at: int = int(chosen["arrival"])
		var bt: int = int(chosen["burst"])
		var start: int = current_time
		var end: int = current_time + bt
		gantt.append({"label": pname, "start": start, "end": end})
		completion[pname] = end
		turnaround[pname] = end - at
		waiting[pname] = start - at
		current_time = end

	procs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a["name"]) < String(b["name"])
	)
	return _finalize_result("Priority (Non-preemptive)", procs, gantt, completion, turnaround, waiting, 0)

static func solve_srtf(input_processes: Array[Dictionary]) -> Dictionary:
	var procs: Array[Dictionary] = _clone_processes(input_processes)
	var rem_time: Dictionary = {}
	for p in procs:
		rem_time[String(p["name"])] = int(p["burst"])

	var gantt: Array[Dictionary] = []
	var completion: Dictionary = {}
	var completed: int = 0
	var n: int = procs.size()
	var current_time: int = 0
	var safety: int = 0

	while completed < n and safety < 2000:
		safety += 1
		var available: Array[Dictionary] = []
		for p in procs:
			var pname: String = String(p["name"])
			if int(p["arrival"]) <= current_time and int(rem_time[pname]) > 0:
				available.append(p)

		if available.is_empty():
			var next_at: int = 999999
			for p in procs:
				var pname: String = String(p["name"])
				if int(rem_time[pname]) > 0:
					next_at = mini(next_at, int(p["arrival"]))
			if current_time < next_at:
				_append_gantt_slice(gantt, "IDLE", current_time, next_at)
				current_time = next_at
			continue

		available.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var ra: int = int(rem_time[String(a["name"])])
			var rb: int = int(rem_time[String(b["name"])])
			if ra == rb:
				if int(a["arrival"]) == int(b["arrival"]):
					return String(a["name"]) < String(b["name"])
				return int(a["arrival"]) < int(b["arrival"])
			return ra < rb
		)

		var chosen: Dictionary = available[0]
		var cname: String = String(chosen["name"])
		_append_gantt_slice(gantt, cname, current_time, current_time + 1)
		current_time += 1
		rem_time[cname] = int(rem_time[cname]) - 1
		if int(rem_time[cname]) == 0:
			completion[cname] = current_time
			completed += 1

	var turnaround: Dictionary = {}
	var waiting: Dictionary = {}
	for p in procs:
		var pname: String = String(p["name"])
		var ct: int = int(completion.get(pname, 0))
		var tat: int = ct - int(p["arrival"])
		var wt: int = tat - int(p["burst"])
		turnaround[pname] = tat
		waiting[pname] = wt

	procs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a["name"]) < String(b["name"])
	)
	return _finalize_result("SRTF (Preemptive SJF)", procs, gantt, completion, turnaround, waiting, 0)

static func solve_round_robin(input_processes: Array[Dictionary], quantum: int = 2) -> Dictionary:
	var q: int = maxi(1, quantum)
	var procs: Array[Dictionary] = _clone_processes(input_processes)
	procs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["arrival"]) == int(b["arrival"]):
			return String(a["name"]) < String(b["name"])
		return int(a["arrival"]) < int(b["arrival"])
	)

	var remaining: Dictionary = {}
	var completion: Dictionary = {}
	for p in procs:
		remaining[String(p["name"])] = int(p["burst"])

	var queue: Array[String] = []
	var gantt: Array[Dictionary] = []
	var current_time: int = 0
	var next_index: int = 0
	var completed: int = 0
	var n: int = procs.size()

	while completed < n:
		while next_index < n and int(procs[next_index]["arrival"]) <= current_time:
			queue.append(String(procs[next_index]["name"]))
			next_index += 1

		if queue.is_empty():
			if next_index >= n:
				break
			var next_at: int = int(procs[next_index]["arrival"])
			if current_time < next_at:
				_append_gantt_slice(gantt, "IDLE", current_time, next_at)
				current_time = next_at
			continue

		var pname: String = queue.pop_front()
		var rem: int = int(remaining[pname])
		var run_time: int = mini(q, rem)
		var start: int = current_time
		var end: int = current_time + run_time
		gantt.append({"label": pname, "start": start, "end": end})
		current_time = end
		remaining[pname] = rem - run_time

		while next_index < n and int(procs[next_index]["arrival"]) <= current_time:
			queue.append(String(procs[next_index]["name"]))
			next_index += 1

		if int(remaining[pname]) > 0:
			queue.append(pname)
		else:
			completion[pname] = current_time
			completed += 1

	var turnaround: Dictionary = {}
	var waiting: Dictionary = {}
	for p in procs:
		var pname: String = String(p["name"])
		var ct: int = int(completion.get(pname, 0))
		var tat: int = ct - int(p["arrival"])
		var wt: int = tat - int(p["burst"])
		turnaround[pname] = tat
		waiting[pname] = wt

	procs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a["name"]) < String(b["name"])
	)
	return _finalize_result("Round Robin", procs, gantt, completion, turnaround, waiting, q)

static func _clone_processes(input_processes: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p in input_processes:
		out.append(p.duplicate(true))
	return out

static func _min_arrival(procs: Array[Dictionary]) -> int:
	var best: int = int(procs[0]["arrival"])
	for p in procs:
		best = mini(best, int(p["arrival"]))
	return best

static func _append_gantt_slice(gantt: Array[Dictionary], label: String, start: int, end: int) -> void:
	if not gantt.is_empty():
		var last: Dictionary = gantt[gantt.size() - 1]
		if String(last["label"]) == label and int(last["end"]) == start:
			last["end"] = end
			return
	gantt.append({"label": label, "start": start, "end": end})

static func _finalize_result(
	algo_name: String,
	procs: Array[Dictionary],
	gantt: Array[Dictionary],
	completion: Dictionary,
	turnaround: Dictionary,
	waiting: Dictionary,
	quantum: int
) -> Dictionary:
	var total_wt: float = 0.0
	var total_tat: float = 0.0
	for p in procs:
		var pname: String = String(p["name"])
		total_wt += float(waiting.get(pname, 0))
		total_tat += float(turnaround.get(pname, 0))
	var count: int = maxi(1, procs.size())

	var dispatch_order: Array[String] = []
	var switches: int = 0
	var prev_proc: String = ""
	for slot in gantt:
		var lbl: String = String(slot["label"])
		if lbl == "IDLE":
			continue
		dispatch_order.append(lbl)
		if prev_proc != "" and prev_proc != lbl:
			switches += 1
		prev_proc = lbl

	var first_proc: String = dispatch_order[0] if not dispatch_order.is_empty() else "P1"

	return {
		"algorithm": algo_name,
		"processes": procs,
		"gantt": gantt,
		"quantum": quantum,
		"completion_times": completion,
		"turnaround_times": turnaround,
		"waiting_times": waiting,
		"avg_waiting": snappedf(total_wt / float(count), 0.01),
		"avg_turnaround": snappedf(total_tat / float(count), 0.01),
		"context_switches": switches,
		"dispatch_order": dispatch_order,
		"first_process": first_proc
	}
