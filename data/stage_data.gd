class_name StageData
extends Resource

@export var stage_id: String = "fcfs"
@export var display_name: String = "FCFS Glade"
@export var algorithm_name: String = "FCFS"
@export var enemy_name: String = "Slime"
@export var enemy_title: String = "The Unyielding Queue"
@export_file("*.tscn") var room_path: String = ""
@export var time_limit_seconds: float = 35.0
@export var base_enemy_hearts: int = 3
@export var accent_color: Color = Color(0.35, 0.85, 0.55, 1.0)
@export var portrait_key: String = "slime"
@export var defeated_portrait_frame: int = 2
@export var bgm_track: String = "battle"
@export var intro_lines: Array[String] = []
@export var defeat_line: String = "Impressive! You've mastered this scheduling trial."
@export var fail_line: String = "You've fallen. Study the Gantt chart and try again!"
@export_multiline var takeaway: String = ""
@export_multiline var formula_summary: String = ""
@export_multiline var signpost_text: String = ""
@export var is_preemptive: bool = false
@export var default_quantum: int = 0
