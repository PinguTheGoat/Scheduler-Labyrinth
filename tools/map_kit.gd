class_name MapKit
extends RefCounted

const TILE: int = 16
const MAP_H: int = 32 # 512px
const DOOR_Y: int = 22 # 352.0px
const FLOOR_PX_Y: float = DOOR_Y * TILE # 352.0

const SRC_TERRAIN: int = 0
const SRC_RUINS: int = 1
const SRC_CASTLE: int = 2
const SRC_DECOR: int = 3

const BG_DIR := "res://levels/tilesets/pixel_platformer/backgrounds/"

# Verified Set 2 terrain palette Y offsets (pal 0=warm emerald, 1=slate/crimson, 2=olive/mint)
const TERRAIN_PAL_Y: Array[int] = [0, 28, 56]

# Verified Set 1 castle sub-block offsets per palette (0=Green/Slate, 1=Crimson Dungeon, 2=Cyan/Obsidian)
const CASTLE_LEFT_OFF: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 25), Vector2i(1, 50)]
const CASTLE_MID_OFF: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 24), Vector2i(1, 49)]
const CASTLE_MASONRY_Y: Array[int] = [0, 24, 49]

var tileset: TileSet
var player_scene: PackedScene
var transition_scene: PackedScene
var shard_scene: PackedScene
var shrine_scene: PackedScene
var signpost_scene: PackedScene
var egg_scene: PackedScene
var secret_wall_scene: PackedScene
var anim_prop_scene: PackedScene
var pit_scene: PackedScene

var slime_scene: PackedScene
var sentinel_scene: PackedScene
var necro_scene: PackedScene
var phantom_scene: PackedScene
var dragon_scene: PackedScene

var wizard_script: Script
var wiz_frames: Array[Texture2D] = []
var shortcut_script: Script

func _init() -> void:
	tileset = load("res://levels/tilesets/labyrinth_tileset.tres")
	player_scene = load("res://entities/player/player.tscn")
	transition_scene = load("res://systems/world/level_transition.tscn")
	shard_scene = load("res://systems/world/data_shard.tscn")
	shrine_scene = load("res://systems/world/kernel_shrine.tscn")
	signpost_scene = load("res://systems/world/runic_signpost.tscn")
	egg_scene = load("res://systems/world/mystery_egg.tscn")
	secret_wall_scene = load("res://systems/world/secret_wall.tscn")
	anim_prop_scene = load("res://systems/world/animated_prop.tscn")
	pit_scene = load("res://systems/world/pit_hazard.tscn")

	slime_scene = load("res://entities/enemies/slime/slime_enemy.tscn")
	sentinel_scene = load("res://entities/enemies/sentinel/sentinel_enemy.tscn")
	necro_scene = load("res://entities/enemies/necromancer/necromancer_enemy.tscn")
	phantom_scene = load("res://entities/enemies/phantom/phantom_enemy.tscn")
	dragon_scene = load("res://entities/enemies/dragon/dragon_enemy.tscn")

	wizard_script = load("res://entities/npc/wizard.gd")
	wiz_frames = [
		load("res://entities/npc/sprites/1.png"),
		load("res://entities/npc/sprites/2.png"),
		load("res://entities/npc/sprites/3.png"),
		load("res://entities/npc/sprites/4.png")
	]
	shortcut_script = load("res://levels/forest/scripts/dragon_sanctum_shortcut.gd")

# ==============================================================================
# PALETTE INDEX HELPERS (accepts 0/1/2 OR direct legacy offsets 0/28/56 or 0/25/50)
# ==============================================================================

func terrain_y_off(pal: int) -> int:
	if pal == 0 or pal == 1 or pal == 2:
		return TERRAIN_PAL_Y[pal]
	if pal == 28 or pal == 56:
		return pal
	return 0

func castle_pal_idx(pal: int) -> int:
	if pal == 0 or pal == 1 or pal == 2:
		return pal
	if pal == 25:
		return 1
	if pal == 50:
		return 2
	return 0

func castle_left_off(pal: int) -> Vector2i:
	return CASTLE_LEFT_OFF[castle_pal_idx(pal)]

func castle_mid_off(pal: int) -> Vector2i:
	return CASTLE_MID_OFF[castle_pal_idx(pal)]

func castle_masonry_y(pal: int) -> int:
	return CASTLE_MASONRY_Y[castle_pal_idx(pal)]

# ==============================================================================
# ROOM BASE & ZERO-GRAY-BAR PARALLAX2D BACKDROP
# ==============================================================================

func create_room_base(
	room_name: String,
	width_tiles: int,
	use_castle_bg: bool,
	use_city_silhouette: bool,
	biome_tint: Color,
	bg_tint: Color,
	particle_color: Color,
	spawn_px: Vector2
) -> Dictionary:
	var root := Node2D.new()
	root.name = room_name

	var bounds := LevelBounds.new()
	bounds.name = "LevelBounds"
	bounds.width = width_tiles * TILE
	bounds.height = MAP_H * TILE
	root.add_child(bounds)
	bounds.owner = root

	var mod := CanvasModulate.new()
	mod.name = "BiomeTint"
	mod.color = biome_tint
	root.add_child(mod)
	mod.owner = root

	var spawn := Node2D.new()
	spawn.name = "BackToForest"
	spawn.position = spawn_px
	root.add_child(spawn)
	spawn.owner = root

	# 0. Full-bleed sky & abyss backing (locked to viewport, z=-12) -> ZERO gray bars at ANY camera Y!
	var fill_par := Parallax2D.new()
	fill_par.name = "BgBackdropFill"
	fill_par.scroll_scale = Vector2.ZERO
	root.add_child(fill_par)
	fill_par.owner = root

	var sky_base := Color(0.40, 0.22, 0.22, 1.0) if use_castle_bg else Color(0.216, 0.094, 0.094, 1.0)
	var sky_rect := ColorRect.new()
	sky_rect.name = "SkyFill"
	sky_rect.position = Vector2(-512, -512)
	sky_rect.size = Vector2(2048, 900)
	sky_rect.color = sky_base * bg_tint
	sky_rect.z_index = -12
	fill_par.add_child(sky_rect)
	sky_rect.owner = root

	var abyss_rect := ColorRect.new()
	abyss_rect.name = "AbyssFill"
	abyss_rect.position = Vector2(-512, 210)
	abyss_rect.size = Vector2(2048, 900)
	abyss_rect.color = Color(0.05, 0.04, 0.05, 1.0)
	abyss_rect.z_index = -11
	fill_par.add_child(abyss_rect)
	abyss_rect.owner = root

	# 1. Multi-layer Parallax2D backdrop (crisp 1:1 426x384 pixel strips + matching bottom skirt fill)
	# NOTE: bg_castle_03b.png = Gothic Citadel City skyline; bg_castle_03a.png = Jagged Mountains!
	var bg_specs: Array = []
	if use_castle_bg:
		var mid_file := "bg_castle_03b.png" if use_city_silhouette else "bg_castle_03a.png"
		var mid_bot := Color(75.0 / 255.0, 45.0 / 255.0, 39.0 / 255.0, 1.0) if use_city_silhouette else Color(79.0 / 255.0, 47.0 / 255.0, 41.0 / 255.0, 1.0)
		bg_specs = [
			["BgSky", "bg_castle_01.png", Vector2(0.02, 0.0), -10, -56.0, Color(114.0 / 255.0, 65.0 / 255.0, 65.0 / 255.0, 1.0)],
			["BgPeaks", "bg_castle_02.png", Vector2(0.10, 0.03), -9, -112.0, Color(97.0 / 255.0, 57.0 / 255.0, 57.0 / 255.0, 1.0)],
			["BgCitadel", mid_file, Vector2(0.20, 0.05), -8, -124.0, mid_bot],
			["BgCanopyFar", "bg_castle_04.png", Vector2(0.36, 0.08), -7, -126.0, Color(40.0 / 255.0, 41.0 / 255.0, 34.0 / 255.0, 1.0)],
			["BgCanopyNear", "bg_castle_05.png", Vector2(0.54, 0.11), -6, -132.0, Color(22.0 / 255.0, 26.0 / 255.0, 19.0 / 255.0, 1.0)]
		]
	else:
		bg_specs = [
			["BgSky", "bg_ruins_01.png", Vector2(0.02, 0.0), -10, -56.0, Color(72.0 / 255.0, 30.0 / 255.0, 30.0 / 255.0, 1.0)],
			["BgMtnFar", "bg_ruins_02.png", Vector2(0.08, 0.03), -9, -114.0, Color(46.0 / 255.0, 21.0 / 255.0, 21.0 / 255.0, 1.0)],
			["BgMtnNear", "bg_ruins_03.png", Vector2(0.16, 0.05), -8, -116.0, Color(44.0 / 255.0, 19.0 / 255.0, 19.0 / 255.0, 1.0)],
			["BgTreeFar", "bg_ruins_04.png", Vector2(0.28, 0.07), -7, -120.0, Color(14.0 / 255.0, 17.0 / 255.0, 14.0 / 255.0, 1.0)],
			["BgTreeMid", "bg_ruins_05.png", Vector2(0.42, 0.09), -6, -124.0, Color(14.0 / 255.0, 12.0 / 255.0, 11.0 / 255.0, 1.0)],
			["BgTreeNear", "bg_ruins_06.png", Vector2(0.58, 0.12), -5, -130.0, Color(11.0 / 255.0, 7.0 / 255.0, 8.0 / 255.0, 1.0)]
		]

	for spec in bg_specs:
		var par := Parallax2D.new()
		par.name = spec[0]
		par.scroll_scale = spec[2]
		par.repeat_size = Vector2(426, 0)
		par.repeat_times = 5
		root.add_child(par)
		par.owner = root

		var spr := Sprite2D.new()
		spr.name = "Sprite"
		spr.texture = load(BG_DIR + spec[1])
		spr.centered = false
		spr.position = Vector2(0, spec[4])
		spr.scale = Vector2.ONE
		spr.z_index = spec[3]
		spr.modulate = bg_tint
		par.add_child(spr)
		spr.owner = root

		# Seamless solid bottom extension below y=384 so deep cameras never see a strip cutoff
		var skirt := ColorRect.new()
		skirt.name = "BottomSkirt"
		skirt.position = Vector2(0, spec[4] + 383.0)
		skirt.size = Vector2(426, 360)
		skirt.color = spec[5] * bg_tint
		skirt.z_index = spec[3]
		par.add_child(skirt)
		skirt.owner = root

	# 2. Architectural TileMapLayers (16x16 grid)
	var back_wall := make_layer(root, "BackWallLayer", false, -3)
	var back_decor := make_layer(root, "BackDecorLayer", false, -2)
	var ground := make_layer(root, "GroundLayer", true, 0)
	var fore_decor := make_layer(root, "ForeDecorLayer", false, 2)

	# 3. Ambient floating atmosphere particles
	var particles := CPUParticles2D.new()
	particles.name = "AmbientParticles"
	particles.position = Vector2(width_tiles * TILE * 0.5, 220)
	particles.amount = 30
	particles.lifetime = 4.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(width_tiles * TILE * 0.48, 180)
	particles.direction = Vector2(0, -1)
	particles.spread = 45.0
	particles.gravity = Vector2(0, -4)
	particles.initial_velocity_min = 4.0
	particles.initial_velocity_max = 10.0
	particles.scale_amount_min = 1.2
	particles.scale_amount_max = 2.2
	particles.color = particle_color
	root.add_child(particles)
	particles.owner = root

	# 4. Pit safety net
	var pit := pit_scene.instantiate()
	pit.name = "PitHazard"
	pit.position = Vector2(width_tiles * TILE * 0.5, 532)
	pit.set("respawn_fallback", spawn_px)
	root.add_child(pit)
	pit.owner = root

	return {
		"root": root,
		"back_wall": back_wall,
		"back_decor": back_decor,
		"ground": ground,
		"fore_decor": fore_decor,
		"width_tiles": width_tiles
	}

