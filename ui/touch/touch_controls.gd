extends Control

@export var debug_touch_controls: bool = false

func _ready() -> void:
	visible = debug_touch_controls or OS.has_feature("mobile")
