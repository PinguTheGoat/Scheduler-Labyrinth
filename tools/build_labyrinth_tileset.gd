extends SceneTree

const TILE_SZ := Vector2i(16, 16)

var FULL_BOX := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
])
var ONE_WAY_SLAB := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, -8), Vector2(8, -2), Vector2(-8, -2)
])
var SLOPE_45_UR := PackedVector2Array([
	Vector2(-8, 8), Vector2(8, -8), Vector2(8, 8)
])
var SLOPE_45_DR := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_2_1_UR_A := PackedVector2Array([
	Vector2(-8, 8), Vector2(8, 0), Vector2(8, 8)
])
var SLOPE_2_1_UR_B := PackedVector2Array([
	Vector2(-8, 0), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_2_1_DR_A := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, 0), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_2_1_DR_B := PackedVector2Array([
	Vector2(-8, 0), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_3_1_DR_A := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, -3), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_3_1_DR_B := PackedVector2Array([
	Vector2(-8, -3), Vector2(8, 2), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_3_1_DR_C := PackedVector2Array([
	Vector2(-8, 2), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_3_1_UR_A := PackedVector2Array([
	Vector2(-8, 8), Vector2(8, 2), Vector2(8, 8)
])
var SLOPE_3_1_UR_B := PackedVector2Array([
	Vector2(-8, 2), Vector2(8, -3), Vector2(8, 8), Vector2(-8, 8)
])
var SLOPE_3_1_UR_C := PackedVector2Array([
	Vector2(-8, -3), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
])
var CEIL_BEVEL_TL := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, -8), Vector2(-8, 8)
])
var CEIL_BEVEL_TR := PackedVector2Array([
	Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8)
])

func _initialize() -> void:
	await process_frame
	var ts := TileSet.new()
	ts.tile_size = TILE_SZ
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var paths: Array[String] = [
		"res://levels/tilesets/pixel_platformer/tiles/set2_terrain.png",
		"res://levels/tilesets/pixel_platformer/tiles/set2_ruins.png",
		"res://levels/tilesets/pixel_platformer/tiles/set1_castle.png",
		"res://levels/tilesets/pixel_platformer/tiles/set1_decor.png"
	]

	var sources: Array[TileSetAtlasSource] = []
	for i in range(paths.size()):
		var atlas := TileSetAtlasSource.new()
		var tex := load(paths[i]) as Texture2D
		if tex == null:
			push_error("Failed to load texture: " + paths[i])
			quit(1)
			return
		atlas.texture = tex
		atlas.texture_region_size = TILE_SZ
		ts.add_source(atlas, i)
		_populate_non_empty_tiles(atlas, tex)
		sources.append(atlas)

	_configure_set2_terrain_collisions(sources[0])
	_configure_set2_ruins_collisions(sources[1])
	_configure_set1_castle_collisions(sources[2])

	var err := ResourceSaver.save(ts, "res://levels/tilesets/labyrinth_tileset.tres")
	if err != OK:
		push_error("Failed to save labyrinth_tileset.tres: " + error_string(err))
		quit(1)
		return
	print("Saved res://levels/tilesets/labyrinth_tileset.tres successfully.")
	quit(0)

func _populate_non_empty_tiles(atlas: TileSetAtlasSource, tex: Texture2D) -> void:
	var img := tex.get_image()
	if img == null:
		return
	var cols: int = img.get_width() / 16
	var rows: int = img.get_height() / 16
	for cy in range(rows):
		for cx in range(cols):
			if _cell_has_pixels(img, cx, cy):
				atlas.create_tile(Vector2i(cx, cy))

func _cell_has_pixels(img: Image, cx: int, cy: int) -> bool:
	var x0 := cx * 16
	var y0 := cy * 16
	for py in range(y0, y0 + 16):
		for px in range(x0, x0 + 16):
			if img.get_pixel(px, py).a > 0.02:
				return true
	return false

func _set_poly(atlas: TileSetAtlasSource, coords: Vector2i, poly: PackedVector2Array, one_way: bool = false) -> void:
	if not atlas.has_tile(coords):
		return
	var td := atlas.get_tile_data(coords, 0)
	if td == null:
		return
	if td.get_collision_polygons_count(0) == 0:
		td.add_collision_polygon(0)
	td.set_collision_polygon_points(0, 0, poly)
	td.set_collision_polygon_one_way(0, 0, one_way)

func _set_box_rect(atlas: TileSetAtlasSource, x0: int, x1: int, y0: int, y1: int, one_way: bool = false, poly: PackedVector2Array = FULL_BOX) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_set_poly(atlas, Vector2i(x, y), poly, one_way)

func _configure_set2_terrain_collisions(atlas: TileSetAtlasSource) -> void:
	# Verified exact palettes: 0 (Warm Earth/Emerald), 28 (Cool Slate/Crimson), 56 (Olive/Mint)
	for y_off in [0, 28, 56]:
		# Solid dark interior fill (1..2, 6..7)
		_set_box_rect(atlas, 1, 2, 6 + y_off, 7 + y_off)

		# Bare rock floor & sub-rock (12, 14..25, 27 on rows 5..6)
		_set_box_rect(atlas, 12, 12, 5 + y_off, 6 + y_off)
		_set_box_rect(atlas, 14, 25, 5 + y_off, 6 + y_off)
		_set_box_rect(atlas, 27, 27, 5 + y_off, 6 + y_off)

		# Lush grass floor & sub-roots (12, 14..26, 28 on rows 17..18)
		_set_box_rect(atlas, 12, 12, 17 + y_off, 18 + y_off)
		_set_box_rect(atlas, 14, 26, 17 + y_off, 18 + y_off)
		_set_box_rect(atlas, 28, 28, 17 + y_off, 18 + y_off)

		# Thin grassy overhang lip (18..21, 16) -> one-way if placed on GroundLayer
		_set_box_rect(atlas, 18, 21, 16 + y_off, 16 + y_off, true, ONE_WAY_SLAB)

		# Rocky ceiling / underside (12, 14..25, 27 on rows 22..23)
		_set_box_rect(atlas, 12, 12, 22 + y_off, 23 + y_off)
		_set_box_rect(atlas, 14, 25, 22 + y_off, 23 + y_off)
		_set_box_rect(atlas, 27, 27, 22 + y_off, 23 + y_off)

		# Left-facing vertical cliff walls, overhangs & caps
		_set_box_rect(atlas, 8, 9, 13 + y_off, 18 + y_off)
		_set_box_rect(atlas, 6, 7, 11 + y_off, 13 + y_off)
		_set_poly(atlas, Vector2i(5, 12 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(6, 9 + y_off), FULL_BOX)
		_set_box_rect(atlas, 7, 7, 8 + y_off, 9 + y_off)
		_set_poly(atlas, Vector2i(7, 16 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(8, 20 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(12, 20 + y_off), FULL_BOX)

		# Right-facing vertical cliff walls, overhangs & caps
		_set_box_rect(atlas, 31, 32, 13 + y_off, 18 + y_off)
		_set_box_rect(atlas, 33, 34, 11 + y_off, 13 + y_off)
		_set_poly(atlas, Vector2i(35, 12 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(34, 9 + y_off), FULL_BOX)
		_set_box_rect(atlas, 33, 33, 8 + y_off, 9 + y_off)
		_set_poly(atlas, Vector2i(33, 16 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(32, 20 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(28, 20 + y_off), FULL_BOX)

		# Grass slopes: 3-tile DOWN-RIGHT (11..13, 12..13)
		_set_poly(atlas, Vector2i(11, 12 + y_off), SLOPE_3_1_DR_A)
		_set_poly(atlas, Vector2i(12, 12 + y_off), SLOPE_3_1_DR_B)
		_set_poly(atlas, Vector2i(13, 12 + y_off), SLOPE_3_1_DR_C)
		_set_box_rect(atlas, 11, 13, 13 + y_off, 13 + y_off)

		# Grass slopes: 3-tile UP-RIGHT (27..29, 12..13)
		_set_poly(atlas, Vector2i(27, 12 + y_off), SLOPE_3_1_UR_A)
		_set_poly(atlas, Vector2i(28, 12 + y_off), SLOPE_3_1_UR_B)
		_set_poly(atlas, Vector2i(29, 12 + y_off), SLOPE_3_1_UR_C)
		_set_box_rect(atlas, 27, 29, 13 + y_off, 13 + y_off)

		# Grass slopes: 2-tile DOWN-RIGHT (17..18, 14..15)
		_set_poly(atlas, Vector2i(17, 14 + y_off), SLOPE_2_1_DR_A)
		_set_poly(atlas, Vector2i(18, 14 + y_off), SLOPE_2_1_DR_B)
		_set_box_rect(atlas, 17, 18, 15 + y_off, 15 + y_off)

		# Grass slopes: 2-tile UP-RIGHT (22..23, 14..15)
		_set_poly(atlas, Vector2i(22, 14 + y_off), SLOPE_2_1_UR_A)
		_set_poly(atlas, Vector2i(23, 14 + y_off), SLOPE_2_1_UR_B)
		_set_box_rect(atlas, 22, 23, 15 + y_off, 15 + y_off)

		# Grass slopes: 1-tile 45-deg DR (15, 13..14) & UR (25, 13..14)
		_set_poly(atlas, Vector2i(15, 13 + y_off), SLOPE_45_DR)
		_set_poly(atlas, Vector2i(15, 14 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(25, 13 + y_off), SLOPE_45_UR)
		_set_poly(atlas, Vector2i(25, 14 + y_off), FULL_BOX)

		# Bare rock slopes: 3-tile DR (3..5, 2..3) & UR (34..36, 2..3)
		_set_poly(atlas, Vector2i(3, 2 + y_off), SLOPE_3_1_DR_A)
		_set_poly(atlas, Vector2i(4, 2 + y_off), SLOPE_3_1_DR_B)
		_set_poly(atlas, Vector2i(5, 2 + y_off), SLOPE_3_1_DR_C)
		_set_box_rect(atlas, 3, 5, 3 + y_off, 3 + y_off)

		_set_poly(atlas, Vector2i(34, 2 + y_off), SLOPE_3_1_UR_A)
		_set_poly(atlas, Vector2i(35, 2 + y_off), SLOPE_3_1_UR_B)
		_set_poly(atlas, Vector2i(36, 2 + y_off), SLOPE_3_1_UR_C)
		_set_box_rect(atlas, 34, 36, 3 + y_off, 3 + y_off)

		# Bare rock slopes: 2-tile DR (9..10, 4..6) & UR (29..30, 4..6)
		_set_poly(atlas, Vector2i(9, 4 + y_off), SLOPE_2_1_DR_A)
		_set_poly(atlas, Vector2i(10, 4 + y_off), SLOPE_2_1_DR_B)
		_set_box_rect(atlas, 9, 10, 5 + y_off, 5 + y_off)
		_set_poly(atlas, Vector2i(10, 6 + y_off), FULL_BOX)

		_set_poly(atlas, Vector2i(29, 4 + y_off), SLOPE_2_1_UR_A)
		_set_poly(atlas, Vector2i(30, 4 + y_off), SLOPE_2_1_UR_B)
		_set_box_rect(atlas, 29, 30, 5 + y_off, 5 + y_off)
		_set_poly(atlas, Vector2i(29, 6 + y_off), FULL_BOX)

		# Bare rock slopes: 45-deg DR (7, 3..4)/(1, 1) & UR (32, 3..4)/(38, 1)
		_set_poly(atlas, Vector2i(7, 3 + y_off), SLOPE_45_DR)
		_set_poly(atlas, Vector2i(7, 4 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(1, 1 + y_off), SLOPE_45_DR)

		_set_poly(atlas, Vector2i(32, 3 + y_off), SLOPE_45_UR)
		_set_poly(atlas, Vector2i(32, 4 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(38, 1 + y_off), SLOPE_45_UR)

		# Sculpted overhang underside belly slopes (left & right)
		_set_poly(atlas, Vector2i(5, 21 + y_off), CEIL_BEVEL_TR)
		_set_box_rect(atlas, 6, 6, 21 + y_off, 22 + y_off)
		_set_box_rect(atlas, 9, 10, 22 + y_off, 23 + y_off)
		_set_box_rect(atlas, 9, 10, 24 + y_off, 24 + y_off, false, CEIL_BEVEL_TR)
		_set_poly(atlas, Vector2i(7, 24 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(7, 25 + y_off), CEIL_BEVEL_TR)
		_set_box_rect(atlas, 3, 5, 25 + y_off, 25 + y_off)
		_set_box_rect(atlas, 3, 5, 26 + y_off, 26 + y_off, false, CEIL_BEVEL_TR)
		_set_poly(atlas, Vector2i(1, 27 + y_off), CEIL_BEVEL_TR)

		_set_poly(atlas, Vector2i(35, 21 + y_off), CEIL_BEVEL_TL)
		_set_box_rect(atlas, 34, 34, 21 + y_off, 22 + y_off)
		_set_box_rect(atlas, 29, 30, 22 + y_off, 23 + y_off)
		_set_box_rect(atlas, 29, 30, 24 + y_off, 24 + y_off, false, CEIL_BEVEL_TL)
		_set_poly(atlas, Vector2i(32, 24 + y_off), FULL_BOX)
		_set_poly(atlas, Vector2i(32, 25 + y_off), CEIL_BEVEL_TL)
		_set_box_rect(atlas, 34, 36, 25 + y_off, 25 + y_off)
		_set_box_rect(atlas, 34, 36, 26 + y_off, 26 + y_off, false, CEIL_BEVEL_TL)
		_set_poly(atlas, Vector2i(38, 27 + y_off), CEIL_BEVEL_TL)

func _configure_set2_ruins_collisions(atlas: TileSetAtlasSource) -> void:
	# Flat stone slab & end caps
	_set_box_rect(atlas, 23, 25, 1, 2)
	_set_box_rect(atlas, 18, 18, 2, 3)
	_set_box_rect(atlas, 30, 30, 2, 3)

	# One-way thin stone lintels (safe on BackWallLayer where collision_enabled=false; one-way on GroundLayer!)
	_set_box_rect(atlas, 1, 5, 3, 3, true, ONE_WAY_SLAB)
	_set_box_rect(atlas, 6, 10, 1, 1, true, ONE_WAY_SLAB)

	# One-way wooden bridge beam (row 6; posts on rows 7..9 remain non-solid!)
	_set_box_rect(atlas, 1, 5, 6, 6, true, ONE_WAY_SLAB)

	# Stone staircase UP-RIGHT (20..21, 1..2)
	_set_poly(atlas, Vector2i(20, 1), SLOPE_2_1_UR_A)
	_set_poly(atlas, Vector2i(21, 1), SLOPE_2_1_UR_B)
	_set_box_rect(atlas, 20, 21, 2, 2)

	# Stone staircase DOWN-RIGHT (27..28, 1..2)
	_set_poly(atlas, Vector2i(27, 1), SLOPE_2_1_DR_A)
	_set_poly(atlas, Vector2i(28, 1), SLOPE_2_1_DR_B)
	_set_box_rect(atlas, 27, 28, 2, 2)

func _configure_set1_castle_collisions(atlas: TileSetAtlasSource) -> void:
	# 1. Left Main Block: VERIFIED (dx, dy) = (0,0), (+1,+25), (+1,+50)
	var left_offsets: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 25), Vector2i(1, 50)]
	for off in left_offsets:
		var dx: int = off.x
		var dy: int = off.y

		# Solid pure-black interior fill
		_set_box_rect(atlas, 2 + dx, 3 + dx, 9 + dy, 10 + dy)
		_set_poly(atlas, Vector2i(2 + dx, 3 + dy), FULL_BOX)

		# Flat castle floors (lip + flush + drain + culvert arch underside)
		_set_box_rect(atlas, 12 + dx, 29 + dx, 20 + dy, 21 + dy)
		_set_box_rect(atlas, 12 + dx, 22 + dx, 17 + dy, 18 + dy)
		_set_box_rect(atlas, 25 + dx, 26 + dx, 17 + dy, 18 + dy)
		_set_box_rect(atlas, 28 + dx, 29 + dx, 17 + dy, 18 + dy)

		# Flat ceilings (standard 3..4 & deep soffit 6..7)
		_set_box_rect(atlas, 14 + dx, 23 + dx, 3 + dy, 4 + dy)
		_set_box_rect(atlas, 14 + dx, 24 + dx, 6 + dy, 7 + dy)

		# Sloped ceilings (shallow L/R & 45-deg inner bevels)
		_set_box_rect(atlas, 2 + dx, 7 + dx, 3 + dy, 6 + dy)
		_set_box_rect(atlas, 9 + dx, 12 + dx, 3 + dy, 6 + dy)
		_set_box_rect(atlas, 34 + dx, 39 + dx, 3 + dy, 6 + dy)
		_set_box_rect(atlas, 29 + dx, 32 + dx, 3 + dy, 6 + dy)
		# Smooth ceiling bevels on the diagonal underside tiles
		_set_poly(atlas, Vector2i(10 + dx, 6 + dy), CEIL_BEVEL_TL)
		_set_poly(atlas, Vector2i(11 + dx, 5 + dy), CEIL_BEVEL_TL)
		_set_poly(atlas, Vector2i(12 + dx, 4 + dy), CEIL_BEVEL_TL)
		_set_poly(atlas, Vector2i(31 + dx, 6 + dy), CEIL_BEVEL_TR)
		_set_poly(atlas, Vector2i(30 + dx, 5 + dy), CEIL_BEVEL_TR)
		_set_poly(atlas, Vector2i(29 + dx, 4 + dy), CEIL_BEVEL_TR)

		# Vertical walls (left & right faces + inner corners + bevels)
		_set_box_rect(atlas, 9 + dx, 10 + dx, 11 + dy, 18 + dy)
		_set_box_rect(atlas, 9 + dx, 10 + dx, 20 + dy, 21 + dy)
		_set_box_rect(atlas, 10 + dx, 10 + dx, 8 + dy, 9 + dy)
		_set_poly(atlas, Vector2i(12 + dx, 8 + dy), CEIL_BEVEL_TL)

		_set_box_rect(atlas, 31 + dx, 32 + dx, 11 + dy, 18 + dy)
		_set_box_rect(atlas, 31 + dx, 32 + dx, 20 + dy, 21 + dy)
		_set_box_rect(atlas, 31 + dx, 31 + dx, 8 + dy, 9 + dy)
		_set_poly(atlas, Vector2i(29 + dx, 8 + dy), CEIL_BEVEL_TR)

		# 2:1 Shallow floor ramps UP-RIGHT (6..7, 19..21) & DOWN-RIGHT (34..35, 19..21)
		_set_poly(atlas, Vector2i(6 + dx, 19 + dy), SLOPE_2_1_UR_A)
		_set_poly(atlas, Vector2i(7 + dx, 19 + dy), SLOPE_2_1_UR_B)
		_set_box_rect(atlas, 6 + dx, 7 + dx, 20 + dy, 21 + dy)

		_set_poly(atlas, Vector2i(34 + dx, 19 + dy), SLOPE_2_1_DR_A)
		_set_poly(atlas, Vector2i(35 + dx, 19 + dy), SLOPE_2_1_DR_B)
		_set_box_rect(atlas, 34 + dx, 35 + dx, 20 + dy, 21 + dy)

		# 45-deg floor ramps UP-RIGHT (3,19)+(4,18) & DOWN-RIGHT (37,18)+(38,19)
		_set_poly(atlas, Vector2i(3 + dx, 19 + dy), SLOPE_45_UR)
		_set_poly(atlas, Vector2i(4 + dx, 18 + dy), SLOPE_45_UR)
		_set_poly(atlas, Vector2i(4 + dx, 19 + dy), FULL_BOX)
		_set_box_rect(atlas, 3 + dx, 4 + dx, 20 + dy, 21 + dy)

		_set_poly(atlas, Vector2i(37 + dx, 18 + dy), SLOPE_45_DR)
		_set_poly(atlas, Vector2i(38 + dx, 19 + dy), SLOPE_45_DR)
		_set_poly(atlas, Vector2i(37 + dx, 19 + dy), FULL_BOX)
		_set_box_rect(atlas, 37 + dx, 38 + dx, 20 + dy, 21 + dy)

		# 45-deg open stairs UP-RIGHT & DOWN-RIGHT (step slopes + clean beveled undersides)
		for pair in [[5, 16], [6, 15], [7, 14]]:
			_set_poly(atlas, Vector2i(pair[0] + dx, pair[1] + dy), SLOPE_45_UR)
		for pair in [[6, 16], [7, 15]]:
			_set_poly(atlas, Vector2i(pair[0] + dx, pair[1] + dy), CEIL_BEVEL_TL)

		for pair in [[34, 14], [35, 15], [36, 16]]:
			_set_poly(atlas, Vector2i(pair[0] + dx, pair[1] + dy), SLOPE_45_DR)
		for pair in [[34, 15], [35, 16]]:
			_set_poly(atlas, Vector2i(pair[0] + dx, pair[1] + dy), CEIL_BEVEL_TR)

		# One-way Corbelled Stone Ledges (TOP ROW 12 ONLY — brackets on row 13 stay non-solid!)
		_set_box_rect(atlas, 12 + dx, 14 + dx, 12 + dy, 12 + dy, true, ONE_WAY_SLAB)
		_set_box_rect(atlas, 16 + dx, 17 + dx, 12 + dy, 12 + dy, true, ONE_WAY_SLAB)
		_set_poly(atlas, Vector2i(19 + dx, 12 + dy), ONE_WAY_SLAB, true)
		_set_box_rect(atlas, 21 + dx, 23 + dx, 12 + dy, 12 + dy, true, ONE_WAY_SLAB)

	# 2. Mid Bridge & Battlement Deck: VERIFIED (dx, dy) = (0,0), (+1,+24), (+1,+49)
	var mid_offsets: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 24), Vector2i(1, 49)]
	for off in mid_offsets:
		var dx: int = off.x
		var dy: int = off.y
		# Flat battlement walkway deck (top row 3 + sub row 4!)
		_set_box_rect(atlas, 50 + dx, 51 + dx, 3 + dy, 4 + dy)
		_set_box_rect(atlas, 53 + dx, 54 + dx, 3 + dy, 4 + dy)
		_set_box_rect(atlas, 44 + dx, 45 + dx, 4 + dy, 4 + dy)
		_set_box_rect(atlas, 59 + dx, 60 + dx, 4 + dy, 4 + dy)
		# Bridge ramp UP-RIGHT (47..48, 3..4)
		_set_poly(atlas, Vector2i(47 + dx, 3 + dy), SLOPE_2_1_UR_A)
		_set_poly(atlas, Vector2i(48 + dx, 3 + dy), SLOPE_2_1_UR_B)
		_set_box_rect(atlas, 47 + dx, 48 + dx, 4 + dy, 4 + dy)
		# Bridge ramp DOWN-RIGHT (56..57, 3..4)
		_set_poly(atlas, Vector2i(56 + dx, 3 + dy), SLOPE_2_1_DR_A)
		_set_poly(atlas, Vector2i(57 + dx, 3 + dy), SLOPE_2_1_DR_B)
		_set_box_rect(atlas, 56 + dx, 57 + dx, 4 + dy, 4 + dy)

	# 3. Shared Wood Cantilever & Heavy Timber Scaffolding (Pal 0 top-right, NO offset)
	# One-way cantilevered wood deck (row 3; braces on row 4 stay non-solid)
	_set_box_rect(atlas, 116, 124, 3, 3, true, ONE_WAY_SLAB)
	# One-way heavy timber horizontal cross-beam (row 11; braces & posts on 12..17 stay non-solid)
	_set_box_rect(atlas, 117, 125, 11, 11, true, ONE_WAY_SLAB)