func make_layer(root: Node2D, lname: String, has_col: bool, z: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = lname
	layer.tile_set = tileset
	layer.collision_enabled = has_col
	layer.z_index = z
	root.add_child(layer)
	layer.owner = root
	return layer

# ==============================================================================
# WORLD BOUNDARY BLOCKERS (Room 01 West & Room 06 East)
# ==============================================================================

func add_world_blocker(root: Node2D, ground: TileMapLayer, is_west: bool, width_tiles: int, use_castle: bool, pal: int = 0) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = "WorldBoundaryWest" if is_west else "WorldBoundaryEast"
	body.collision_layer = 1
	body.collision_mask = 0
	if is_west:
		if use_castle:
			paint_castle_wall_block(ground, -4, 1, 0, DOOR_Y - 1, pal)
		else:
			paint_terrain_fill(ground, -4, -1, 0, DOOR_Y - 1, pal)
			paint_terrain_cliff_wall(ground, 0, 0, DOOR_Y - 1, false, pal, false)
		body.position = Vector2(16.0, 176.0)
	else:
		if use_castle:
			paint_castle_wall_block(ground, width_tiles - 2, width_tiles + 4, 0, DOOR_Y - 1, pal)
		else:
			paint_terrain_cliff_wall(ground, width_tiles - 2, 0, DOOR_Y - 1, true, pal, false)
			paint_terrain_fill(ground, width_tiles, width_tiles + 4, 0, DOOR_Y - 1, pal)
		body.position = Vector2((width_tiles - 2) * TILE + 16.0, 176.0)
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(32.0, 960.0)
	col.shape = rect
	body.add_child(col)
	root.add_child(body)
	body.owner = root
	col.owner = root
	return body

# ==============================================================================
# SOURCE 0: SET 2 TERRAIN & SCULPTED ORGANIC STAMPS
# ==============================================================================

func paint_terrain_fill(layer: TileMapLayer, x0: int, x1: int, y0: int, y1: int, pal: int = 0) -> void:
	var yo := terrain_y_off(pal)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			layer.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(1 + (absi(x) % 2), 6 + (absi(y) % 2) + yo))

func paint_terrain_grass_block(ground: TileMapLayer, x0: int, x1: int, y_top: int, y_bot: int = 32, pal: int = 0, cap_left: bool = false, cap_right: bool = false) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		var col: int
		if cap_left and x == x0:
			col = 12
		elif cap_right and x == x1:
			col = 28
		else:
			col = 14 + (absi(x - x0) % 13) # verified seamless 14..26
		ground.set_cell(Vector2i(x, y_top), SRC_TERRAIN, Vector2i(col, 17 + yo))
		if y_top + 1 <= y_bot:
			ground.set_cell(Vector2i(x, y_top + 1), SRC_TERRAIN, Vector2i(col, 18 + yo))
		for y in range(y_top + 2, y_bot + 1):
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(1 + (absi(x) % 2), 6 + (absi(y) % 2) + yo))

func paint_terrain_rock_block(ground: TileMapLayer, x0: int, x1: int, y_top: int, y_bot: int = 32, pal: int = 0, cap_left: bool = false, cap_right: bool = false) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		var col: int
		if cap_left and x == x0:
			col = 12
		elif cap_right and x == x1:
			col = 27
		else:
			col = 14 + (absi(x - x0) % 12) # verified seamless 14..25
		ground.set_cell(Vector2i(x, y_top), SRC_TERRAIN, Vector2i(col, 5 + yo))
		if y_top + 1 <= y_bot:
			ground.set_cell(Vector2i(x, y_top + 1), SRC_TERRAIN, Vector2i(col, 6 + yo))
		for y in range(y_top + 2, y_bot + 1):
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(1 + (absi(x) % 2), 6 + (absi(y) % 2) + yo))

func paint_terrain_cliff_wall(ground: TileMapLayer, x: int, y0: int, y1: int, facing_left: bool, pal: int = 0, top_overhang: bool = false) -> void:
	var yo := terrain_y_off(pal)
	var start_y := y0
	if top_overhang and y1 - y0 >= 3:
		if facing_left:
			ground.set_cell(Vector2i(x - 1, y0 + 1), SRC_TERRAIN, Vector2i(5, 12 + yo))
			for dy in range(3):
				ground.set_cell(Vector2i(x, y0 + dy), SRC_TERRAIN, Vector2i(6, 11 + dy + yo))
				ground.set_cell(Vector2i(x + 1, y0 + dy), SRC_TERRAIN, Vector2i(7, 11 + dy + yo))
		else:
			ground.set_cell(Vector2i(x + 2, y0 + 1), SRC_TERRAIN, Vector2i(35, 12 + yo))
			for dy in range(3):
				ground.set_cell(Vector2i(x, y0 + dy), SRC_TERRAIN, Vector2i(33, 11 + dy + yo))
				ground.set_cell(Vector2i(x + 1, y0 + dy), SRC_TERRAIN, Vector2i(34, 11 + dy + yo))
		start_y = y0 + 3
	for y in range(start_y, y1 + 1):
		var row := 13 + ((y - start_y) % 6) # 13..18
		if facing_left:
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(8, row + yo))
			ground.set_cell(Vector2i(x + 1, y), SRC_TERRAIN, Vector2i(9, row + yo))
		else:
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(31, row + yo))
			ground.set_cell(Vector2i(x + 1, y), SRC_TERRAIN, Vector2i(32, row + yo))

func paint_terrain_ceiling(ground: TileMapLayer, decor: TileMapLayer, x0: int, x1: int, y_top: int, y_bot: int, pal: int = 0, cap_left: bool = false, cap_right: bool = false, add_stalactites: bool = true) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		for y in range(y_top, y_bot - 1):
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(1 + (absi(x) % 2), 6 + (absi(y) % 2) + yo))
		var col: int
		if cap_left and x == x0:
			col = 12
		elif cap_right and x == x1:
			col = 27
		else:
			col = 14 + (absi(x - x0) % 12)
		if y_bot - 1 >= y_top:
			ground.set_cell(Vector2i(x, y_bot - 1), SRC_TERRAIN, Vector2i(col, 22 + yo))
		ground.set_cell(Vector2i(x, y_bot), SRC_TERRAIN, Vector2i(col, 23 + yo))
	if add_stalactites and decor != null and x1 - x0 >= 4:
		var sx := x0 + 2
		while sx <= x1 - 3:
			decor.set_cell(Vector2i(sx, y_bot + 1), SRC_TERRAIN, Vector2i(20, 24 + yo))
			decor.set_cell(Vector2i(sx + 1, y_bot + 1), SRC_TERRAIN, Vector2i(21, 24 + yo))
			sx += 6

func paint_terrain_floating_overhang(ground: TileMapLayer, decor: TileMapLayer, x0: int, x1: int, y_top: int, thickness: int = 4, pal: int = 0, grassy: bool = true, add_stalactites: bool = true) -> void:
	# Exact image4.png sculpted rocky/grassy floating overhang island with beveled caps & rocky belly
	var yo := terrain_y_off(pal)
	var h := maxi(thickness, 3)
	var y_bot := y_top + h - 1
	if grassy:
		paint_terrain_grass_block(ground, x0, x1, y_top, y_bot - 2, pal, true, true)
	else:
		paint_terrain_rock_block(ground, x0, x1, y_top, y_bot - 2, pal, true, true)
	# Sculpted underside belly (rows y_bot-1 and y_bot)
	for x in range(x0, x1 + 1):
		var col: int
		if x == x0:
			col = 12
		elif x == x1:
			col = 27
		else:
			col = 14 + (absi(x - x0) % 12)
		ground.set_cell(Vector2i(x, y_bot - 1), SRC_TERRAIN, Vector2i(col, 22 + yo))
		ground.set_cell(Vector2i(x, y_bot), SRC_TERRAIN, Vector2i(col, 23 + yo))
	if add_stalactites and decor != null and x1 - x0 >= 4:
		var sx := x0 + 2
		while sx <= x1 - 3:
			decor.set_cell(Vector2i(sx, y_bot + 1), SRC_TERRAIN, Vector2i(20, 24 + yo))
			decor.set_cell(Vector2i(sx + 1, y_bot + 1), SRC_TERRAIN, Vector2i(21, 24 + yo))
			sx += 5

func paint_terrain_slope_up(ground: TileMapLayer, x0: int, y_base: int, width: int = 3, pal: int = 0, grassy: bool = true, y_bot: int = 32) -> void:
	var yo := terrain_y_off(pal)
	if grassy:
		if width == 1:
			ground.set_cell(Vector2i(x0, y_base - 1), SRC_TERRAIN, Vector2i(25, 13 + yo))
			ground.set_cell(Vector2i(x0, y_base), SRC_TERRAIN, Vector2i(25, 14 + yo))
		elif width == 2:
			for i in range(2):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(22 + i, 14 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(22 + i, 15 + yo))
		else:
			width = 3
			for i in range(3):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(27 + i, 12 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(27 + i, 13 + yo))
	else:
		if width == 1:
			ground.set_cell(Vector2i(x0, y_base - 1), SRC_TERRAIN, Vector2i(32, 3 + yo))
			ground.set_cell(Vector2i(x0, y_base), SRC_TERRAIN, Vector2i(32, 4 + yo))
		elif width == 2:
			for i in range(2):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(29 + i, 4 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(29 + i, 5 + yo))
		else:
			width = 3
			for i in range(3):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(34 + i, 2 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(34 + i, 3 + yo))
	if y_bot >= y_base + 1:
		paint_terrain_fill(ground, x0, x0 + width - 1, y_base + 1, y_bot, pal)

