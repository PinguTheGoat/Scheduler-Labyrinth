extends RefCounted

# Room 02: FCFS Glade & Monumental Twin-Arch Temple (96x32 tiles = 1536x512px)
# Faithful recreation of TileMap References and Terrain/image5.png & image4.png.
# Seamless West (carved stone, y=22/352px) & East (emerald grass, y=22/352px).

static func build(kit) -> void:
	var r: Dictionary = kit.create_room_base(
		"02_fcfs_glade", 96, false, false,
		Color(0.97, 0.97, 0.98, 1.0),
		Color(0.94, 0.90, 0.90, 1.0),
		Color(0.38, 0.88, 0.96, 0.72),
		Vector2(6.0 * kit.TILE, kit.FLOOR_PX_Y)
	)
	var root: Node2D = r["root"]
	var back: TileMapLayer = r["back_wall"]
	var decor: TileMapLayer = r["back_decor"]
	var ground: TileMapLayer = r["ground"]

	# ==========================================================================
	# 1. WEST STONE ENTRY (x = -4 .. 16, y = 22 -> matches Room 01 East 352.0px)
	# ==========================================================================
	kit.paint_ruins_stone_terrace(ground, -4, 16, 22, 32, 0)
	_paint_moss_mound(back, 0, 22, 14, 3, 56) # Blue-moss ridge behind entry (exact image5.png left!)
	kit.paint_ruins_parapet(back, 8, 13, 22, true)
	kit.paint_ruins_obelisk(decor, 5, 22, false, false)
	kit.add_anim_prop(root, "torch_blue_stand", 6.0, 18.0)
	kit.add_signpost(root, 11.5, 22, "fcfs")

	# Smooth 2-tier descending carved stone stairway into temple courtyard (image5.png left!)
	kit.paint_ruins_stair_down(ground, 17, 23, 0, 32)
	kit.paint_ruins_stair_down(ground, 19, 24, 0, 32)

	# ==========================================================================
	# 2. CENTER MONUMENTAL TWIN-ARCH TEMPLE (tx0 = 25, fy = 24, exact image5.png!)
	# ==========================================================================
	# Continuous carved stone courtyard floor (x = 21 .. 46, y = 24)
	kit.paint_ruins_stone_terrace(ground, 21, 46, 24, 32, 0, false, true)
	# Clean right-facing rocky cliff face dropping from temple terrace into chasm
	kit.paint_terrain_cliff_wall(ground, 45, 25, 26, false, 0, false)

	# Subtle dark blue-moss foliage peeking behind the skull-rune balustrade (image5.png!)
	_paint_temple_parapet_foliage(back, 25, 24, 56)

	# Exact 18w x 18h Twin-Arch Temple: 3 flared columns, twin sweeping arches,
	# horned roof cornices, 3 tall Gothic spires, skull-rune parapet & 4 angled blue torches!
	kit.paint_ruins_twin_temple(back, decor, 25, 24, root)

	# Aerial Double-Jump + Dash thin one-way stone lintels cleanly BESIDE & ABOVE
	# the temple (ZERO overlap with arches, pillars, horned cornices, or spire shafts!)
	kit.paint_ruins_thin_platform(ground, 17, 4, 17) # West stepping stone (x=17..20)
	kit.paint_ruins_thin_platform(ground, 20, 4, 11) # West upper stone beside left roof horn (x=20..23)
	kit.paint_ruins_thin_platform(ground, 30, 3, 10) # Sky gap between Left Spire (28..29) & Center Spire (33..34)
	kit.add_shard(root, "shard_02_a", 31.5, 8.3)
	kit.paint_ruins_thin_platform(ground, 35, 3, 10) # Sky gap between Center Spire (33..34) & Right Spire (38..39)
	kit.paint_ruins_thin_platform(ground, 43, 4, 10) # East sanctuary perch cleanly beside right roof horn (x=43..46)
	kit.add_egg(root, "egg_02_amber", 45.0, 10)

	# ==========================================================================
	# 3. RECESSED GRASSY CHASM (x = 47 .. 54, y = 26) -> shard_02_b
	# ==========================================================================
	kit.paint_terrain_grass_block(ground, 47, 54, 26, 32, 0)
	_paint_chasm_backdrop(back, 47, 54, 24, 25, 56)
	kit.scatter_wildflowers(decor, 47, 54, 26, 0)
	kit.add_anim_prop(root, "crystal", 49.0, 26.0)
	kit.add_shard(root, "shard_02_b", 51.5, 24.3)

	# ==========================================================================
	# 4. EAST SLIME GLADE (x = 55 .. 99, y = 22 -> exact image5.png right!)
	# ==========================================================================
	# Grassy cliff terrace rising cleanly from chasm (beveled left cap at x=55, vertical wall below)
	kit.paint_terrain_grass_block(ground, 55, 100, 22, 32, 0, true, false)
	kit.paint_terrain_cliff_wall(ground, 55, 24, 25, true, 0, false)

	# Organic Set 2 sculpted dark blue-mossy boulder/cliff formation (EXACT image5.png right — NOT a flat box!)
	_paint_sculpted_moss_boulder(back, 56, 22, 56)
	# Secondary sculpted mossy outcrop framing the East woods
	_paint_moss_mound(back, 86, 22, 9, 4, 56)

	# Lush wildflowers, grass tufts & blue torches (tall dark-slate pillar + pedestals)
	kit.scatter_wildflowers(decor, 56, 95, 22, 0)
	kit.add_anim_prop(root, "torch_blue_stand", 67.5, 22.0)
	_paint_dark_torch_pillar(decor, 83, 22, 5, kit, root) # Tall dark-slate blue torch pillar (image5.png right!)
	kit.add_anim_prop(root, "torch_blue_stand", 90.0, 22.0)

	# FCFS Slime boss grounded cleanly at y = 352 - 16 (336.0)
	kit.add_enemy(root, "slime", 75.0, kit.DOOR_Y)

	# Seamless West & East transitions at DOOR_Y = 22 (352.0px)
	kit.add_transition(root, "FromSanctuary", 1.0, kit.DOOR_Y, 0, "res://levels/forest/01_sanctuary.tscn", "LevelTransition", 8)
	kit.add_transition(root, "ToCanopy", 94.5, kit.DOOR_Y, 1, "res://levels/forest/03_sjf_canopy.tscn", "FromGlade", 8)
	kit.save_room(root, "res://levels/forest/02_fcfs_glade.tscn")


