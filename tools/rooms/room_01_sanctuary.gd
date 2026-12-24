extends RefCounted

# Room 01: The Forgotten Sanctuary (96x32 tiles = 1536x512px)
# Faithfully combines TileMap References and Terrain/image4.png (West Courtyard,
# Blue-Torch Obelisk, Wooden Cavern Bridge, Sculpted Grassy Overhang + Winged Altar,
# Recessed Cavern) and image6.png (Overhanging West Cliff, Dark Ruined Balustrade,
# Smooth Diagonal Stone Stairway, Carved Skull-Rune Wizard Altar).

static func build(kit) -> void:
	var r: Dictionary = kit.create_room_base(
		"01_sanctuary", 96, false, false,
		Color(0.96, 0.96, 1.0, 1.0),
		Color(0.86, 0.88, 0.94, 1.0),
		Color(0.45, 0.88, 1.0, 0.72),
		Vector2(6.0 * kit.TILE, kit.FLOOR_PX_Y)
	)
	var root: Node2D = r["root"]
	var back: TileMapLayer = r["back_wall"]
	var decor: TileMapLayer = r["back_decor"]
	var ground: TileMapLayer = r["ground"]
	var fore: TileMapLayer = r["fore_decor"]

	# ==========================================================================
	# 1. WEST EDGE CLIFF & MOSSY OVERHANG (image6.png left + WorldBoundaryWest)
	# ==========================================================================
	# Solid lush courtyard ground x=-4..16 (y=22..32), sealed west boundary x=0..1
	kit.paint_terrain_grass_block(ground, -4, 16, 22, 32, 0)
	kit.add_world_blocker(root, ground, true, 96, false, 0)

	# Sculpted organic overhanging rocky cliff brow at upper-left (y=0..10, x=-4..5)
	# Leaves open crimson sky & forest canopy behind Player spawn at x=6, y=22!
	kit.paint_terrain_fill(ground, -4, 3, 0, 8, 0)
	kit.paint_terrain_cliff_wall(ground, 4, 0, 8, false, 0, true)
	kit.paint_terrain_ceiling(ground, decor, 2, 5, 8, 9, 0, false, true, false)
	# Smooth curved underside transition from cliff brow back into west wall x=0..1
	ground.set_cell(Vector2i(2, 9), kit.SRC_TERRAIN, Vector2i(9, 23))
	ground.set_cell(Vector2i(2, 10), kit.SRC_TERRAIN, Vector2i(9, 24))
	ground.set_cell(Vector2i(3, 9), kit.SRC_TERRAIN, Vector2i(10, 23))
	ground.set_cell(Vector2i(3, 10), kit.SRC_TERRAIN, Vector2i(10, 24))

	# ==========================================================================
	# 2. WEST SANCTUARY COURTYARD (image4.png left vibe, x=2..24, y=22)
	# ==========================================================================
	# Courtyard floor spanning over hidden west cavern alcove (x=17..24, y=22..24)
	# Leaves 4 full tiles (64px) of cavern headroom at y=25..28 above cavern floor y=29!
	for x in range(17, 25):
		var top_col: int = 28 if x == 24 else (14 + ((x - 17) % 13))
		ground.set_cell(Vector2i(x, 22), kit.SRC_TERRAIN, Vector2i(top_col, 17))
		ground.set_cell(Vector2i(x, 23), kit.SRC_TERRAIN, Vector2i(top_col, 18))
		var ceil_col: int = 27 if x == 24 else (14 + ((x - 17) % 12))
		ground.set_cell(Vector2i(x, 24), kit.SRC_TERRAIN, Vector2i(ceil_col, 23))
	# Rugged rocky west wall sealing the hidden cavern alcove (x=15..16, y=24..28)
	kit.paint_terrain_cliff_wall(ground, 15, 24, 28, false, 0, false)

	# Lush wildflowers & grass tufts across West Courtyard (painted BEFORE monuments!)
	kit.scatter_wildflowers(decor, 3, 18, 22, 0)
	kit.scatter_wildflowers(decor, 21, 22, 22, 0)

	# Welcoming blue pedestal torch near spawn
	kit.add_anim_prop(root, "torch_blue_stand", 8.5, 22.0)

	# Tutorial signpost framed cleanly beneath the elevated overhang
	kit.add_signpost(
		root, 14.0, 22, "fcfs",
		"SANCTUARY: Move A/D | Jump Space (x2 Double Jump) | Dash Q/Shift | Interact E | Quest Tab. Seek the cavern beneath the wooden bridge!"
	)

	# Elevated Double-Jump sculpted mossy overhang (y=14, 8 tiles above y=22) with Shard 01A
	kit.paint_terrain_floating_overhang(ground, decor, 10, 17, 14, 3, 0, true, true)
	kit.scatter_wildflowers(decor, 11, 16, 14, 0)
	kit.add_shard(root, "shard_01_a", 13.5, 12.5)

	# Carved warm-stone courtyard obelisk with gothic finial (x=19..20, y=22)
	kit.paint_ruins_obelisk(decor, 19, 22, false, true)

	# Iconic Tall Dark-Slate Blue-Torch Obelisk on the courtyard rim (image4.png far-left!)
	_paint_narrow_slate_obelisk(decor, kit, 23, 22, 5, false)
	kit.add_anim_prop(root, "torch_blue_stand", 23.5, 16.0)

	# ==========================================================================
	# 3. CENTER SCULPTED GRASSY OVERHANG & HIDDEN CAVERN (exact image4.png!)
	# ==========================================================================
	# Atmospheric dark mossy cavern background:
	# - Enclosed subterranean backing strictly inside the hidden secret alcove (x=17..22, y=24..29)
	# - Low mossy dark rock mound nestled behind the wooden bridge post bases (x=27..31, y=27..28, exact image4.png!)
	for by in range(24, 30):
		for bx in range(17, 23):
			back.set_cell(Vector2i(bx, by), kit.SRC_TERRAIN, Vector2i(45 + (bx % 2), 7 + (by % 2)))
	for bx in range(27, 32):
		back.set_cell(Vector2i(bx, 27), kit.SRC_TERRAIN, Vector2i(58 + ((bx - 27) % 12), 4))
		back.set_cell(Vector2i(bx, 28), kit.SRC_TERRAIN, Vector2i(58 + ((bx - 27) % 12), 5))

	# One-way Wooden Bridge & Vertical Support Posts spanning the cavern gap (x=25..31, y=22)
	# Uses post T-joint (3,6) ONLY at post columns 26 and 30; posts on back_decor in front of cavern wall!
	_paint_clean_wood_bridge(ground, decor, kit, 25, 31, 22, 29, [26, 30])

	# --- Sculpted Grassy Overhang Island (x=32..55) ---
	# Left entry step (x=32..34, y=22) with beveled left nose
	kit.paint_terrain_grass_block(ground, 32, 34, 22, 22, 0, true, false)
	# Rolling 6-tile emerald grass slope rising 2 full tiles (x=35..40: y=22 -> y=20)
	kit.paint_terrain_slope_up(ground, 35, 22, 3, 0, true, 23)
	kit.paint_terrain_slope_up(ground, 38, 21, 3, 0, true, 23)
	# Broad summit plateau at y=20 (lush grass x=41..47, mossy rock x=48..50)
	kit.paint_terrain_grass_block(ground, 41, 47, 20, 22, 0, false, false)
	kit.paint_terrain_rock_block(ground, 48, 50, 20, 22, 0, false, false)
	# Bare rock slope rising 1 tile to cantilevered rocky prow (x=51..55, y=19)
	kit.paint_terrain_slope_up(ground, 51, 20, 2, 0, false, 21)
	kit.paint_terrain_rock_block(ground, 53, 55, 19, 20, 0, false, true)

	# Sculpted organic rocky underside ceiling (verified quadrant-matched UP-RIGHT & DOWN-RIGHT curves!)
	# Left nose tapering smoothly down-right (x=32..34) -> main belly (x=35..44, lip y=24)
	# -> smooth up-right belly curve (x=45..46) -> mid belly (x=47..50, lip y=23)
	# -> second smooth up-right curve (x=51..52) -> rocky prow underside (x=53..55, lip y=22)
	ground.set_cell(Vector2i(32, 23), kit.SRC_TERRAIN, Vector2i(6, 22))
	ground.set_cell(Vector2i(33, 23), kit.SRC_TERRAIN, Vector2i(29, 23))
	ground.set_cell(Vector2i(33, 24), kit.SRC_TERRAIN, Vector2i(29, 24))
	ground.set_cell(Vector2i(34, 23), kit.SRC_TERRAIN, Vector2i(30, 23))
	ground.set_cell(Vector2i(34, 24), kit.SRC_TERRAIN, Vector2i(30, 24))
	kit.paint_terrain_ceiling(ground, decor, 35, 44, 23, 24, 0, false, false, true)
	# First smooth UP-RIGHT belly curve (9..10, 23..24) rising from y=24 -> y=23!
	ground.set_cell(Vector2i(45, 23), kit.SRC_TERRAIN, Vector2i(9, 23))
	ground.set_cell(Vector2i(45, 24), kit.SRC_TERRAIN, Vector2i(9, 24))
	ground.set_cell(Vector2i(46, 23), kit.SRC_TERRAIN, Vector2i(10, 23))
	ground.set_cell(Vector2i(46, 24), kit.SRC_TERRAIN, Vector2i(10, 24))
	kit.paint_terrain_ceiling(ground, decor, 47, 50, 22, 23, 0, false, false, false)
	# Second smooth UP-RIGHT belly curve (9..10, 23..24) rising from y=23 -> y=22!
	ground.set_cell(Vector2i(51, 22), kit.SRC_TERRAIN, Vector2i(9, 23))
	ground.set_cell(Vector2i(51, 23), kit.SRC_TERRAIN, Vector2i(9, 24))
	ground.set_cell(Vector2i(52, 22), kit.SRC_TERRAIN, Vector2i(10, 23))
	ground.set_cell(Vector2i(52, 23), kit.SRC_TERRAIN, Vector2i(10, 24))
	# Solid rocky prow underside (x=53..55, y=21..22 — ZERO gaps!)
	ground.set_cell(Vector2i(53, 21), kit.SRC_TERRAIN, Vector2i(14, 22))
	ground.set_cell(Vector2i(53, 22), kit.SRC_TERRAIN, Vector2i(14, 23))
	ground.set_cell(Vector2i(54, 21), kit.SRC_TERRAIN, Vector2i(15, 22))
	ground.set_cell(Vector2i(54, 22), kit.SRC_TERRAIN, Vector2i(15, 23))
	ground.set_cell(Vector2i(55, 21), kit.SRC_TERRAIN, Vector2i(27, 22))
	ground.set_cell(Vector2i(55, 22), kit.SRC_TERRAIN, Vector2i(27, 23))

	# Flora on the Sculpted Overhang (painted BEFORE monuments so plinths are never overwritten!)
	kit.scatter_wildflowers(decor, 32, 34, 22, 0)
	kit.scatter_wildflowers(decor, 41, 42, 20, 0)
	kit.scatter_wildflowers(decor, 45, 47, 20, 0)
	kit.scatter_pebbles(decor, 49, 50, 20, 0)
	kit.scatter_pebbles(decor, 53, 54, 19, 0)

	# Iconic Winged Horned Monument Altar + Grounded Side Pedestal (exact image4.png!)
	kit.paint_ruins_winged_altar(decor, 43, 20)
	_paint_narrow_slate_obelisk(decor, kit, 48, 20, 3, true)

	# --- Recessed Subterranean Cavern Floor (x=17..61, y=29 ramping smoothly up to y=24) ---
	kit.paint_terrain_rock_block(ground, 17, 29, 29, 32, 0, false, false)
	kit.paint_terrain_grass_block(ground, 30, 48, 29, 32, 0, false, false)
	kit.scatter_wildflowers(decor, 31, 47, 29, 0)
	kit.scatter_pebbles(decor, 25, 29, 29, 0)

	# Smooth walkable mossy cavern exit ramp ascending from y=29 -> y=24 (x=49..60)
	kit.paint_terrain_slope_up(ground, 49, 29, 3, 0, true, 32) # 29 -> 28
	kit.paint_terrain_grass_block(ground, 52, 52, 28, 32, 0)
	kit.paint_terrain_slope_up(ground, 53, 28, 2, 0, true, 32) # 28 -> 27
	kit.paint_terrain_slope_up(ground, 55, 27, 2, 0, true, 32) # 27 -> 26
	kit.paint_terrain_slope_up(ground, 57, 26, 2, 0, true, 32) # 26 -> 25
	kit.paint_terrain_slope_up(ground, 59, 25, 2, 0, true, 32) # 25 -> 24

	# Hidden Cavern Treasure: Mossy SecretWall tucked cleanly under courtyard overhang (x=22..24, y=25..28)
	kit.add_secret_wall(root, 23.5, 27.0, 3, 4, "moss")
	kit.add_egg(root, "egg_01_obsidian", 19.0, 29)
	kit.add_anim_prop(root, "crystal", 20.5, 29.0)
	kit.add_anim_prop(root, "crystal", 21.5, 29.0, true)
	kit.add_anim_prop(root, "torch_blue_stand", 17.8, 29.0)
	# Atmospheric blue pedestal torch & pulsing crystal inside main cavern chamber
	kit.add_anim_prop(root, "torch_blue_stand", 34.0, 29.0)
	kit.add_anim_prop(root, "crystal", 43.0, 29.0)

	# ==========================================================================
	# 4. EAST VALLEY & GRAND WIZARD ALTAR (exact image6.png right, x=61..96)
	# ==========================================================================
	# Dark-slate ruined skull-rune balustrade & broken stub pillars behind grass approach (image6.png center!)
	kit.paint_ruins_parapet(back, 59, 72, 24, true)
	_paint_dark_broken_pillar(back, kit, 61, 22, 2)
	_paint_dark_broken_pillar(back, kit, 65, 22, 3)
	_paint_dark_broken_pillar(back, kit, 69, 22, 2)

	# Lush emerald grass approach (x=61..66, y=24) -> 2-tile flat stone transition slab (x=67..68, y=24)
	kit.paint_terrain_grass_block(ground, 61, 66, 24, 32, 0, false, false)
	kit.scatter_wildflowers(decor, 61, 66, 24, 0)
	kit.paint_ruins_stone_terrace(ground, 67, 68, 24, 32, 0, false, false)

	# Smooth 4-tile diagonal stone stairway ascending from y=24 -> y=23 -> y=22 (image6.png!)
	kit.paint_ruins_stair_up(ground, 69, 24, 0, 32)
	kit.paint_ruins_stair_up(ground, 71, 23, 0, 32)

	# Grand Carved Skull-Rune Stone Terrace at exact DOOR_Y=22 (352.0px), seamless into Room 02!
	kit.paint_ruins_stone_terrace(ground, 73, 100, 22, 32, 0, false, false)

	# --- Wizard's Carved Stone Altar (exact image6.png right, x=74..85, y=22) ---
	# Central tall slender spire pillar behind altar (back_wall, x=79, y=14..21)
	_paint_central_altar_spire(back, kit, 79, 22)
	# Warm skull-rune parapet across the altar base (x=74..85, y=20..21)
	kit.paint_ruins_parapet(back, 74, 85, 22, false)
	# Flanking carved stone altar pillars (x=74..75 and x=84..85, y=16..21)
	_paint_wizard_altar_pillar(decor, kit, 74, 22)
	_paint_wizard_altar_pillar(decor, kit, 84, 22)
	# Three glowing blue altar torches (flanking pillars + central pedestal)
	kit.add_anim_prop(root, "torch_blue_angled", 75.0, 19.2, false)
	kit.add_anim_prop(root, "torch_blue_stand", 79.5, 20.0, false)
	kit.add_anim_prop(root, "torch_blue_angled", 85.0, 19.2, true)

	# High Double-Jump 5-tile seamless carved stone lintel ledge (y=14, x=87..91) with Shard 01B
	kit.paint_ruins_thin_platform(ground, 87, 5, 14)
	kit.add_shard(root, "shard_01_b", 89.5, 12.5)

	# Subtle foreground grass tuft accent
	fore.set_cell(Vector2i(62, 23), kit.SRC_TERRAIN, Vector2i(14, 11))

	# ==========================================================================
	# 5. CORE ENTITIES: Player Spawn, Wizard NPC, Seamless East Transition
	# ==========================================================================
	kit.add_player(root, 6.0, kit.DOOR_Y)
	# Wizard framed cleanly inside the twin altar pillars, leaving the central skull-spire & torch visible!
	kit.add_wizard(root, 77.5, kit.DOOR_Y)
	kit.add_transition(
		root, "LevelTransition", 94.5, kit.DOOR_Y, 1,
		"res://levels/forest/02_fcfs_glade.tscn", "FromSanctuary", 8
	)

	kit.save_room(root, "res://levels/forest/01_sanctuary.tscn")


