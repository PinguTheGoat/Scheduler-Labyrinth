extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var glow: Polygon2D = $Glow

var _time: float = 0.0

func _ready() -> void:
	if sprite:
		sprite.play("burn")
		sprite.frame = randi() % 5

func _process(delta: float) -> void:
	_time += delta
	if glow:
		var pulse := 0.9 + sin(_time * 8.0) * 0.12
		glow.scale = Vector2(pulse, pulse)
		glow.modulate.a = 0.22 + sin(_time * 6.5) * 0.06