func paint_terrain_slope_down(ground: TileMapLayer, x0: int, y_base: int, width: int = 3, pal: int = 0, grassy: bool = true, y_bot: int = 32) -> void:
	var yo := terrain_y_off(pal)
	if grassy:
		if width == 1:
			ground.set_cell(Vector2i(x0, y_base - 1), SRC_TERRAIN, Vector2i(15, 13 + yo))
			ground.set_cell(Vector2i(x0, y_base), SRC_TERRAIN, Vector2i(15, 14 + yo))
		elif width == 2:
			for i in range(2):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(17 + i, 14 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(17 + i, 15 + yo))
		else:
			width = 3
			for i in range(3):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(11 + i, 12 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(11 + i, 13 + yo))
	else:
		if width == 1:
			ground.set_cell(Vector2i(x0, y_base - 1), SRC_TERRAIN, Vector2i(7, 3 + yo))
			ground.set_cell(Vector2i(x0, y_base), SRC_TERRAIN, Vector2i(7, 4 + yo))
		elif width == 2:
			for i in range(2):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(9 + i, 4 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(9 + i, 5 + yo))
		else:
			width = 3
			for i in range(3):
				ground.set_cell(Vector2i(x0 + i, y_base - 1), SRC_TERRAIN, Vector2i(3 + i, 2 + yo))
				ground.set_cell(Vector2i(x0 + i, y_base), SRC_TERRAIN, Vector2i(3 + i, 3 + yo))
	if y_bot >= y_base + 1:
		paint_terrain_fill(ground, x0, x0 + width - 1, y_base + 1, y_bot, pal)

func paint_terrain_slope_hill(ground: TileMapLayer, x0: int, y_base: int, plateau_w: int = 4, pal: int = 0, y_bot: int = 32) -> void:
	paint_terrain_slope_up(ground, x0, y_base, 3, pal, true, y_bot)
	paint_terrain_grass_block(ground, x0 + 3, x0 + 3 + plateau_w - 1, y_base - 1, y_bot, pal, false, false)
	paint_terrain_slope_down(ground, x0 + 3 + plateau_w, y_base, 3, pal, true, y_bot)

func paint_terrain_bg_cliff(back: TileMapLayer, x0: int, y_top: int, w: int, h: int, pal: int = 0, sculpted_edges: bool = true) -> void:
	# Uses verified Set 2 dark background cliff block (cols 45..82)
	var yo := terrain_y_off(pal)
	for dy in range(h):
		for dx in range(w):
			var pos := Vector2i(x0 + dx, y_top + dy)
			if dy == 0:
				back.set_cell(pos, SRC_TERRAIN, Vector2i(58 + (dx % 12), 4 + yo))
			elif dy == 1 and h > 3:
				back.set_cell(pos, SRC_TERRAIN, Vector2i(58 + (dx % 12), 5 + yo))
			elif dy == h - 1:
				back.set_cell(pos, SRC_TERRAIN, Vector2i(58 + (dx % 12), 23 + yo))
			elif sculpted_edges and dx <= 1 and w >= 6:
				back.set_cell(pos, SRC_TERRAIN, Vector2i(50 + dx, 11 + ((dy - 1) % 8) + yo))
			elif sculpted_edges and dx >= w - 2 and w >= 6:
				back.set_cell(pos, SRC_TERRAIN, Vector2i(77 + (dx - (w - 2)), 11 + ((dy - 1) % 8) + yo))
			else:
				back.set_cell(pos, SRC_TERRAIN, Vector2i(45 + (dx % 2), 7 + (dy % 2) + yo))

func paint_terrain_cave_cutout(back: TileMapLayer, x0: int, y0: int, wide: bool = true, pal: int = 0) -> void:
	# Exact image6.png dark BG cave opening ring (open transparent center shows sky/parallax!)
	var yo := terrain_y_off(pal)
	if wide:
		# 8w x 7h: (66..73, 12..18), open center (68..71, 14..16)
		for dy in range(7):
			for dx in range(8):
				var cx := 66 + dx
				var cy := 12 + dy
				if cx >= 68 and cx <= 71 and cy >= 14 and cy <= 16:
					back.erase_cell(Vector2i(x0 + dx, y0 + dy))
				else:
					back.set_cell(Vector2i(x0 + dx, y0 + dy), SRC_TERRAIN, Vector2i(cx, cy + yo))
	else:
		# 7w x 8h: (55..61, 12..19), open center (57..59, 14..17)
		for dy in range(8):
			for dx in range(7):
				var cx := 55 + dx
				var cy := 12 + dy
				if cx >= 57 and cx <= 59 and cy >= 14 and cy <= 17:
					back.erase_cell(Vector2i(x0 + dx, y0 + dy))
				else:
					back.set_cell(Vector2i(x0 + dx, y0 + dy), SRC_TERRAIN, Vector2i(cx, cy + yo))

func scatter_wildflowers(decor: TileMapLayer, x0: int, x1: int, y_floor: int, pal: int = 0) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		var h: int = absi(x * 13 + y_floor * 7) % 9
		if h == 1 or h == 5:
			# Wildflowers (18..22, 10)
			decor.set_cell(Vector2i(x, y_floor - 1), SRC_TERRAIN, Vector2i(18 + (absi(x) % 5), 10 + yo))
		elif h == 3 or h == 7:
			# Grass tufts (14..27, 9)
			decor.set_cell(Vector2i(x, y_floor - 1), SRC_TERRAIN, Vector2i(14 + (absi(x) % 14), 9 + yo))
		elif h == 2:
			# Lush low tufts (14..17, 11)
			decor.set_cell(Vector2i(x, y_floor - 1), SRC_TERRAIN, Vector2i(14 + (absi(x) % 4), 11 + yo))

func scatter_pebbles(decor: TileMapLayer, x0: int, x1: int, y_floor: int, pal: int = 0) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		var h: int = absi(x * 17 + y_floor * 5) % 8
		if h == 1 or h == 4:
			decor.set_cell(Vector2i(x, y_floor - 1), SRC_TERRAIN, Vector2i(16 + (absi(x) % 7), 2 + yo))
		elif h == 6:
			decor.set_cell(Vector2i(x, y_floor - 1), SRC_TERRAIN, Vector2i(18 + (absi(x) % 2), 4 + yo))

func paint_bone_spikes(decor: TileMapLayer, x0: int, x1: int, y: int, dir: String = "floor", pal: int = 0) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		match dir:
			"ceiling":
				decor.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(40 + (absi(x) % 2), 6 + yo))
			"right_wall":
				decor.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(39, 3 + (absi(y) % 2) + yo))
			"left_wall":
				decor.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(42, 3 + (absi(y) % 2) + yo))
			_:
				decor.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(40 + (absi(x) % 2), 1 + yo))

# ==============================================================================
# SOURCE 1: SET 2 RUINS, MONUMENTAL TWIN-ARCH TEMPLE & ALTARS
# ==============================================================================

func paint_ruins_stone_terrace(ground: TileMapLayer, x0: int, x1: int, y_top: int, y_bot: int = 32, pal: int = 0, cap_left: bool = false, cap_right: bool = false) -> void:
	var yo := terrain_y_off(pal)
	for x in range(x0, x1 + 1):
		if cap_left and x == x0:
			ground.set_cell(Vector2i(x, y_top), SRC_RUINS, Vector2i(18, 2))
			if y_top + 1 <= y_bot:
				ground.set_cell(Vector2i(x, y_top + 1), SRC_RUINS, Vector2i(18, 3))
		elif cap_right and x == x1:
			ground.set_cell(Vector2i(x, y_top), SRC_RUINS, Vector2i(30, 2))
			if y_top + 1 <= y_bot:
				ground.set_cell(Vector2i(x, y_top + 1), SRC_RUINS, Vector2i(30, 3))
		else:
			var col := 23 + (absi(x - x0) % 3)
			ground.set_cell(Vector2i(x, y_top), SRC_RUINS, Vector2i(col, 1))
			if y_top + 1 <= y_bot:
				ground.set_cell(Vector2i(x, y_top + 1), SRC_RUINS, Vector2i(col, 2))
		for y in range(y_top + 2, y_bot + 1):
			ground.set_cell(Vector2i(x, y), SRC_TERRAIN, Vector2i(1 + (absi(x) % 2), 6 + (absi(y) % 2) + yo))

func paint_ruins_thin_platform(ground: TileMapLayer, x0: int, w: int, y: int) -> void:
	# One-way carved stone lintel slab (1..5, 3) — ideal for aerial temple jumping stones
	for dx in range(w):
		var col: int
		if dx == 0:
			col = 1
		elif dx == w - 1:
			col = 5
		else:
			col = 2 + ((dx - 1) % 3)
		ground.set_cell(Vector2i(x0 + dx, y), SRC_RUINS, Vector2i(col, 3))

func paint_ruins_stair_up(ground: TileMapLayer, x0: int, y_base: int, pal: int = 0, y_bot: int = 32) -> void:
	ground.set_cell(Vector2i(x0, y_base - 1), SRC_RUINS, Vector2i(20, 1))
	ground.set_cell(Vector2i(x0 + 1, y_base - 1), SRC_RUINS, Vector2i(21, 1))
	ground.set_cell(Vector2i(x0, y_base), SRC_RUINS, Vector2i(20, 2))
	ground.set_cell(Vector2i(x0 + 1, y_base), SRC_RUINS, Vector2i(21, 2))
	if y_bot >= y_base + 1:
		paint_terrain_fill(ground, x0, x0 + 1, y_base + 1, y_bot, pal)

func paint_ruins_stair_down(ground: TileMapLayer, x0: int, y_base: int, pal: int = 0, y_bot: int = 32) -> void:
	ground.set_cell(Vector2i(x0, y_base - 1), SRC_RUINS, Vector2i(27, 1))
	ground.set_cell(Vector2i(x0 + 1, y_base - 1), SRC_RUINS, Vector2i(28, 1))
	ground.set_cell(Vector2i(x0, y_base), SRC_RUINS, Vector2i(27, 2))
	ground.set_cell(Vector2i(x0 + 1, y_base), SRC_RUINS, Vector2i(28, 2))
	if y_bot >= y_base + 1:
		paint_terrain_fill(ground, x0, x0 + 1, y_base + 1, y_bot, pal)