# --- Local Architectural Stamp Helpers (using verified #12 SRC_RUINS coords) ---

static func _paint_clean_wood_bridge(ground: TileMapLayer, post_layer: TileMapLayer, kit, x0: int, x1: int, y: int, y_bottom: int, post_xs: Array) -> void:
	# Uses T-joint deck (3,6) ONLY above actual vertical posts; clean plank tiles (1,2,4,5) elsewhere!
	var deck_cycle: Array[int] = [1, 2, 4, 5]
	var ci: int = 0
	for x in range(x0, x1 + 1):
		if post_xs.has(x):
			ground.set_cell(Vector2i(x, y), kit.SRC_RUINS, Vector2i(3, 6))
		else:
			ground.set_cell(Vector2i(x, y), kit.SRC_RUINS, Vector2i(deck_cycle[ci % deck_cycle.size()], 6))
			ci += 1
	for px_v in post_xs:
		var px: int = int(px_v)
		for py in range(y + 1, y_bottom):
			if py == y_bottom - 1:
				post_layer.set_cell(Vector2i(px, py), kit.SRC_RUINS, Vector2i(3, 9))
			else:
				post_layer.set_cell(Vector2i(px, py), kit.SRC_RUINS, Vector2i(3, 7 + ((py - y - 1) % 2)))


