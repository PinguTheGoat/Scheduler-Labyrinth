extends BaseSchedulerEnemy

func _init() -> void:
	stage_id = "srtf"
	prerequisite_stage_id = "priority"
	prerequisite_enemy_name = "Necromancer"
	sprites_face_right = true
	float_bob_amplitude = 5.0
	float_bob_speed = 3.2