# --- Room 02 Sculpted Organic Helpers (100% pixel-verified Set 2 Src 0 & Src 1 coords) ---

static func _paint_sculpted_moss_boulder(back: TileMapLayer, x0: int, y_floor: int, yo: int = 56) -> void:
	# Recreates the iconic leaning dark blue-moss boulder spire from image5.png right side!
	# Every tile is pixel-verified from set2_terrain.png dark BG cliffs (cols 45..82, pal2 yo=56):
	# - L cliff: (52..53, 12..17), bump (51, 15), 45-deg UR (50..51, 7..8), 2-tile UR (73..74, 4..5)
	# - R cliff: (75..76, 12..17), jutting shelf (77..78, 10..12) + (79, 11)
	# - Mossy caps: L (56, 5..6), mid (58..69, 4..6), peak (62, 4), R (71, 5..6)
	# Zero flat black void — every tile is richly textured dark mossy stone!
	var cells: Array = [
		# Row y_floor - 12: lush blue-moss crown peak
		[5, -12, 62, 4], [6, -12, 63, 4],
		# Row y_floor - 11: rounded upper peak cap
		[4, -11, 56, 5], [5, -11, 62, 5], [6, -11, 63, 5], [7, -11, 71, 5],
		# Row y_floor - 10: upper shoulder sloping down-left
		[2, -10, 73, 4], [3, -10, 74, 4], [4, -10, 56, 6], [5, -10, 62, 6], [6, -10, 63, 6], [7, -10, 71, 6],
		# Row y_floor - 9: curving trunk + right mossy edge
		[2, -9, 73, 5], [3, -9, 74, 5], [4, -9, 53, 12], [5, -9, 60, 6], [6, -9, 75, 12], [7, -9, 76, 12],
		# Row y_floor - 8: left 45-deg cliff bevel leaning left
		[2, -8, 51, 7], [3, -8, 53, 13], [4, -8, 64, 6], [5, -8, 75, 13], [6, -8, 76, 13],
		# Row y_floor - 7: continuing left lean
		[1, -7, 50, 8], [2, -7, 51, 8], [3, -7, 53, 14], [4, -7, 61, 6], [5, -7, 75, 14], [6, -7, 76, 14],
		# Row y_floor - 6: sturdy middle cliff column
		[2, -6, 52, 15], [3, -6, 53, 15], [4, -6, 65, 6], [5, -6, 75, 15], [6, -6, 76, 15],
		# Row y_floor - 5: left rock bump + RIGHT jutting boulder shelf top (exact image5.png!)
		[1, -5, 51, 15], [2, -5, 52, 16], [3, -5, 53, 16], [4, -5, 62, 6], [5, -5, 75, 16], [6, -5, 77, 10], [7, -5, 78, 10],
		# Row y_floor - 4: jutting right boulder shelf nose
		[2, -4, 52, 17], [3, -4, 53, 17], [4, -4, 66, 6], [5, -4, 75, 17], [6, -4, 77, 11], [7, -4, 78, 11], [8, -4, 79, 11],
		# Row y_floor - 3: tucking under right shelf + widening left base
		[1, -3, 51, 7], [2, -3, 52, 12], [3, -3, 53, 12], [4, -3, 60, 6], [5, -3, 75, 12], [6, -3, 77, 12], [7, -3, 78, 12],
		# Row y_floor - 2: broad mossy base seated onto cliff
		[0, -2, 50, 8], [1, -2, 51, 8], [2, -2, 53, 13], [3, -2, 63, 6], [4, -2, 67, 6], [5, -2, 75, 13], [6, -2, 76, 13],
		# Row y_floor - 1: rooted flush into emerald grass
		[0, -1, 52, 14], [1, -1, 53, 14], [2, -1, 59, 6], [3, -1, 64, 6], [4, -1, 68, 6], [5, -1, 75, 14], [6, -1, 76, 14]
	]
	for c in cells:
		back.set_cell(Vector2i(x0 + int(c[0]), y_floor + int(c[1])), 0, Vector2i(int(c[2]), int(c[3]) + yo))