static func _paint_narrow_slate_obelisk(layer: TileMapLayer, kit, x: int, fy: int, shaft_h: int, with_cap_block: bool) -> void:
	# Exact image4.png dark-slate 1-tile column with flared 3-tile skull cap
	for dy in range(shaft_h):
		layer.set_cell(Vector2i(x, fy - 1 - dy), kit.SRC_RUINS, Vector2i(25, 14 + (dy % 2)))
	var head_y: int = fy - 1 - shaft_h
	layer.set_cell(Vector2i(x - 1, head_y), kit.SRC_RUINS, Vector2i(20, 17))
	layer.set_cell(Vector2i(x, head_y), kit.SRC_RUINS, Vector2i(20, 30))
	layer.set_cell(Vector2i(x + 1, head_y), kit.SRC_RUINS, Vector2i(23, 17))
	if with_cap_block:
		layer.set_cell(Vector2i(x, head_y - 1), kit.SRC_RUINS, Vector2i(4, 1))


static func _paint_dark_broken_pillar(layer: TileMapLayer, kit, x0: int, y_base: int, height: int) -> void:
	# Weathered dark-slate stub pillar rising behind the ruined balustrade (image6.png center)
	for dy in range(height):
		var row: int = 20 - (dy % 3)
		layer.set_cell(Vector2i(x0, y_base - 1 - dy), kit.SRC_RUINS, Vector2i(21, row))
		layer.set_cell(Vector2i(x0 + 1, y_base - 1 - dy), kit.SRC_RUINS, Vector2i(22, row))