func paint_ruins_wood_bridge(ground: TileMapLayer, back: TileMapLayer, x0: int, x1: int, y: int, y_bottom: int, post_xs: Array = []) -> void:
	var posts: Array = post_xs.duplicate()
	if posts.is_empty():
		posts = [x0 + 2, x1 - 2] if (x1 - x0) >= 6 else [x0 + (x1 - x0) / 2]
	for x in range(x0, x1 + 1):
		var col: int = 3 if posts.has(x) else (1 + ((x - x0) % 5))
		ground.set_cell(Vector2i(x, y), SRC_RUINS, Vector2i(col, 6))
	for px_v in posts:
		var px: int = int(px_v)
		for py in range(y + 1, y_bottom):
			if py == y_bottom - 1:
				back.set_cell(Vector2i(px, py), SRC_RUINS, Vector2i(3, 9))
			else:
				back.set_cell(Vector2i(px, py), SRC_RUINS, Vector2i(3, 7 + ((py - y - 1) % 2)))

func paint_ruins_twin_temple(back_wall: TileMapLayer, back_decor: TileMapLayer, tx0: int, fy: int, root_for_torches: Node2D = null) -> void:
	# 100% Pixel-Verified image5.png Monumental Twin-Arch Temple (18w x 18h above floor fy)
	# 1. Three Tall Spires on back_wall (behind roof cornices)
	var spire_specs: Array = [
		[tx0 + 3, fy - 18], # Left spire
		[tx0 + 8, fy - 17], # Center spire (1 tile lower, exact image5.png!)
		[tx0 + 13, fy - 18] # Right spire
	]
	for sp in spire_specs:
		var sx: int = sp[0]
		var sy: int = sp[1]
		# Dark slate finial rows 0..2: pair right-horn (27) + left-horn (20)
		for dy in range(3):
			back_wall.set_cell(Vector2i(sx, sy + dy), SRC_RUINS, Vector2i(27, 24 + dy))
			back_wall.set_cell(Vector2i(sx + 1, sy + dy), SRC_RUINS, Vector2i(20, 24 + dy))
		# Warm cracked stone shaft rows 3..6: (8..9, 19..22)
		for dy in range(4):
			back_wall.set_cell(Vector2i(sx, sy + 3 + dy), SRC_RUINS, Vector2i(8, 19 + dy))
			back_wall.set_cell(Vector2i(sx + 1, sy + 3 + dy), SRC_RUINS, Vector2i(9, 19 + dy))

	# 2. Two Sweeping Horned Roof Cornices on back_decor (each 8w x 3h, rows fy-13..fy-11)
	for cx0 in [tx0, tx0 + 10]:
		back_decor.set_cell(Vector2i(cx0 + 0, fy - 13), SRC_RUINS, Vector2i(3, 24))
		back_decor.set_cell(Vector2i(cx0 + 7, fy - 13), SRC_RUINS, Vector2i(10, 24))
		for i in range(3):
			back_decor.set_cell(Vector2i(cx0 + i, fy - 12), SRC_RUINS, Vector2i(3 + i, 25))
			back_decor.set_cell(Vector2i(cx0 + 5 + i, fy - 12), SRC_RUINS, Vector2i(8 + i, 25))
		for i in range(8):
			back_decor.set_cell(Vector2i(cx0 + i, fy - 11), SRC_RUINS, Vector2i(3 + i, 26))

	# 3. Entablature Frieze Beam (fy-10) + 5w cracked peach lintels
	for dx in range(18):
		back_decor.set_cell(Vector2i(tx0 + dx, fy - 10), SRC_RUINS, Vector2i(6 + (dx % 5), 1))
	for lx0 in [tx0 + 2, tx0 + 11]:
		for dx in range(5):
			back_decor.set_cell(Vector2i(lx0 + dx, fy - 10), SRC_RUINS, Vector2i(1 + dx, 3))

	# 4. Twin 6-Tile Sweeping Arches (ax0 = tx0+2 & tx0+10, rows fy-9..fy-7)
	var arch_top_cols: Array[int] = [3, 4, 5, 8, 9, 10]
	for ax0 in [tx0 + 2, tx0 + 10]:
		for i in range(6):
			back_decor.set_cell(Vector2i(ax0 + i, fy - 9), SRC_RUINS, Vector2i(arch_top_cols[i], 11))
		back_decor.set_cell(Vector2i(ax0 + 0, fy - 8), SRC_RUINS, Vector2i(3, 12))
		back_decor.set_cell(Vector2i(ax0 + 1, fy - 8), SRC_RUINS, Vector2i(4, 12))
		back_decor.set_cell(Vector2i(ax0 + 4, fy - 8), SRC_RUINS, Vector2i(9, 12))
		back_decor.set_cell(Vector2i(ax0 + 5, fy - 8), SRC_RUINS, Vector2i(10, 12))
		back_decor.set_cell(Vector2i(ax0 + 0, fy - 7), SRC_RUINS, Vector2i(3, 13))
		back_decor.set_cell(Vector2i(ax0 + 5, fy - 7), SRC_RUINS, Vector2i(10, 13))

	# 5. Three Flared Pillars (px0 = tx0, tx0+8, tx0+16, rows fy-9..fy-1)
	for px0 in [tx0, tx0 + 8, tx0 + 16]:
		for dy in range(2):
			back_decor.set_cell(Vector2i(px0, fy - 9 + dy), SRC_RUINS, Vector2i(4, 14 + dy))
			back_decor.set_cell(Vector2i(px0 + 1, fy - 9 + dy), SRC_RUINS, Vector2i(5, 14 + dy))
		back_decor.set_cell(Vector2i(px0, fy - 7), SRC_RUINS, Vector2i(1, 3))
		back_decor.set_cell(Vector2i(px0 + 1, fy - 7), SRC_RUINS, Vector2i(2, 3))
		# 4-tile flared capital (3..6, 17) at px0-1..px0+2
		for i in range(4):
			back_decor.set_cell(Vector2i(px0 - 1 + i, fy - 6), SRC_RUINS, Vector2i(3 + i, 17))
		# Shaft & runic plinth base fy-5..fy-1 -> rows 18..22
		for dy in range(5):
			back_decor.set_cell(Vector2i(px0, fy - 5 + dy), SRC_RUINS, Vector2i(4, 18 + dy))
			back_decor.set_cell(Vector2i(px0 + 1, fy - 5 + dy), SRC_RUINS, Vector2i(5, 18 + dy))

	# 6. Skull-Rune Balustrade Parapets (bx0 = tx0+2 & tx0+10, rows fy-2..fy-1)
	var para_top: Array[int] = [0, 1, 4, 4, 7, 8]
	var para_bot: Array[int] = [0, 1, 2, 1, 2, 6]
	for bx0 in [tx0 + 2, tx0 + 10]:
		for i in range(6):
			back_decor.set_cell(Vector2i(bx0 + i, fy - 2), SRC_RUINS, Vector2i(para_top[i], 28))
			back_decor.set_cell(Vector2i(bx0 + i, fy - 1), SRC_RUINS, Vector2i(para_bot[i], 30))

	# 7. Optional 4 Angled Blue Torches (outer shoulders & inner arch springings)
	if root_for_torches != null:
		add_anim_prop(root_for_torches, "torch_blue", float(tx0 - 0.3), float(fy - 9.0), false)
		add_anim_prop(root_for_torches, "torch_blue_angled", float(tx0 + 18.3), float(fy - 9.0), false)
		add_anim_prop(root_for_torches, "torch_blue_angled", float(tx0 + 2.3), float(fy - 6.0), false)
		add_anim_prop(root_for_torches, "torch_blue", float(tx0 + 15.7), float(fy - 6.0), false)

func paint_ruins_winged_altar(back_decor: TileMapLayer, px0: int, fy: int) -> void:
	# Exact image4.png Winged Horned Altar Monument (8w x 9h above fy, centered on 2w pillar px0..px0+1)
	back_decor.set_cell(Vector2i(px0, fy - 9), SRC_RUINS, Vector2i(3, 24))
	back_decor.set_cell(Vector2i(px0 + 1, fy - 9), SRC_RUINS, Vector2i(10, 24))

	back_decor.set_cell(Vector2i(px0 - 1, fy - 8), SRC_RUINS, Vector2i(4, 1))
	back_decor.set_cell(Vector2i(px0, fy - 8), SRC_RUINS, Vector2i(3, 25))
	back_decor.set_cell(Vector2i(px0 + 1, fy - 8), SRC_RUINS, Vector2i(10, 25))
	back_decor.set_cell(Vector2i(px0 + 2, fy - 8), SRC_RUINS, Vector2i(4, 1))

	var wing_tiles: Array[Vector2i] = [
		Vector2i(12, 15), Vector2i(13, 15), Vector2i(14, 15),
		Vector2i(3, 26), Vector2i(10, 26),
		Vector2i(0, 15), Vector2i(1, 15), Vector2i(2, 15)
	]
	for i in range(8):
		back_decor.set_cell(Vector2i(px0 - 3 + i, fy - 7), SRC_RUINS, wing_tiles[i])

	for i in range(4):
		back_decor.set_cell(Vector2i(px0 - 1 + i, fy - 6), SRC_RUINS, Vector2i(3 + i, 17))

	back_decor.set_cell(Vector2i(px0, fy - 5), SRC_RUINS, Vector2i(1, 1))
	back_decor.set_cell(Vector2i(px0 + 1, fy - 5), SRC_RUINS, Vector2i(2, 1))
	for dy in range(4):
		back_decor.set_cell(Vector2i(px0, fy - 4 + dy), SRC_RUINS, Vector2i(4, 19 + dy))
		back_decor.set_cell(Vector2i(px0 + 1, fy - 4 + dy), SRC_RUINS, Vector2i(5, 19 + dy))

func paint_ruins_obelisk(back: TileMapLayer, x0: int, fy: int, dark_slate: bool = false, with_finial: bool = false) -> void:
	var sx: int = 25 if dark_slate else 8
	for dy in range(4):
		for dx in range(2):
			back.set_cell(Vector2i(x0 + dx, fy - 4 + dy), SRC_RUINS, Vector2i(sx + dx, 19 + dy))
	if with_finial:
		var r_col: int = 27 if dark_slate else 10
		var l_col: int = 20 if dark_slate else 3
		for dy in range(3):
			back.set_cell(Vector2i(x0, fy - 7 + dy), SRC_RUINS, Vector2i(r_col, 24 + dy))
			back.set_cell(Vector2i(x0 + 1, fy - 7 + dy), SRC_RUINS, Vector2i(l_col, 24 + dy))

func paint_ruins_parapet(back: TileMapLayer, x0: int, x1: int, fy: int, dark_slate: bool = false) -> void:
	var base_x: int = 17 if dark_slate else 0
	var top_pat: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8]
	var bot_pat: Array[int] = [0, 1, 2, 3, 4, 5, 6]
	for x in range(x0, x1 + 1):
		var i := x - x0
		var tc: int = 0 if x == x0 else (8 if x == x1 else top_pat[1 + (i % 7)])
		var bc: int = 0 if x == x0 else (6 if x == x1 else bot_pat[1 + (i % 5)])
		back.set_cell(Vector2i(x, fy - 2), SRC_RUINS, Vector2i(base_x + tc, 28))
		back.set_cell(Vector2i(x, fy - 1), SRC_RUINS, Vector2i(base_x + bc, 30))

