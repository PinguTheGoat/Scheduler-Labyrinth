class_name RunStats
extends Resource

@export var correct_answers: int = 0
@export var wrong_answers: int = 0
@export var best_streak: int = 0
@export var current_streak: int = 0
@export var deaths: int = 0
@export var shards_collected: Array[String] = []
@export var eggs_found: Array[String] = []
@export var stages_cleared: Array[String] = []
@export var endless_high_score: int = 0
@export var endless_best_streak: int = 0
@export var per_algo_correct: Dictionary = {}
@export var per_algo_total: Dictionary = {}
@export var run_elapsed_seconds: float = 0.0

func record_answer(algo_id: String, is_correct: bool) -> void:
	per_algo_total[algo_id] = int(per_algo_total.get(algo_id, 0)) + 1
	if is_correct:
		correct_answers += 1
		current_streak += 1
		best_streak = maxi(best_streak, current_streak)
		per_algo_correct[algo_id] = int(per_algo_correct.get(algo_id, 0)) + 1
	else:
		wrong_answers += 1
		current_streak = 0

func get_accuracy_percent() -> int:
	var total := correct_answers + wrong_answers
	if total <= 0:
		return 100
	return int(round((float(correct_answers) / float(total)) * 100.0))

func get_algo_accuracy(algo_id: String) -> int:
	var total := int(per_algo_total.get(algo_id, 0))
	if total <= 0:
		return 0
	var ok := int(per_algo_correct.get(algo_id, 0))
	return int(round((float(ok) / float(total)) * 100.0))

func compute_grade() -> String:
	var acc := get_accuracy_percent()
	if acc >= 90 and deaths == 0:
		return "S"
	if acc >= 80 and deaths <= 1:
		return "A"
	if acc >= 65:
		return "B"
	return "C"

func reset_campaign() -> void:
	correct_answers = 0
	wrong_answers = 0
	best_streak = 0
	current_streak = 0
	deaths = 0
	shards_collected.clear()
	eggs_found.clear()
	stages_cleared.clear()
	per_algo_correct.clear()
	per_algo_total.clear()
	run_elapsed_seconds = 0.0
