extends Area2D

@export var respawn_fallback: Vector2 = Vector2(96, 260)

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	var target_pos: Vector2 = respawn_fallback
	var scene_root := get_tree().current_scene
	if scene_root:
		var marker := scene_root.find_child("BackToForest", true, false) as Node2D
		if marker:
			target_pos = marker.global_position
	if body is CharacterBody2D:
		(body as CharacterBody2D).velocity = Vector2.ZERO
	body.global_position = target_pos
	AudioManager.play_sfx("dash")
	if body is CanvasItem:
		VisualEffects.flash(body as CanvasItem, Color(0.45, 0.85, 1.0, 1.0), 0.25)
