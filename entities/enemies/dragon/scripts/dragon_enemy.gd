extends BaseSchedulerEnemy

func _init() -> void:
	stage_id = "round_robin"
	prerequisite_stage_id = "srtf"
	prerequisite_enemy_name = "Spectral Phantom"
	sprites_face_right = true
