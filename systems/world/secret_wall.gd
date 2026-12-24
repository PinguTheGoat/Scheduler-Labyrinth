extends Area2D

@export var tiles_w: int = 2
@export var tiles_h: int = 3
@export var wall_style: String = "moss" # moss, moss_pal1, moss_pal2, rock, brick, crimson, obsidian

@onready var wall_tiles: TileMapLayer = $WallTiles
@onready var col_shape: CollisionShape2D = $CollisionShape2D
@onready var hint_particles: CPUParticles2D = $HintParticles

var _discovered: bool = false
var _tween: Tween

func _ready() -> void:
	var w_px := float(tiles_w * 16)
	var h_px := float(tiles_h * 16)
	if col_shape and col_shape.shape is RectangleShape2D:
		var rect := (col_shape.shape as RectangleShape2D).duplicate() as RectangleShape2D
		rect.size = Vector2(w_px, h_px)
		col_shape.shape = rect
	if hint_particles:
		hint_particles.emission_rect_extents = Vector2(w_px * 0.4, h_px * 0.4)
	_paint_wall_tiles()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _paint_wall_tiles() -> void:
	if wall_tiles == null:
		return
	wall_tiles.clear()
	wall_tiles.position = Vector2(-tiles_w * 8.0, -tiles_h * 8.0)
	wall_tiles.modulate = Color.WHITE

	for dx in range(tiles_w):
		for dy in range(tiles_h):
			match wall_style:
				"moss", "moss_pal0":
					_set_terrain_moss_cell(dx, dy, 0)
				"moss_pal1":
					_set_terrain_moss_cell(dx, dy, 28)
				"moss_pal2":
					_set_terrain_moss_cell(dx, dy, 56)
				"rock":
					# Source 0 (set2_terrain): verified bare rock (14..25, 5..6) + solid fill (1..2, 6..7)
					var atlas := Vector2i(14 + (dx % 12), 5 + dy) if dy < 2 else Vector2i(1 + (dx % 2), 6 + (dy % 2))
					wall_tiles.set_cell(Vector2i(dx, dy), 0, atlas)
				"crimson":
					# Source 2 (set1_castle): verified Pal 1 crimson masonry (72..80, 30..34)
					wall_tiles.set_cell(Vector2i(dx, dy), 2, Vector2i(72 + (dx % 9), 30 + (dy % 5)))
				"obsidian":
					# Source 2 (set1_castle): verified Pal 2 obsidian masonry (72..80, 55..59)
					wall_tiles.set_cell(Vector2i(dx, dy), 2, Vector2i(72 + (dx % 9), 55 + (dy % 5)))
				_:
					# "brick" -> Source 2 (set1_castle): verified Pal 0 brick masonry (72..80, 6..10)
					wall_tiles.set_cell(Vector2i(dx, dy), 2, Vector2i(72 + (dx % 9), 6 + (dy % 5)))

func _set_terrain_moss_cell(dx: int, dy: int, y_off: int) -> void:
	# Source 0 (set2_terrain): verified lush grass (14..26, 17..18) + dark earth fill (1..2, 6..7)
	var atlas: Vector2i
	if dy == 0:
		atlas = Vector2i(14 + (dx % 13), 17 + y_off)
	elif dy == 1:
		atlas = Vector2i(14 + (dx % 13), 18 + y_off)
	else:
		atlas = Vector2i(1 + (dx % 2), 6 + (dy % 2) + y_off)
	wall_tiles.set_cell(Vector2i(dx, dy), 0, atlas)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	if not _discovered:
		_discovered = true
		AudioManager.play_ui("ui_hover")
	_fade_to(0.18)

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	_fade_to(1.0)

func _fade_to(alpha: float) -> void:
	if wall_tiles == null:
		return
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(wall_tiles, "modulate:a", alpha, 0.22)
