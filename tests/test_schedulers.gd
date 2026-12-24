extends RefCounted

const FCFSGen = preload("res://systems/scheduling/fcfs_generator.gd")
const SJFGen = preload("res://systems/scheduling/sjf_generator.gd")
const PriorityGen = preload("res://systems/scheduling/priority_generator.gd")
const SRTFGen = preload("res://systems/scheduling/srtf_generator.gd")
const RRGen = preload("res://systems/scheduling/round_robin_generator.gd")

static func run(runner: SceneTree) -> void:
	var gens := {
		"fcfs": FCFSGen,
		"sjf": SJFGen,
		"priority": PriorityGen,
		"srtf": SRTFGen,
		"round_robin": RRGen
	}

	var rng := RandomNumberGenerator.new()
	rng.seed = 20260501

	for algo_key in gens.keys():
		var gen = gens[algo_key]
		for i in range(100):
			var scale: float = 1.0 if i < 50 else 1.35
			var prob: Dictionary = gen.generate(scale, rng)
			_verify_common_invariants(runner, algo_key, i, prob)
			if algo_key == "round_robin":
				_verify_rr_invariants(runner, i, prob)

static func _verify_common_invariants(runner: SceneTree, algo: String, idx: int, prob: Dictionary) -> void:
	var prefix := "%s#%d" % [algo, idx]
	runner.call("assert_true", not prob.is_empty(), prefix + " non-empty")

	var procs: Array = prob.get("processes", [])
	var gantt: Array = prob.get("gantt", [])
	var ct: Dictionary = prob.get("completion_times", {})
	var tat: Dictionary = prob.get("turnaround_times", {})
	var wt: Dictionary = prob.get("waiting_times", {})

	runner.call("assert_true", not procs.is_empty(), prefix + " has processes")
	runner.call("assert_true", not gantt.is_empty(), prefix + " has gantt")

	var arrival_map: Dictionary = {}
	var burst_map: Dictionary = {}
	var run_sum: Dictionary = {}
	for p in procs:
		var pname := String(p["name"])
		arrival_map[pname] = int(p["arrival"])
		burst_map[pname] = int(p["burst"])
		run_sum[pname] = 0

	var prev_end: int = 0
	for slot in gantt:
		var lbl := String(slot["label"])
		var s := int(slot["start"])
		var e := int(slot["end"])
		runner.call("assert_true", e > s, prefix + " slot end > start")
		runner.call("assert_eq", s, prev_end, prefix + " contiguous gantt")
		prev_end = e
		if lbl != "IDLE":
			runner.call("assert_true", s >= int(arrival_map[lbl]), prefix + " no run before arrival (%s)" % lbl)
			run_sum[lbl] = int(run_sum[lbl]) + (e - s)

	for pname in burst_map.keys():
		runner.call("assert_eq", int(run_sum[pname]), int(burst_map[pname]), prefix + " total run == burst (%s)" % pname)
		var c_val := int(ct[pname])
		var tat_val := int(tat[pname])
		var wt_val := int(wt[pname])
		runner.call("assert_eq", tat_val, c_val - int(arrival_map[pname]), prefix + " TAT == CT - AT (%s)" % pname)
		runner.call("assert_eq", wt_val, tat_val - int(burst_map[pname]), prefix + " WT == TAT - BT (%s)" % pname)
		runner.call("assert_true", wt_val >= 0, prefix + " WT >= 0 (%s)" % pname)

static func _verify_rr_invariants(runner: SceneTree, idx: int, prob: Dictionary) -> void:
	var q: int = int(prob.get("quantum", 2))
	for slot in prob.get("gantt", []):
		if String(slot["label"]) != "IDLE":
			var dur: int = int(slot["end"]) - int(slot["start"])
			runner.call("assert_true", dur <= q, "rr#%d slice <= quantum (%d <= %d)" % [idx, dur, q])
