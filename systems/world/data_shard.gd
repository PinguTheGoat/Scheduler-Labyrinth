extends Area2D

@export var shard_id: String = "shard_01"

var _collected: bool = false
var _time: float = 0.0
var _base_y: float = 0.0

@onready var visual: Sprite2D = $Crystal

func _ready() -> void:
	if SceneManager.is_shard_collected(shard_id):
		queue_free()
		return
	if visual:
		_base_y = visual.position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	if visual:
		visual.position.y = _base_y + sin(_time * 3.5) * 3.0

func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.is_in_group("Player"):
		return
	_collected = true
	AudioManager.play_sfx("shard")
	SceneManager.collect_shard(shard_id)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.18)
	tw.tween_property(self, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(queue_free)