# ==============================================================================
# SOURCE 2: SET 1 CASTLE, CATHEDRAL & DUNGEON STAMPS (VERIFIED SUB-BLOCK OFFSETS!)
# ==============================================================================

func paint_castle_fill(layer: TileMapLayer, x0: int, x1: int, y0: int, y1: int, pal: int = 0) -> void:
	var off := castle_left_off(pal)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			layer.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(2 + (absi(x) % 2) + off.x, 9 + (absi(y) % 2) + off.y))

func paint_castle_floor(ground: TileMapLayer, x0: int, x1: int, y_top: int, y_bot: int = 32, pal: int = 0, flush: bool = false) -> void:
	var off := castle_left_off(pal)
	for x in range(x0, x1 + 1):
		if flush:
			var col := 12 + (absi(x - x0) % 11) # 12..22
			ground.set_cell(Vector2i(x, y_top), SRC_CASTLE, Vector2i(col + off.x, 17 + off.y))
			if y_top + 1 <= y_bot:
				ground.set_cell(Vector2i(x, y_top + 1), SRC_CASTLE, Vector2i(col + off.x, 18 + off.y))
		else:
			var col := 14 + (absi(x - x0) % 14) # 14..27 seamless
			ground.set_cell(Vector2i(x, y_top), SRC_CASTLE, Vector2i(col + off.x, 20 + off.y))
			if y_top + 1 <= y_bot:
				ground.set_cell(Vector2i(x, y_top + 1), SRC_CASTLE, Vector2i(col + off.x, 21 + off.y))
		for y in range(y_top + 2, y_bot + 1):
			ground.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(2 + (absi(x) % 2) + off.x, 9 + (absi(y) % 2) + off.y))

func paint_castle_culvert(ground: TileMapLayer, x0: int, y_floor: int, pal: int = 0) -> void:
	# Circular culvert arch under floor (y_floor+1..y_floor+2). In Pal 1, becomes iron-grated sewer!
	# Paints opaque black fill behind the 2x2 arch on BackWallLayer so parallax sky/trees never leak through.
	var off := castle_left_off(pal)
	var back_wall: TileMapLayer = null
	if ground.get_parent() != null:
		back_wall = ground.get_parent().get_node_or_null("BackWallLayer") as TileMapLayer
	for dy in range(2):
		for dx in range(2):
			var cell := Vector2i(x0 + dx, y_floor + 1 + dy)
			if back_wall != null:
				back_wall.set_cell(cell, SRC_CASTLE, Vector2i(2 + (absi(cell.x) % 2) + off.x, 9 + (absi(cell.y) % 2) + off.y))
			ground.set_cell(cell, SRC_CASTLE, Vector2i(28 + dx + off.x, 17 + dy + off.y))

func paint_castle_ceiling(ground: TileMapLayer, x0: int, x1: int, y_top: int, y_bot: int, pal: int = 0, deep_soffit: bool = false) -> void:
	var off := castle_left_off(pal)
	var r0: int = 6 if deep_soffit else 3
	var r1: int = 7 if deep_soffit else 4
	for x in range(x0, x1 + 1):
		var col := 14 + (absi(x - x0) % 10) # 14..23
		for y in range(y_top, y_bot - 1):
			ground.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(2 + (absi(x) % 2) + off.x, 9 + (absi(y) % 2) + off.y))
		if y_bot - 1 >= y_top:
			ground.set_cell(Vector2i(x, y_bot - 1), SRC_CASTLE, Vector2i(col + off.x, r0 + off.y))
		ground.set_cell(Vector2i(x, y_bot), SRC_CASTLE, Vector2i(col + off.x, r1 + off.y))

func paint_castle_sloped_ceiling_left(ground: TileMapLayer, x0: int, y_top: int, pal: int = 0, steep: bool = false) -> void:
	var off := castle_left_off(pal)
	if steep:
		# 4w x 4h steep 45-deg bevel (9..12, 3..6)
		for dy in range(4):
			for dx in range(4):
				ground.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(9 + dx + off.x, 3 + dy + off.y))
	else:
		# 6w x 4h shallow 2:1 slope (2..7, 3..6)
		for dy in range(4):
			for dx in range(6):
				ground.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(2 + dx + off.x, 3 + dy + off.y))

func paint_castle_sloped_ceiling_right(ground: TileMapLayer, x0: int, y_top: int, pal: int = 0, steep: bool = false) -> void:
	var off := castle_left_off(pal)
	if steep:
		# 4w x 4h steep 45-deg bevel (29..32, 3..6)
		for dy in range(4):
			for dx in range(4):
				ground.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(29 + dx + off.x, 3 + dy + off.y))
	else:
		# 6w x 4h shallow 2:1 slope (34..39, 3..6)
		for dy in range(4):
			for dx in range(6):
				ground.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(34 + dx + off.x, 3 + dy + off.y))

func paint_castle_wall_block(ground: TileMapLayer, x0: int, x1: int, y0: int, y1: int, pal: int = 0) -> void:
	var off := castle_left_off(pal)
	for y in range(y0, y1 + 1):
		var row := 11 + ((y - y0) % 8) # 11..18 verified vertical wall stretch
		for x in range(x0, x1 + 1):
			if x == x0:
				ground.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(31 + off.x, row + off.y))
			elif x == x1:
				ground.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(10 + off.x, row + off.y))
			else:
				ground.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(2 + (absi(x) % 2) + off.x, 9 + (absi(y) % 2) + off.y))

func paint_castle_ramp_up(ground: TileMapLayer, x0: int, y_base: int, pal: int = 0, steep_45: bool = false, y_bot: int = 32) -> void:
	var off := castle_left_off(pal)
	if steep_45:
		ground.set_cell(Vector2i(x0, y_base - 1), SRC_CASTLE, Vector2i(3 + off.x, 19 + off.y))
		ground.set_cell(Vector2i(x0 + 1, y_base - 2), SRC_CASTLE, Vector2i(4 + off.x, 18 + off.y))
		ground.set_cell(Vector2i(x0 + 1, y_base - 1), SRC_CASTLE, Vector2i(4 + off.x, 19 + off.y))
		for dx in range(2):
			ground.set_cell(Vector2i(x0 + dx, y_base), SRC_CASTLE, Vector2i(3 + dx + off.x, 20 + off.y))
			ground.set_cell(Vector2i(x0 + dx, y_base + 1), SRC_CASTLE, Vector2i(3 + dx + off.x, 21 + off.y))
	else:
		for dx in range(2):
			ground.set_cell(Vector2i(x0 + dx, y_base - 1), SRC_CASTLE, Vector2i(6 + dx + off.x, 19 + off.y))
			ground.set_cell(Vector2i(x0 + dx, y_base), SRC_CASTLE, Vector2i(6 + dx + off.x, 20 + off.y))
			ground.set_cell(Vector2i(x0 + dx, y_base + 1), SRC_CASTLE, Vector2i(6 + dx + off.x, 21 + off.y))
	if y_bot >= y_base + 2:
		paint_castle_fill(ground, x0, x0 + 1, y_base + 2, y_bot, pal)

func paint_castle_ramp_down(ground: TileMapLayer, x0: int, y_base: int, pal: int = 0, steep_45: bool = false, y_bot: int = 32) -> void:
	var off := castle_left_off(pal)
	if steep_45:
		ground.set_cell(Vector2i(x0, y_base - 2), SRC_CASTLE, Vector2i(37 + off.x, 18 + off.y))
		ground.set_cell(Vector2i(x0, y_base - 1), SRC_CASTLE, Vector2i(37 + off.x, 19 + off.y))
		ground.set_cell(Vector2i(x0 + 1, y_base - 1), SRC_CASTLE, Vector2i(38 + off.x, 19 + off.y))
		for dx in range(2):
			ground.set_cell(Vector2i(x0 + dx, y_base), SRC_CASTLE, Vector2i(37 + dx + off.x, 20 + off.y))
			ground.set_cell(Vector2i(x0 + dx, y_base + 1), SRC_CASTLE, Vector2i(37 + dx + off.x, 21 + off.y))
	else:
		for dx in range(2):
			ground.set_cell(Vector2i(x0 + dx, y_base - 1), SRC_CASTLE, Vector2i(34 + dx + off.x, 19 + off.y))
			ground.set_cell(Vector2i(x0 + dx, y_base), SRC_CASTLE, Vector2i(34 + dx + off.x, 20 + off.y))
			ground.set_cell(Vector2i(x0 + dx, y_base + 1), SRC_CASTLE, Vector2i(34 + dx + off.x, 21 + off.y))
	if y_bot >= y_base + 2:
		paint_castle_fill(ground, x0, x0 + 1, y_base + 2, y_bot, pal)

func paint_castle_stairs_45_up(ground: TileMapLayer, x0: int, y_base: int, steps: int = 3, pal: int = 0, solid_underside: bool = false) -> void:
	# 45-degree stairs rising UP-RIGHT starting from bottom step (x0, y_base - 1)
	var off := castle_left_off(pal)
	for i in range(steps):
		var sx := x0 + i
		var sy := y_base - 1 - i
		var pat: int = i % 3
		if pat == 0:
			ground.set_cell(Vector2i(sx, sy), SRC_CASTLE, Vector2i(5 + off.x, 16 + off.y))
		elif pat == 1:
			ground.set_cell(Vector2i(sx, sy), SRC_CASTLE, Vector2i(6 + off.x, 15 + off.y))
			ground.set_cell(Vector2i(sx, sy + 1), SRC_CASTLE, Vector2i(6 + off.x, 16 + off.y))
		else:
			ground.set_cell(Vector2i(sx, sy), SRC_CASTLE, Vector2i(7 + off.x, 14 + off.y))
			ground.set_cell(Vector2i(sx, sy + 1), SRC_CASTLE, Vector2i(7 + off.x, 15 + off.y))
	if solid_underside and steps >= 3:
		# Exact image3.png sloped stone ceiling bevel directly beneath the stairs
		for dy in range(3):
			for dx in range(3):
				ground.set_cell(Vector2i(x0 + 1 + dx, y_base - 2 + dy), SRC_CASTLE, Vector2i(10 + dx + off.x, 4 + dy + off.y))

