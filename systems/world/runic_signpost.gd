extends Area2D

@export var stage_id: String = "fcfs"
@export_multiline var custom_message: String = ""

@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false

func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("Player"):
			_player_in_range = true
			if prompt_label:
				prompt_label.visible = true
	)
	body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("Player"):
			_player_in_range = false
			if prompt_label:
				prompt_label.visible = false
	)
	if prompt_label:
		prompt_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range and event.is_action_pressed("action"):
		var msg := custom_message
		if msg.is_empty():
			var sd: StageData = SceneManager.get_stage_data(stage_id)
			msg = sd.signpost_text if sd else "Read the Gantt chart carefully!"
		var ds := get_tree().root.get_node_or_null("DialogSystem") as DialogSystemNode
		if ds == null:
			var packed := load("res://ui/dialog/dialog_system.tscn") as PackedScene
			if packed:
				ds = packed.instantiate() as DialogSystemNode
				ds.name = "DialogSystem"
				get_tree().root.add_child(ds)
		if ds:
			ds.show_dialogue(msg, "Runic Tablet", null, 0.0, -1)
		get_viewport().set_input_as_handled()
