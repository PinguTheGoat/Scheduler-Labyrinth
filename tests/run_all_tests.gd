extends SceneTree

const TestSchedulers = preload("res://tests/test_schedulers.gd")
const TestPlayerStates = preload("res://tests/test_player_states.gd")
const TestSaveAndResources = preload("res://tests/test_save_and_resources.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	await process_frame
	TestSchedulers.run(self)
	await TestPlayerStates.run(self)
	TestSaveAndResources.run(self)

	print("TEST RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func assert_eq(actual, expected, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])

func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: condition was false" % label)