func paint_castle_stairs_45_down(ground: TileMapLayer, x0: int, y_top: int, steps: int = 3, pal: int = 0) -> void:
	# 45-degree stairs descending DOWN-RIGHT starting from top step (x0, y_top)
	var off := castle_left_off(pal)
	for i in range(steps):
		var sx := x0 + i
		var sy := y_top + i
		var pat: int = i % 3
		if pat == 0:
			ground.set_cell(Vector2i(sx, sy), SRC_CASTLE, Vector2i(34 + off.x, 14 + off.y))
			ground.set_cell(Vector2i(sx, sy + 1), SRC_CASTLE, Vector2i(34 + off.x, 15 + off.y))
		elif pat == 1:
			ground.set_cell(Vector2i(sx, sy), SRC_CASTLE, Vector2i(35 + off.x, 15 + off.y))
			ground.set_cell(Vector2i(sx, sy + 1), SRC_CASTLE, Vector2i(35 + off.x, 16 + off.y))
		else:
			ground.set_cell(Vector2i(sx, sy), SRC_CASTLE, Vector2i(36 + off.x, 16 + off.y))

func paint_castle_corbel_ledge(ground: TileMapLayer, back_decor: TileMapLayer, x0: int, w: int, y: int, pal: int = 0, anchor: String = "floating") -> void:
	# One-way corbelled stone ledge (row 12 = one-way solid, row 13 = non-solid decorative bracket)
	var off := castle_left_off(pal)
	if anchor == "left":
		for dx in range(w):
			var col: int = 12 if dx == 0 else (14 if dx == w - 1 else 13)
			ground.set_cell(Vector2i(x0 + dx, y), SRC_CASTLE, Vector2i(col + off.x, 12 + off.y))
		if back_decor != null:
			back_decor.set_cell(Vector2i(x0, y + 1), SRC_CASTLE, Vector2i(12 + off.x, 13 + off.y))
			if w >= 2:
				back_decor.set_cell(Vector2i(x0 + 1, y + 1), SRC_CASTLE, Vector2i(13 + off.x, 13 + off.y))
	elif anchor == "right":
		for dx in range(w):
			var col: int = 21 if dx == 0 else (23 if dx == w - 1 else 22)
			ground.set_cell(Vector2i(x0 + dx, y), SRC_CASTLE, Vector2i(col + off.x, 12 + off.y))
		if back_decor != null:
			if w >= 2:
				back_decor.set_cell(Vector2i(x0 + w - 2, y + 1), SRC_CASTLE, Vector2i(22 + off.x, 13 + off.y))
			back_decor.set_cell(Vector2i(x0 + w - 1, y + 1), SRC_CASTLE, Vector2i(23 + off.x, 13 + off.y))
	else:
		if w == 1:
			ground.set_cell(Vector2i(x0, y), SRC_CASTLE, Vector2i(19 + off.x, 12 + off.y))
		else:
			for dx in range(w):
				var col: int = 16 if (dx % 2 == 0) else 17
				ground.set_cell(Vector2i(x0 + dx, y), SRC_CASTLE, Vector2i(col + off.x, 12 + off.y))

func paint_castle_bridge_deck(ground: TileMapLayer, x0: int, x1: int, y: int, pal: int = 0) -> void:
	# Mid Bridge verified offset: (0,0), (+1,+24), (+1,+49), top row 3 + sub row 4
	var off := castle_mid_off(pal)
	for x in range(x0, x1 + 1):
		var col := 50 + (absi(x - x0) % 2)
		ground.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(col + off.x, 3 + off.y))
		ground.set_cell(Vector2i(x, y + 1), SRC_CASTLE, Vector2i(col + off.x, 4 + off.y))

func paint_castle_fluted_column(back: TileMapLayer, x0: int, y_top: int, y_bot: int, pal: int = 0) -> void:
	# Grand Tall 2w Fluted Column: cap (51..52, 7), upper (8..9), shaft (10..15), base (16..17) + mid_off
	var off := castle_mid_off(pal)
	for y in range(y_top, y_bot + 1):
		var ay: int
		if y == y_top:
			ay = 7
		elif y == y_top + 1:
			ay = 8
		elif y == y_top + 2 and y < y_bot - 1:
			ay = 9
		elif y == y_bot:
			ay = 17
		elif y == y_bot - 1:
			ay = 16
		else:
			ay = 10 + ((y - y_top) % 6)
		back.set_cell(Vector2i(x0, y), SRC_CASTLE, Vector2i(51 + off.x, ay + off.y))
		back.set_cell(Vector2i(x0 + 1, y), SRC_CASTLE, Vector2i(52 + off.x, ay + off.y))

func paint_castle_buttress(back: TileMapLayer, x: int, y_top: int, y_bot: int, is_right: bool = false, pal: int = 0) -> void:
	var off := castle_mid_off(pal)
	var col: int = (62 if is_right else 42) + off.x
	back.set_cell(Vector2i(x, y_top), SRC_CASTLE, Vector2i(col, 4 + off.y))
	for y in range(y_top + 1, y_bot + 1):
		back.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(col, 7 + ((y - y_top - 1) % 9) + off.y))

func paint_castle_masonry(back: TileMapLayer, x0: int, x1: int, y0: int, y1: int, pal: int = 0, crimson_underlit: bool = false) -> void:
	var pi := castle_pal_idx(pal)
	if crimson_underlit and pi == 2:
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				back.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(68 + (absi(x - x0) % 6), 64 + (absi(y - y0) % 8)))
		return
	var my := CASTLE_MASONRY_Y[pi]
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			back.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(72 + (absi(x - x0) % 9), 6 + (absi(y - y0) % 5) + my))

func paint_castle_wall_alcove(back: TileMapLayer, x0: int, y_top: int, pal: int = 0) -> void:
	var my := castle_masonry_y(pal)
	for dy in range(7):
		for dx in range(3):
			back.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(68 + dx, 5 + dy + my))

func paint_castle_ceiling_trim(back: TileMapLayer, x0: int, x1: int, y: int, pal: int = 0) -> void:
	var my := castle_masonry_y(pal)
	for x in range(x0, x1 + 1):
		back.set_cell(Vector2i(x, y), SRC_CASTLE, Vector2i(72 + (absi(x - x0) % 7), 13 + my))

func paint_castle_baseboard(back_decor: TileMapLayer, x0: int, x1: int, y_floor: int, pal: int = 0, runic: bool = false) -> void:
	var pi := castle_pal_idx(pal)
	for x in range(x0, x1 + 1):
		var i := absi(x - x0)
		if pi == 0:
			var col := 92 + (i % (6 if runic else 5))
			back_decor.set_cell(Vector2i(x, y_floor - 1), SRC_CASTLE, Vector2i(col, 15 if runic else 13))
		elif pi == 1:
			var col := 92 + (i % (6 if runic else 5))
			back_decor.set_cell(Vector2i(x, y_floor - 1), SRC_CASTLE, Vector2i(col, 41 if runic else 39))
		else:
			back_decor.set_cell(Vector2i(x, y_floor - 1), SRC_CASTLE, Vector2i(93 + (i % 5), 64))

func paint_castle_gothic_window(back_wall: TileMapLayer, x0: int, y_bottom: int, include_pier: bool = true) -> void:
	# Exact image2.png 5w x 8h Tall Gothic Arched Window Bay (Pal 0 68..72, 15..22 — blends with Pal 0 & Pal 2!)
	# Center cols x0+1..x0+2 on rows y_bottom-4..y_bottom-2 are ERASED so crimson dusk citadel glows through!
	var y_top := y_bottom - 7
	# Top frieze rows 15..16 (y_top..y_top+1)
	for dy in range(2):
		for dx in range(3):
			back_wall.set_cell(Vector2i(x0 + 1 + dx, y_top + dy), SRC_CASTLE, Vector2i(69 + dx, 15 + dy))
	# Arch crown row 17 (y_top+2)
	for dx in range(4):
		back_wall.set_cell(Vector2i(x0 + dx, y_top + 2), SRC_CASTLE, Vector2i(68 + dx, 17))
	# Open window sides rows 18..20 (y_top+3..y_top+5): frame on x0 & x0+3, CLEAR x0+1..x0+2 for sky!
	for dy in range(3):
		var ay: int = 18 + (dy if dy < 2 else 1)
		back_wall.set_cell(Vector2i(x0, y_top + 3 + dy), SRC_CASTLE, Vector2i(68, ay))
		back_wall.erase_cell(Vector2i(x0 + 1, y_top + 3 + dy))
		back_wall.erase_cell(Vector2i(x0 + 2, y_top + 3 + dy))
		back_wall.set_cell(Vector2i(x0 + 3, y_top + 3 + dy), SRC_CASTLE, Vector2i(71, ay))
	# Window sill rows 21..22 (y_top+6..y_top+7)
	for dy in range(2):
		for dx in range(4):
			back_wall.set_cell(Vector2i(x0 + dx, y_top + 6 + dy), SRC_CASTLE, Vector2i(68 + dx, 21 + dy))
	# Optional separating pier column (col 72, rows 18..22)
	if include_pier:
		for dy in range(5):
			back_wall.set_cell(Vector2i(x0 + 4, y_top + 3 + dy), SRC_CASTLE, Vector2i(72, 18 + dy))

func paint_castle_study_window(back_wall: TileMapLayer, x0: int, y_bottom: int) -> void:
	# Exact image.png 4w x 4h Study Arched Window (92..95, 6..9), clearing center 2x2 for sky!
	var y_top := y_bottom - 3
	for dy in range(4):
		for dx in range(4):
			if (dx == 1 or dx == 2) and (dy == 1 or dy == 2):
				back_wall.erase_cell(Vector2i(x0 + dx, y_top + dy))
			else:
				back_wall.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(92 + dx, 6 + dy))

func paint_castle_battlements(back_wall: TileMapLayer, x0: int, x1: int, y_base: int) -> void:
	# Exact image1.png Crenellated Battlements (merlons 87..91, 3..4 + finial 91,2 + base 92..95, 11)
	for x in range(x0, x1 + 1):
		var i := absi(x - x0)
		var m := i % 5
		back_wall.set_cell(Vector2i(x, y_base), SRC_CASTLE, Vector2i(92 + (i % 4), 11))
		back_wall.set_cell(Vector2i(x, y_base - 1), SRC_CASTLE, Vector2i(87 + m, 4))
		back_wall.set_cell(Vector2i(x, y_base - 2), SRC_CASTLE, Vector2i(87 + m, 3))
		if m == 4:
			back_wall.set_cell(Vector2i(x, y_base - 3), SRC_CASTLE, Vector2i(91, 2))

