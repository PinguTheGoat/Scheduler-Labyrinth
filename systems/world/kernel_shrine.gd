extends Area2D

@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false
var _used: bool = false

func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("Player"):
			_player_in_range = true
			if prompt_label:
				prompt_label.text = "[E] Restore Hearts" if not _used else "Kernel Restored"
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
	if _player_in_range and not _used and event.is_action_pressed("action"):
		_used = true
		AudioManager.play_sfx("heal")
		SceneManager.heal_player_full()
		if prompt_label:
			prompt_label.text = "Kernel Restored!"
		get_viewport().set_input_as_handled()
