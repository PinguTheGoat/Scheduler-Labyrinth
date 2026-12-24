extends BaseSchedulerEnemy

func _init() -> void:
	stage_id = "sjf"
	prerequisite_stage_id = "fcfs"
	prerequisite_enemy_name = "Slime"
	sprites_face_right = false
	float_bob_amplitude = 2.0
	float_bob_speed = 1.8
