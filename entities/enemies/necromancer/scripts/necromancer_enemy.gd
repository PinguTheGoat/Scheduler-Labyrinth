extends BaseSchedulerEnemy

func _init() -> void:
	stage_id = "priority"
	prerequisite_stage_id = "sjf"
	prerequisite_enemy_name = "Moss Sentinel"
	sprites_face_right = true