func paint_castle_pilaster(back_decor: TileMapLayer, x0: int, y_top: int, y_bot: int, pal: int = 0, plaque: String = "none") -> void:
	var pi := castle_pal_idx(pal)
	var px: int = 90 if pi == 2 else 89
	var sy: int = 9 if pi == 0 else (35 if pi == 1 else 60)
	for y in range(y_top, y_bot + 1):
		var row := sy + ((y - y_top) % 5)
		back_decor.set_cell(Vector2i(x0, y), SRC_CASTLE, Vector2i(px, row))
		back_decor.set_cell(Vector2i(x0 + 1, y), SRC_CASTLE, Vector2i(px + 1, row))
	if plaque != "none" and y_bot - y_top >= 3:
		var mid_y := y_top + (y_bot - y_top) / 2 - 1
		var py: int
		if plaque == "sword":
			py = 6 if pi == 0 else (32 if pi == 1 else 57)
		else: # "skull"
			py = 15 if pi == 0 else (41 if pi == 1 else 66)
		for dy in range(2):
			back_decor.set_cell(Vector2i(x0, mid_y + dy), SRC_CASTLE, Vector2i(px, py + dy))
			back_decor.set_cell(Vector2i(x0 + 1, mid_y + dy), SRC_CASTLE, Vector2i(px + 1, py + dy))

func paint_castle_barred_window(back_decor: TileMapLayer, x0: int, y_top: int, pal: int = 0) -> void:
	var pi := castle_pal_idx(pal)
	var bx: int = 98 if pi == 2 else 97
	var by: int = 7 if pi == 0 else (33 if pi == 1 else 58)
	for dy in range(3):
		for dx in range(2):
			back_decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_CASTLE, Vector2i(bx + dx, by + dy))

func paint_castle_ceiling_grate(back_decor: TileMapLayer, x: int, y_top: int, pal: int = 1) -> void:
	var pi := castle_pal_idx(pal)
	var gx: int = 96 if pi == 2 else 95
	var gy: int = 54 if pi == 2 else 29
	back_decor.set_cell(Vector2i(x, y_top), SRC_CASTLE, Vector2i(gx, gy))
	back_decor.set_cell(Vector2i(x, y_top + 1), SRC_CASTLE, Vector2i(gx, gy + 1))

func paint_castle_wall_vent(back_decor: TileMapLayer, x: int, y_top: int, pal: int = 1) -> void:
	var pi := castle_pal_idx(pal)
	var vx: int = 98 if pi == 2 else 97
	var vy: int = 54 if pi == 2 else 29
	back_decor.set_cell(Vector2i(x, y_top), SRC_CASTLE, Vector2i(vx, vy))
	back_decor.set_cell(Vector2i(x, y_top + 1), SRC_CASTLE, Vector2i(vx, vy + 1))

func paint_castle_prison_door(back_decor: TileMapLayer, x0: int, y_floor: int, pal: int = 1) -> void:
	# 2w x 3h iron prison door sitting on y_floor (image3.png)
	var pi := castle_pal_idx(pal)
	var dx0: int = 100 if pi == 2 else 99
	var dy0: int = 54 if pi == 2 else 29
	for dy in range(3):
		for dx in range(2):
			back_decor.set_cell(Vector2i(x0 + dx, y_floor - 3 + dy), SRC_CASTLE, Vector2i(dx0 + dx, dy0 + dy))

# --- Shared Wood Cantilevers, Balustrades & Timber Scaffolding (NO palette offset) ---

func paint_wood_cantilever(ground: TileMapLayer, back_decor: TileMapLayer, x0: int, w: int, y: int, anchor: String = "span") -> void:
	# One-way cantilevered wood deck (row 3) + non-solid diagonal brace (row 4)
	if anchor == "left":
		for dx in range(w):
			var col: int = 121 if dx == 0 else (124 if dx == w - 1 else (122 + (dx % 2)))
			ground.set_cell(Vector2i(x0 + dx, y), SRC_CASTLE, Vector2i(col, 3))
		if back_decor != null:
			back_decor.set_cell(Vector2i(x0, y + 1), SRC_CASTLE, Vector2i(121, 4))
	elif anchor == "right":
		for dx in range(w):
			var col: int = 116 if dx == 0 else (119 if dx == w - 1 else (117 + (dx % 2)))
			ground.set_cell(Vector2i(x0 + dx, y), SRC_CASTLE, Vector2i(col, 3))
		if back_decor != null:
			back_decor.set_cell(Vector2i(x0 + w - 1, y + 1), SRC_CASTLE, Vector2i(119, 4))
	else:
		for dx in range(w):
			var col: int = 116 if dx == 0 else (119 if dx == w - 1 else (117 + (dx % 3)))
			ground.set_cell(Vector2i(x0 + dx, y), SRC_CASTLE, Vector2i(col, 3))
		if back_decor != null and w >= 2:
			back_decor.set_cell(Vector2i(x0, y + 1), SRC_CASTLE, Vector2i(121, 4))
			back_decor.set_cell(Vector2i(x0 + w - 1, y + 1), SRC_CASTLE, Vector2i(119, 4))

func paint_stone_balustrade(back_decor: TileMapLayer, x0: int, x1: int, y_floor: int) -> void:
	# Exact image.png ornate stone balustrade along y_floor - 1
	for x in range(x0, x1 + 1):
		var col: int = 117 if x == x0 else (122 if x == x1 else (118 + ((x - x0 - 1) % 4)))
		back_decor.set_cell(Vector2i(x, y_floor - 1), SRC_CASTLE, Vector2i(col, 8))

func paint_stone_balustrade_slope(back_decor: TileMapLayer, x0: int, y_base: int, up_right: bool = true) -> void:
	var sx: int = 124 if up_right else 114
	for dy in range(2):
		for dx in range(2):
			back_decor.set_cell(Vector2i(x0 + dx, y_base - 2 + dy), SRC_CASTLE, Vector2i(sx + dx, 7 + dy))

func paint_timber_scaffold(ground: TileMapLayer, back_decor: TileMapLayer, x0: int, w: int, y_beam: int, y_floor: int, post_xs: Array = []) -> void:
	# Exact image3.png heavy timber scaffolding: one-way cross-beam (row 11), knee braces (row 12), vertical posts (13..16), stone foot (17)
	var posts: Array = post_xs.duplicate()
	if posts.is_empty():
		posts = [x0 + w / 2] if w <= 7 else [x0 + 2, x0 + w - 3]
	for dx in range(w):
		var wx := x0 + dx
		var col: int
		if posts.has(wx):
			col = 120
		elif dx == 0:
			col = 117
		elif dx == w - 1:
			col = 125
		else:
			col = 118 + (dx % 7)
			if col == 120:
				col = 121
		ground.set_cell(Vector2i(wx, y_beam), SRC_CASTLE, Vector2i(col, 11))
	for px_v in posts:
		var px: int = int(px_v)
		if y_beam + 1 < y_floor:
			if px - 1 >= x0:
				back_decor.set_cell(Vector2i(px - 1, y_beam + 1), SRC_CASTLE, Vector2i(119, 12))
			back_decor.set_cell(Vector2i(px, y_beam + 1), SRC_CASTLE, Vector2i(120, 12))
			if px + 1 <= x0 + w - 1:
				back_decor.set_cell(Vector2i(px + 1, y_beam + 1), SRC_CASTLE, Vector2i(121, 12))
		for py in range(y_beam + 2, y_floor):
			if py == y_floor - 1:
				back_decor.set_cell(Vector2i(px, py), SRC_CASTLE, Vector2i(120, 17))
			else:
				back_decor.set_cell(Vector2i(px, py), SRC_CASTLE, Vector2i(120, 13 + ((py - y_beam - 2) % 4)))

# ==============================================================================
# SOURCE 3: SET 1 DECOR, TAPESTRIES, STUDY & ARMORY PROPS
# ==============================================================================

func paint_cobweb(decor: TileMapLayer, x0: int, y0: int, style: String = "tl") -> void:
	match style:
		"tr":
			decor.set_cell(Vector2i(x0, y0), SRC_DECOR, Vector2i(9, 1))
			decor.set_cell(Vector2i(x0 + 1, y0), SRC_DECOR, Vector2i(10, 1))
			decor.set_cell(Vector2i(x0 + 1, y0 + 1), SRC_DECOR, Vector2i(10, 2))
		"narrow":
			decor.set_cell(Vector2i(x0, y0), SRC_DECOR, Vector2i(4, 1))
		"wide":
			for dy in range(2):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y0 + dy), SRC_DECOR, Vector2i(6 + dx, 1 + dy))
		_: # "tl"
			decor.set_cell(Vector2i(x0, y0), SRC_DECOR, Vector2i(1, 1))
			decor.set_cell(Vector2i(x0 + 1, y0), SRC_DECOR, Vector2i(2, 1))
			decor.set_cell(Vector2i(x0, y0 + 1), SRC_DECOR, Vector2i(1, 2))

func paint_chain(decor: TileMapLayer, x: int, y0: int, y1: int, style: String = "single") -> void:
	var col: int = 12 if style == "double" else (16 if style == "triple" else 14)
	for y in range(y0, y1 + 1):
		decor.set_cell(Vector2i(x, y), SRC_DECOR, Vector2i(col, 1 + ((y - y0) % 3)))

func paint_tapestry(decor: TileMapLayer, x0: int, y_top: int, color_idx: int = 0, variant: String = "tall") -> void:
	# color_idx: 0=Royal Magenta-Crimson (y0=1), 1=Burnt Blood-Red (y0=13), 2=Deep Emerald-Teal (y0=26)
	var y0: int = 1 if color_idx == 0 else (13 if color_idx == 1 else 26)
	match variant:
		"narrow": # 1w x 4h alcove banner
			for dy in range(4):
				decor.set_cell(Vector2i(x0, y_top + dy), SRC_DECOR, Vector2i(19, y0 + dy))
		"short": # 2w x 3h drape
			for dy in range(3):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(25 + dx, y0 + dy))
		"valance": # 2w x 2h short swag
			for dy in range(2):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(28 + dx, y0 + dy))
		"grand_right": # 7w x 6h right-skewed cathedral drape (image2.png top-right!)
			for dy in range(6):
				for dx in range(7):
					decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(31 + dx, y0 + dy))
		"grand_left": # 6w x 6h left-skewed cathedral drape (image2.png top-center!)
			for dy in range(6):
				for dx in range(6):
					decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(20 + dx, y0 + 6 + dy))
		"mid": # 3w x 5h mid ceiling drape
			for dy in range(5):
				for dx in range(3):
					decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(33 + dx, y0 + 6 + dy))
		_: # "tall" -> 3w x 5h classic tall drape
			for dy in range(5):
				for dx in range(3):
					decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(21 + dx, y0 + dy))

func paint_alchemy_shelf(decor: TileMapLayer, x0: int, y_floor: int) -> void:
	# 2w x 4h (1..2, 4..7)
	for dy in range(4):
		for dx in range(2):
			decor.set_cell(Vector2i(x0 + dx, y_floor - 4 + dy), SRC_DECOR, Vector2i(1 + dx, 4 + dy))