static func _paint_moss_mound(back: TileMapLayer, x0: int, y_floor: int, w: int, h: int, yo: int = 56) -> void:
	# Seamless organic mossy rock ridge with sloped ends & richly textured interior (ZERO gaps/black boxes!)
	var top_y: int = y_floor - h
	for dy in range(h):
		var y: int = top_y + dy
		if dy == 0:
			# Top mossy ridge inset by 2 on left & right with lush peak
			for x in range(x0 + 2, x0 + w - 2):
				var col: int = 58 + ((x - x0) % 12)
				back.set_cell(Vector2i(x, y), 0, Vector2i(col, 4 + yo))
		elif dy == 1:
			# Sloped left shoulder (73..74, 4..5), mossy sub-top, sloped right shoulder (53..54, 4..5)
			back.set_cell(Vector2i(x0, y), 0, Vector2i(73, 4 + yo))
			back.set_cell(Vector2i(x0 + 1, y), 0, Vector2i(74, 4 + yo))
			for x in range(x0 + 2, x0 + w - 2):
				back.set_cell(Vector2i(x, y), 0, Vector2i(58 + ((x - x0) % 12), 5 + yo))
			back.set_cell(Vector2i(x0 + w - 2, y), 0, Vector2i(53, 4 + yo))
			back.set_cell(Vector2i(x0 + w - 1, y), 0, Vector2i(54, 4 + yo))
		else:
			# Lower textured mossy cliff body with solid left/right edges
			back.set_cell(Vector2i(x0, y), 0, Vector2i(52, 12 + (dy % 6) + yo))
			back.set_cell(Vector2i(x0 + 1, y), 0, Vector2i(53, 12 + (dy % 6) + yo))
			for x in range(x0 + 2, x0 + w - 2):
				back.set_cell(Vector2i(x, y), 0, Vector2i(58 + ((x - x0 + dy * 3) % 12), 6 + yo))
			back.set_cell(Vector2i(x0 + w - 2, y), 0, Vector2i(75, 12 + (dy % 6) + yo))
			back.set_cell(Vector2i(x0 + w - 1, y), 0, Vector2i(76, 12 + (dy % 6) + yo))


static func _paint_chasm_backdrop(back: TileMapLayer, x0: int, x1: int, y0: int, y1: int, yo: int = 56) -> void:
	# Recessed dark mossy rock wall behind the chasm floor
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var row: int = 4 if y == y0 else (5 if y == y0 + 1 else 6)
			back.set_cell(Vector2i(x, y), 0, Vector2i(58 + (absi(x) % 12), row + yo))


static func _paint_temple_parapet_foliage(back: TileMapLayer, tx0: int, fy: int, yo: int = 56) -> void:
	# Subtle dark blue-moss tufts peeking just behind the temple's skull-rune parapet (exact image5.png!)
	for x in [tx0 + 3, tx0 + 4, tx0 + 5, tx0 + 11, tx0 + 12]:
		back.set_cell(Vector2i(x, fy - 3), 0, Vector2i(58 + (absi(x) % 12), 4 + yo))
		back.set_cell(Vector2i(x, fy - 2), 0, Vector2i(58 + (absi(x) % 12), 5 + yo))


static func _paint_dark_torch_pillar(decor: TileMapLayer, x: int, y_floor: int, height_tiles: int, kit, root: Node2D) -> void:
	# Exact image5.png right-side tall dark-slate torch obelisk (shaft + flared skull bowl cap + blue flame)
	var top_y: int = y_floor - height_tiles
	for y in range(top_y + 1, y_floor):
		decor.set_cell(Vector2i(x, y), 1, Vector2i(25, 14 + ((y - top_y) % 2)))
	# Flared dark-slate torch cap (3w)
	decor.set_cell(Vector2i(x - 1, top_y), 1, Vector2i(20, 17))
	decor.set_cell(Vector2i(x, top_y), 1, Vector2i(20, 30))
	decor.set_cell(Vector2i(x + 1, top_y), 1, Vector2i(23, 17))
	# Blue flame rising cleanly from bowl center
	kit.add_anim_prop(root, "torch_blue_stand", float(x) + 0.5, float(top_y) + 0.25)