static func _paint_wizard_altar_pillar(layer: TileMapLayer, kit, x0: int, fy: int) -> void:
	# Exact image6.png right flanking carved stone pillar (2w x 6h above fy)
	layer.set_cell(Vector2i(x0, fy - 6), kit.SRC_RUINS, Vector2i(1, 1))
	layer.set_cell(Vector2i(x0 + 1, fy - 6), kit.SRC_RUINS, Vector2i(2, 1))
	for dy in range(5):
		layer.set_cell(Vector2i(x0, fy - 5 + dy), kit.SRC_RUINS, Vector2i(4, 18 + dy))
		layer.set_cell(Vector2i(x0 + 1, fy - 5 + dy), kit.SRC_RUINS, Vector2i(5, 18 + dy))


static func _paint_central_altar_spire(layer: TileMapLayer, kit, x0: int, fy: int) -> void:
	# Exact image6.png right tall slender central pillar rising behind the Wizard's altar
	layer.set_cell(Vector2i(x0, fy - 8), kit.SRC_RUINS, Vector2i(4, 1))
	for dy in range(7):
		var row: int = 14 if (dy % 2 == 0) else 15
		layer.set_cell(Vector2i(x0, fy - 7 + dy), kit.SRC_RUINS, Vector2i(8, row))
	# Carved skull emblem centered mid-pillar
	layer.set_cell(Vector2i(x0, fy - 5), kit.SRC_RUINS, Vector2i(0, 30))