func paint_study_table(decor: TileMapLayer, x0: int, y_floor: int, with_props: bool = true) -> void:
	# 3w x 1h wooden study table (4..6, 7) + tabletop potions, candelabra & skull on y_floor-2
	for dx in range(3):
		decor.set_cell(Vector2i(x0 + dx, y_floor - 1), SRC_DECOR, Vector2i(4 + dx, 7))
	if with_props:
		decor.set_cell(Vector2i(x0, y_floor - 2), SRC_DECOR, Vector2i(4, 4)) # potion
		decor.set_cell(Vector2i(x0 + 1, y_floor - 2), SRC_DECOR, Vector2i(5, 4)) # candelabra
		decor.set_cell(Vector2i(x0 + 2, y_floor - 2), SRC_DECOR, Vector2i(6, 4)) # skull

func paint_bookshelf(decor: TileMapLayer, x0: int, y_floor: int, style: String = "filled") -> void:
	match style:
		"empty":
			for dy in range(4):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 4 + dy), SRC_DECOR, Vector2i(4 + dx, 9 + dy))
		"grand":
			for dy in range(4):
				for dx in range(3):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 4 + dy), SRC_DECOR, Vector2i(1 + dx, 15 + dy))
		"desk":
			for dy in range(2):
				for dx in range(3):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 2 + dy), SRC_DECOR, Vector2i(1 + dx, 20 + dy))
		"chest":
			for dy in range(3):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 3 + dy), SRC_DECOR, Vector2i(5 + dx, 19 + dy))
		_: # "filled" 2w x 4h
			for dy in range(4):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 4 + dy), SRC_DECOR, Vector2i(1 + dx, 9 + dy))

func paint_alchemy_room_props(decor: TileMapLayer, x0: int, y_floor: int) -> void:
	paint_alchemy_shelf(decor, x0, y_floor)
	paint_study_table(decor, x0 + 4, y_floor, true)
	paint_bookshelf(decor, x0 + 9, y_floor, "filled")
	paint_bookshelf(decor, x0 + 12, y_floor, "grand")

func paint_wall_shield(decor: TileMapLayer, x0: int, y_top: int) -> void:
	for dy in range(2):
		for dx in range(2):
			decor.set_cell(Vector2i(x0 + dx, y_top + dy), SRC_DECOR, Vector2i(8 + dx, 6 + dy))

func paint_wall_weapon(decor: TileMapLayer, x: int, y_top: int, kind: String = "spear") -> void:
	if kind == "axe":
		decor.set_cell(Vector2i(x, y_top), SRC_DECOR, Vector2i(11, 6))
		decor.set_cell(Vector2i(x, y_top + 1), SRC_DECOR, Vector2i(11, 7))
	else:
		for dy in range(3):
			decor.set_cell(Vector2i(x, y_top + dy), SRC_DECOR, Vector2i(10, 5 + dy))

func paint_weapon_rack(decor: TileMapLayer, x0: int, y_floor: int, style: String = "halberd") -> void:
	match style:
		"spear": # 2w x 3h
			for dy in range(3):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 3 + dy), SRC_DECOR, Vector2i(8 + dx, 19 + dy))
		"axe": # 2w x 2h
			for dy in range(2):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 2 + dy), SRC_DECOR, Vector2i(9 + dx, 16 + dy))
		"sword": # 2w x 2h
			for dy in range(2):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 2 + dy), SRC_DECOR, Vector2i(12 + dx, 16 + dy))
		_: # "halberd" 2w x 3h
			for dy in range(3):
				for dx in range(2):
					decor.set_cell(Vector2i(x0 + dx, y_floor - 3 + dy), SRC_DECOR, Vector2i(6 + dx, 15 + dy))

func paint_crate(decor: TileMapLayer, x: int, y_floor: int) -> void:
	decor.set_cell(Vector2i(x, y_floor - 1), SRC_DECOR, Vector2i(13, 7))

func paint_skulls(decor: TileMapLayer, x: int, y_floor: int, pile: bool = true) -> void:
	decor.set_cell(Vector2i(x, y_floor - 1), SRC_DECOR, Vector2i(15 if pile else 16, 7))

func paint_barricade(decor: TileMapLayer, x0: int, y_floor: int) -> void:
	for dy in range(2):
		for dx in range(2):
			decor.set_cell(Vector2i(x0 + dx, y_floor - 2 + dy), SRC_DECOR, Vector2i(11 + dx, 20 + dy))

func paint_iron_spikes(decor: TileMapLayer, x0: int, x1: int, y: int, dir: String = "floor") -> void:
	var coord: Vector2i
	match dir:
		"ceiling": coord = Vector2i(13, 10)
		"right_wall": coord = Vector2i(12, 11)
		"left_wall": coord = Vector2i(14, 11)
		_: coord = Vector2i(13, 12)
	for x in range(x0, x1 + 1):
		decor.set_cell(Vector2i(x, y), SRC_DECOR, coord)

# ==============================================================================
# INTERACTIVE ENTITIES, ENEMIES, TRANSITIONS & SCENE SAVING
# ==============================================================================

func add_player(root: Node2D, tx: float, ty: float = float(DOOR_Y)) -> Node2D:
	var player := player_scene.instantiate() as Node2D
	player.position = Vector2(tx * TILE, ty * TILE)
	root.add_child(player)
	player.owner = root
	return player

func add_wizard(root: Node2D, tx: float, ty_floor: float = float(DOOR_Y)) -> CharacterBody2D:
	var wiz := CharacterBody2D.new()
	wiz.name = "Wizard"
	wiz.position = Vector2(tx * TILE, ty_floor * TILE - 21.0)
	wiz.set_script(wizard_script)
	root.add_child(wiz)
	wiz.owner = root

	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 10.0
	cap.height = 36.0
	col.shape = cap
	col.disabled = true
	wiz.add_child(col)
	col.owner = root

	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)
	frames.set_animation_speed("idle", 8.0)
	for tex in wiz_frames:
		frames.add_frame("idle", tex)

	var anim := AnimatedSprite2D.new()
	anim.name = "AnimatedSprite2D"
	anim.sprite_frames = frames
	anim.animation = &"idle"
	anim.autoplay = "idle"
	wiz.add_child(anim)
	anim.owner = root
	return wiz

func add_enemy(root: Node2D, kind: String, tx: float, ty_floor: float = float(DOOR_Y)) -> Node2D:
	var inst: Node2D = null
	var y_px := ty_floor * TILE
	match kind:
		"slime":
			inst = slime_scene.instantiate() as Node2D
			inst.name = "SlimeEnemy"
			inst.position = Vector2(tx * TILE, y_px - 16.0)
			inst.scale = Vector2(1.7, 2.2)
		"sentinel":
			inst = sentinel_scene.instantiate() as Node2D
			inst.name = "SentinelEnemy"
			inst.position = Vector2(tx * TILE, y_px - 22.0)
			inst.scale = Vector2(1.8, 2.2)
		"necromancer":
			inst = necro_scene.instantiate() as Node2D
			inst.name = "NecromancerEnemy"
			inst.position = Vector2(tx * TILE, y_px)
			inst.scale = Vector2(1.5, 1.5)
		"phantom":
			inst = phantom_scene.instantiate() as Node2D
			inst.name = "PhantomEnemy"
			inst.position = Vector2(tx * TILE, y_px)
			inst.scale = Vector2(1.5, 1.5)
		"dragon":
			inst = dragon_scene.instantiate() as Node2D
			inst.name = "DragonEnemy"
			inst.position = Vector2(tx * TILE, y_px)
		_:
			push_error("Unknown enemy kind: " + kind)
			return null
	root.add_child(inst)
	inst.owner = root
	return inst

func add_anim_prop(root: Node2D, ptype: String, tx: float, ty: float, flip_h: bool = false) -> Node2D:
	var p := anim_prop_scene.instantiate() as Node2D
	p.position = Vector2(tx * TILE, ty * TILE)
	p.set("prop_type", ptype)
	p.set("flip_h", flip_h)
	root.add_child(p)
	p.owner = root
	return p

func add_shard(root: Node2D, sid: String, tx: float, ty: float) -> Node2D:
	var s := shard_scene.instantiate() as Node2D
	s.name = sid.capitalize().replace("_", "")
	s.position = Vector2(tx * TILE, ty * TILE)
	s.set("shard_id", sid)
	root.add_child(s)
	s.owner = root
	return s

func add_egg(root: Node2D, eid: String, tx: float, ty: int) -> Node2D:
	var e := egg_scene.instantiate() as Node2D
	e.name = "MysteryEgg"
	e.position = Vector2(tx * TILE, ty * TILE)
	e.set("egg_id", eid)
	root.add_child(e)
	e.owner = root
	return e

func add_secret_wall(root: Node2D, tx: float, ty: float, tw: int, th: int, style: String) -> Node2D:
	var sw := secret_wall_scene.instantiate() as Node2D
	sw.position = Vector2(tx * TILE, ty * TILE)
	sw.set("tiles_w", tw)
	sw.set("tiles_h", th)
	sw.set("wall_style", style)
	root.add_child(sw)
	sw.owner = root
	return sw

func add_signpost(root: Node2D, tx: float, ty: int, stage_id: String, custom_msg: String = "") -> Node2D:
	var sg := signpost_scene.instantiate() as Node2D
	sg.position = Vector2(tx * TILE, ty * TILE)
	sg.set("stage_id", stage_id)
	if not custom_msg.is_empty():
		sg.set("custom_message", custom_msg)
	root.add_child(sg)
	sg.owner = root
	return sg

func add_shrine(root: Node2D, tx: float, ty: int) -> Node2D:
	var sh := shrine_scene.instantiate() as Node2D
	sh.position = Vector2(tx * TILE, ty * TILE)
	root.add_child(sh)
	sh.owner = root
	return sh

func add_transition(root: Node2D, tname: String, tx: float, ty: int, loc: int, target_level: String, target_area: String, size_val: int = 8) -> Node2D:
	var tr := transition_scene.instantiate() as Node2D
	tr.name = tname
	tr.position = Vector2(tx * TILE, ty * TILE)
	tr.set("location", loc)
	tr.set("size", size_val)
	tr.set("target_level", target_level)
	tr.set("target_area_name", target_area)
	root.add_child(tr)
	tr.owner = root
	return tr

func save_room(root: Node2D, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		push_error("Failed to pack %s: %s" % [path, error_string(err)])
		root.queue_free()
		return
	var serr := ResourceSaver.save(packed, path)
	if serr != OK:
		push_error("Failed to save %s: %s" % [path, error_string(serr)])
	else:
		print("Built " + path)
	root.queue_free()
