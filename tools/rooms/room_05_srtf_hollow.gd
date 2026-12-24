extends RefCounted

const PAL := 1 # Set 1 Palette 1: Crimson-Trimmed Subterranean Stone Dungeon
const OFF := Vector2i(1, 25) # Verified Set 1 Pal 1 Left Main offset

static func build(kit) -> void:
	var r: Dictionary = kit.create_room_base(
		"05_srtf_hollow", 100, true, false,
		Color(0.95, 0.92, 0.98, 1.0),
		Color(0.56, 0.50, 0.62, 1.0),
		Color(0.32, 0.88, 0.98, 0.78),
		Vector2(6.0 * kit.TILE, kit.FLOOR_PX_Y)
	)
	var root: Node2D = r["root"]
	var back: TileMapLayer = r["back_wall"]
	var decor: TileMapLayer = r["back_decor"]
	var ground: TileMapLayer = r["ground"]
	var fore: TileMapLayer = r["fore_decor"]

	# ==========================================================================
	# 1. SUBTERRANEAN BEDROCK BACKING & BACKGROUND MASONRY (exact image3.png!)
	# ==========================================================================
	# Solid subterranean black fill on BackWallLayer above every stepped ceiling (behind iron grates!)
	kit.paint_castle_fill(back, -4, 8, -4, 11, PAL)
	kit.paint_castle_fill(back, 9, 22, -4, 9, PAL)
	kit.paint_castle_fill(back, 23, 41, -4, 7, PAL)
	kit.paint_castle_fill(back, 42, 65, -4, 5, PAL)
	kit.paint_castle_fill(back, 66, 93, -4, 8, PAL)
	kit.paint_castle_fill(back, 94, 104, -4, 11, PAL)

	# Zone 1: West Dungeon Entry (x=-4..23)
	kit.paint_castle_masonry(back, -4, 8, 12, 21, PAL)
	kit.paint_castle_masonry(back, 9, 23, 10, 21, PAL)
	kit.paint_castle_ceiling_trim(back, -4, 8, 12, PAL)
	kit.paint_castle_ceiling_trim(back, 9, 22, 10, PAL)

	# Zone 2: Center Multi-Tier Scaffolding, Lower Alcove & Prison Shaft (x=23..65)
	kit.paint_castle_masonry(back, 23, 42, 8, 21, PAL)
	kit.paint_castle_masonry(back, 43, 65, 6, 21, PAL)
	kit.paint_castle_masonry(back, 23, 52, 22, 28, PAL) # Lower Dungeon Alcove masonry
	kit.paint_castle_ceiling_trim(back, 23, 41, 8, PAL)
	kit.paint_castle_ceiling_trim(back, 44, 64, 6, PAL)

	# Zone 3: East Spectral Phantom Chamber & Exit Archway (x=66..104)
	kit.paint_castle_masonry(back, 66, 93, 9, 21, PAL)
	kit.paint_castle_masonry(back, 94, 104, 12, 21, PAL)
	kit.paint_castle_ceiling_trim(back, 66, 93, 9, PAL)
	kit.paint_castle_ceiling_trim(back, 94, 104, 12, PAL)

	# ==========================================================================
	# 2. STEPPED CRIMSON-TRIMMED CEILINGS & VERTICAL IRON GRATES (image3.png!)
	# ==========================================================================
	# Zone 1 West Entry stepped ceiling: y=10..11 (x=-4..8) -> steps up to y=8..9 (x=9..22)
	kit.paint_castle_ceiling(ground, -4, 8, 10, 11, PAL)
	kit.paint_castle_ceiling(ground, 9, 22, 8, 9, PAL)
	_paint_ceiling_riser(ground, 8, 8, 11, true)
	# Sculpted hanging stone ceiling rib in West Entry (iconic image3.png top-left!)
	_paint_hanging_rib(ground, 14, 8, 12)
	for gx in [2, 6]:
		kit.paint_castle_ceiling_grate(decor, gx, 8, PAL)
	for gx in [11, 15, 19]:
		kit.paint_castle_ceiling_grate(decor, gx, 6, PAL)

	# Zone 2A Upper Prison Hall ceiling: y=6..7 (x=23..41)
	kit.paint_castle_ceiling(ground, 23, 41, 6, 7, PAL)
	_paint_ceiling_riser(ground, 22, 6, 9, true)
	for gx in [25, 30, 35, 39]:
		kit.paint_castle_ceiling_grate(decor, gx, 4, PAL)

	# Zone 2B Tall Double-Jump Prison Shaft ceiling: y=4..5 (x=44..65, 4 full tiles above egg ledge!)
	kit.paint_castle_ceiling(ground, 44, 65, 4, 5, PAL)
	# Thick 3-tile bedrock shaft wall (x=41..43, y=4..12) framing the cobwebbed upper egg alcove!
	_paint_thick_pillar_wall(ground, 41, 4, 12)
	for gx in [46, 51, 56, 61]:
		kit.paint_castle_ceiling_grate(decor, gx, 2, PAL)

	# Zone 3 East Phantom Chamber ceiling: y=7..8 (x=66..93) -> Exit archway y=10..11 (x=94..104)
	kit.paint_castle_ceiling(ground, 66, 93, 7, 8, PAL)
	_paint_ceiling_riser(ground, 65, 4, 8, false)
	for gx in [69, 74, 79, 84, 89]:
		kit.paint_castle_ceiling_grate(decor, gx, 5, PAL)

	kit.paint_castle_ceiling(ground, 94, 104, 10, 11, PAL)
	_paint_ceiling_riser(ground, 93, 7, 11, false)
	for gx in [96, 100]:
		kit.paint_castle_ceiling_grate(decor, gx, 8, PAL)

	# ==========================================================================
	# 3. MULTI-TIER FLOORS, SHAFT WALLS, 45-DEG STAIRCASE & CULVERTS (image3.png!)
	# ==========================================================================
	# Zone 1 West Entry floor (y=22, seamless West entry at DOOR_Y=22)
	kit.paint_castle_floor(ground, -4, 23, 22, 32, PAL)
	# Crisp right-facing shaft wall edge on x=23 (y=23..28) dropping to Lower Alcove
	_paint_wall_face(ground, 23, 23, 28, true)
	# Iron-grated sewer culverts embedded under floor trim
	kit.paint_castle_culvert(ground, 6, 23, PAL)
	kit.paint_castle_culvert(ground, 16, 23, PAL)

	# Zone 2 Lower Dungeon Alcove floor (y=29, x=23..53, 5 full tiles = 80px headroom!)
	kit.paint_castle_floor(ground, 23, 53, 29, 32, PAL)
	kit.paint_castle_culvert(ground, 29, 29, PAL)
	kit.paint_castle_culvert(ground, 40, 29, PAL)

	# Zone 2A Upper Prison Deck (y=22, x=30..43) — thin stone floor + red-trimmed underside soffit (y=23)
	kit.paint_castle_floor(ground, 30, 43, 22, 22, PAL)
	kit.paint_castle_ceiling(ground, 31, 42, 23, 23, PAL)
	# Crisp finished end-caps on Upper Prison Deck edges (x=30 & x=43)
	ground.set_cell(Vector2i(30, 22), kit.SRC_CASTLE, Vector2i(12 + OFF.x, 20 + OFF.y))
	ground.set_cell(Vector2i(30, 23), kit.SRC_CASTLE, Vector2i(31 + OFF.x, 11 + OFF.y))
	ground.set_cell(Vector2i(43, 22), kit.SRC_CASTLE, Vector2i(29 + OFF.x, 20 + OFF.y))
	ground.set_cell(Vector2i(43, 23), kit.SRC_CASTLE, Vector2i(10 + OFF.x, 11 + OFF.y))

	# Zone 2 West Vertical Timber Drop Shaft (x=24..29):
	# Upper one-way timber landing x=24..26 at y=22 (leaves 3-tile open drop chute x=27..29!)
	kit.paint_timber_scaffold(ground, decor, 24, 3, 22, 29, [25])
	# Mid-shaft staggered one-way timber walkway x=26..29 at y=25
	kit.paint_timber_scaffold(ground, decor, 26, 4, 25, 29, [28])
	# Tiny corbelled bracket shelf on left shaft wall (exact image3.png bottom-left!)
	kit.paint_castle_corbel_ledge(ground, decor, 24, 2, 27, PAL, "left")

	# Zone 2 Center 45-Degree Stone Staircase with Sloped Underside (x=45..51, y=29 -> y=22!)
	# Smoothly connects Lower Dungeon Alcove (y=29) right up to Barricade Corridor (y=22)
	kit.paint_castle_stairs_45_up(ground, 45, 29, 7, PAL, false)

	# Zone 2B Barricade Corridor & Zone 3 Phantom Chamber floor (y=22, x=52..104, seamless East exit!)
	kit.paint_castle_floor(ground, 52, 104, 22, 32, PAL)
	# Crisp left-facing vertical stone wall on x=52 (y=23..28) grounding the top of the 45-deg stairs
	_paint_wall_face(ground, 52, 23, 28, false)
	# Under-floor iron-grated sewer culverts (image3.png middle-right + Phantom chamber!)
	kit.paint_castle_culvert(ground, 57, 23, PAL)
	kit.paint_castle_culvert(ground, 73, 23, PAL)
	kit.paint_castle_culvert(ground, 86, 23, PAL)

	# ==========================================================================
	# 4. TIMBER SCAFFOLDING, ASCENDING DOUBLE-JUMP SHAFT & UPPER LEDGES
	# ==========================================================================
	# Visual heavy ceiling timber crossbeams & floor-to-ceiling posts (exact image3.png framing!)
	kit.paint_timber_scaffold(decor, decor, 9, 14, 10, 22, [12, 20])
	kit.paint_timber_scaffold(decor, decor, 24, 18, 8, 22, [26, 33, 40])
	kit.paint_timber_scaffold(decor, decor, 44, 21, 6, 22, [55])

	# One-way climbing platforms in the Center Double-Jump Prison Shaft (x=44..64):
	# Step 1 (y=19): floating stone slab bridging cleanly over the stairwell opening
	kit.paint_castle_corbel_ledge(ground, decor, 44, 4, 19, PAL, "floating")
	# Step 2 (y=18): heavy one-way timber scaffolding in right half of shaft (post at x=60 clear of windows & barricade!)
	kit.paint_timber_scaffold(ground, decor, 56, 7, 18, 22, [60])
	# Step 3 (y=14): floating corbelled stone ledge (4 tiles above y=18, easy single/double jump!)
	kit.paint_castle_corbel_ledge(ground, decor, 49, 6, 14, PAL, "floating")
	# Step 4 (y=10): UPPER COBWEBBED PRISON LEDGE anchored to x=43 shaft wall (egg_05_astral + crystals!)
	kit.paint_castle_corbel_ledge(ground, decor, 44, 6, 10, PAL, "left")

	# Zone 3 East Spectral Phantom Chamber upper Double-Jump stone ledge (shard_05_b)
	kit.paint_castle_corbel_ledge(ground, decor, 76, 8, 14, PAL, "floating")

	# ==========================================================================
	# 5. ARCHITECTURAL DECOR: PRISON DOORS, WINDOWS, COBWEBS, CHAINS, PROPS
	# ==========================================================================
	# Baseboard skirting along walkable floors
	kit.paint_castle_baseboard(decor, 0, 23, 22, PAL, false)
	kit.paint_castle_baseboard(decor, 30, 43, 22, PAL, false)
	kit.paint_castle_baseboard(decor, 24, 45, 29, PAL, false)
	kit.paint_castle_baseboard(decor, 52, 65, 22, PAL, false)
	kit.paint_castle_baseboard(decor, 66, 99, 22, PAL, true) # Runic skirting in Phantom Chamber

	# --- Zone 1 West Entry Props ---
	kit.paint_tapestry(decor, 3, 12, 0, "narrow") # Tattered muted dungeon banner (image3.png left!)
	kit.paint_castle_barred_window(decor, 5, 17, PAL)
	kit.paint_castle_barred_window(decor, 17, 17, PAL)
	_paint_chain_clean(decor, 10, 10, 14, "double")
	_paint_chain_clean(decor, 18, 10, 13, "triple")
	kit.paint_crate(decor, 4, 22)
	kit.paint_crate(decor, 5, 22)
	kit.paint_wall_weapon(decor, 21, 16, "spear")
	kit.paint_cobweb(decor, 9, 10, "tl")

	# --- Zone 2A Upper Prison Hall & Drop Shaft Props (image3.png!) ---
	kit.paint_cobweb(decor, 24, 23, "tl") # Cobweb right under upper shaft timber beam!
	kit.paint_cobweb(decor, 35, 8, "wide")
	_paint_chain_clean(decor, 28, 8, 13, "triple")
	_paint_chain_clean(decor, 38, 8, 11, "double")
	kit.paint_castle_prison_door(decor, 35, 22, PAL) # Iron-barred prison door in upper deck!
	kit.paint_crate(decor, 38, 22)
	kit.paint_castle_wall_vent(decor, 31, 18, PAL)

	# --- Zone 2 Lower Dungeon Alcove Props (image3.png bottom!) ---
	kit.paint_castle_barred_window(decor, 26, 25, PAL)
	kit.paint_weapon_rack(decor, 31, 29, "halberd")
	kit.paint_castle_prison_door(decor, 36, 29, PAL) # Lower dungeon prison cell door!
	_paint_chain_clean(decor, 34, 24, 26, "double")
	_paint_chain_clean(decor, 43, 24, 26, "single")
	kit.paint_skulls(decor, 30, 29, false)
	kit.paint_cobweb(decor, 24, 24, "narrow")

	# --- Zone 2B Ascending Prison Shaft & Barricade Corridor Props (image3.png center-right!) ---
	# Dense cobwebs draping directly above egg_05_astral & glowing blue crystal clusters!
	kit.paint_cobweb(decor, 44, 6, "tl")
	kit.paint_cobweb(decor, 46, 6, "wide")
	kit.paint_cobweb(decor, 48, 6, "tr")
	kit.paint_cobweb(decor, 44, 8, "narrow")
	_paint_chain_clean(decor, 57, 6, 11, "triple")
	_paint_chain_clean(decor, 62, 6, 10, "double")
	kit.paint_castle_barred_window(decor, 53, 18, PAL)
	kit.paint_barricade(decor, 57, 22) # Wooden dungeon barricade (exact image3.png, clear of post at x=60!)
	kit.paint_castle_barred_window(decor, 62, 18, PAL)
	kit.paint_crate(decor, 64, 22)
	kit.paint_crate(decor, 65, 22)

	# --- Zone 3 East Spectral Phantom Chamber Props ---
	# Stone pilasters with carved relief plaques framing the boss arena
	kit.paint_castle_pilaster(decor, 68, 9, 21, PAL, "skull")
	kit.paint_castle_pilaster(decor, 79, 9, 21, PAL, "sword")
	kit.paint_castle_pilaster(decor, 90, 9, 21, PAL, "skull")
	# Deep emerald-teal tattered tapestries (Set 1 Decor Palette 2!)
	kit.paint_tapestry(decor, 72, 9, 2, "tall")
	kit.paint_tapestry(decor, 84, 9, 2, "tall")
	kit.paint_tapestry(decor, 95, 11, 2, "short")
	kit.paint_castle_barred_window(decor, 73, 18, PAL)
	kit.paint_castle_barred_window(decor, 84, 18, PAL)
	_paint_chain_clean(decor, 71, 9, 13, "double")
	_paint_chain_clean(decor, 88, 9, 13, "double")
	kit.paint_cobweb(decor, 66, 9, "tl")
	kit.paint_cobweb(decor, 92, 9, "tr")
	kit.paint_crate(decor, 93, 22)
	kit.paint_skulls(decor, 94, 22, true)
	# Foreground subtle chains hanging slightly in front for depth (ForeDecorLayer)
	_paint_chain_clean(fore, 29, 8, 10, "single")
	_paint_chain_clean(fore, 63, 6, 8, "single")

	# ==========================================================================
	# 6. ANIMATED LIGHTING, SHRINE, SIGNPOST, COLLECTIBLES, BOSS & TRANSITIONS
	# ==========================================================================
	# West Dungeon Entry
	kit.add_shrine(root, 9.5, 22)
	kit.add_signpost(root, 15.5, 22, "srtf")
	kit.add_anim_prop(root, "torch_warm_angled", 7.2, 19.0, false)
	kit.add_anim_prop(root, "torch_warm_angled", 19.2, 18.0, true)

	# Center Prison Hall, Lower Alcove & Cobwebbed Crystal Ledge
	kit.add_anim_prop(root, "torch_warm_angled", 33.8, 19.0, false)
	kit.add_anim_prop(root, "torch_warm_stand", 39.5, 27.5, false) # Upright wall sconce in lower alcove!
	kit.add_anim_prop(root, "torch_warm_angled", 44.5, 13.5, false) # Angled torch under egg ledge!
	kit.add_anim_prop(root, "torch_warm_stand", 60.5, 19.8, false) # Upright wall sconce by barricade!

	# Glowing blue crystal clusters (lower dungeon corners + cobwebbed upper egg ledge!)
	kit.add_anim_prop(root, "crystal", 24.6, 29.0)
	kit.add_anim_prop(root, "crystal", 43.2, 29.0)
	kit.add_anim_prop(root, "crystal", 44.8, 10.0)
	kit.add_anim_prop(root, "crystal", 45.8, 10.0)
	kit.add_anim_prop(root, "crystal", 48.8, 10.0)

	# Collectibles (shard_05_a in lower dungeon alcove, egg_05_astral on cobwebbed upper ledge, shard_05_b in Phantom chamber)
	kit.add_shard(root, "shard_05_a", 41.4, 27.5)
	kit.add_egg(root, "egg_05_astral", 47.3, 10)
	kit.add_shard(root, "shard_05_b", 80.0, 12.5)

	# East Spectral Phantom Chamber hanging lanterns & SRTF Boss
	kit.add_anim_prop(root, "lantern", 73.5, 9.0)
	kit.add_anim_prop(root, "lantern", 85.5, 9.0)
	kit.add_enemy(root, "phantom", 80.0, kit.DOOR_Y)

	# Seamless West & East Room Transitions at exact DOOR_Y=22 (352.0px)
	kit.add_transition(root, "FromCrypt", 1.0, kit.DOOR_Y, 0, "res://levels/forest/04_priority_crypt.tscn", "ToHollow", 8)
	kit.add_transition(root, "ToSanctum", 98.5, kit.DOOR_Y, 1, "res://levels/forest/06_dragon_sanctum.tscn", "FromHollow", 8)

	kit.save_room(root, "res://levels/forest/05_srtf_hollow.tscn")

# ==============================================================================
# ROOM-LOCAL PAL 1 ARCHITECTURAL STEP, RIB & CONTINUOUS CHAIN HELPERS
# ==============================================================================

static func _paint_chain_clean(decor: TileMapLayer, x: int, y0: int, y1: int, style: String = "single") -> void:
	# Continuous chain links (rows 1..2) with bottom end cap (row 3) ONLY on the final tile y1 -> ZERO mid-chain gaps!
	var col: int = 12 if style == "double" else (16 if style == "triple" else 14)
	for y in range(y0, y1 + 1):
		var row: int = 3 if y == y1 else (1 + ((y - y0) % 2))
		decor.set_cell(Vector2i(x, y), 3, Vector2i(col, row))

static func _paint_wall_face(ground: TileMapLayer, x: int, y0: int, y1: int, facing_right: bool) -> void:
	# Pal 1 vertical wall face: col 10+OFF.x faces RIGHT (solid L, air R); col 31+OFF.x faces LEFT (air L, solid R)
	var col: int = (10 if facing_right else 31) + OFF.x
	for y in range(y0, y1 + 1):
		var row: int = 11 + ((y - y0) % 8) + OFF.y
		ground.set_cell(Vector2i(x, y), 2, Vector2i(col, row))

static func _paint_ceiling_riser(ground: TileMapLayer, x: int, y_top: int, y_bot: int, step_up_right: bool) -> void:
	# Crisp vertical stone riser joining two stepped ceiling heights cleanly
	var face_col: int = (10 if step_up_right else 31) + OFF.x
	for y in range(y_top, y_bot + 1):
		if y == y_top:
			ground.set_cell(Vector2i(x, y), 2, Vector2i(14 + OFF.x, 3 + OFF.y))
		elif y == y_bot:
			ground.set_cell(Vector2i(x, y), 2, Vector2i(face_col, 18 + OFF.y))
		else:
			ground.set_cell(Vector2i(x, y), 2, Vector2i(face_col, 11 + ((y - y_top) % 8) + OFF.y))

static func _paint_hanging_rib(ground: TileMapLayer, x0: int, y_top: int, y_bot: int) -> void:
	# 3-tile-wide crimson-trimmed bedrock ceiling rib (left face, black core, right face — image3.png top-left!)
	for y in range(y_top + 1, y_bot):
		var row: int = 11 + ((y - y_top) % 8) + OFF.y
		ground.set_cell(Vector2i(x0, y), 2, Vector2i(31 + OFF.x, row))
		ground.set_cell(Vector2i(x0 + 1, y), 2, Vector2i(2 + OFF.x, 9 + OFF.y))
		ground.set_cell(Vector2i(x0 + 2, y), 2, Vector2i(10 + OFF.x, row))
	ground.set_cell(Vector2i(x0, y_bot), 2, Vector2i(15 + OFF.x, 4 + OFF.y))
	ground.set_cell(Vector2i(x0 + 1, y_bot), 2, Vector2i(16 + OFF.x, 4 + OFF.y))
	ground.set_cell(Vector2i(x0 + 2, y_bot), 2, Vector2i(17 + OFF.x, 4 + OFF.y))

static func _paint_thick_pillar_wall(ground: TileMapLayer, x0: int, y_top: int, y_bot: int) -> void:
	# 3-tile-wide vertical crimson-trimmed bedrock shaft wall (left face, solid black core, right face!)
	ground.set_cell(Vector2i(x0, y_top), 2, Vector2i(15 + OFF.x, 3 + OFF.y))
	ground.set_cell(Vector2i(x0 + 1, y_top), 2, Vector2i(16 + OFF.x, 3 + OFF.y))
	ground.set_cell(Vector2i(x0 + 2, y_top), 2, Vector2i(17 + OFF.x, 3 + OFF.y))
	for y in range(y_top + 1, y_bot):
		var row: int = 11 + ((y - y_top) % 8) + OFF.y
		ground.set_cell(Vector2i(x0, y), 2, Vector2i(31 + OFF.x, row))
		ground.set_cell(Vector2i(x0 + 1, y), 2, Vector2i(2 + OFF.x, 9 + OFF.y))
		ground.set_cell(Vector2i(x0 + 2, y), 2, Vector2i(10 + OFF.x, row))
	ground.set_cell(Vector2i(x0, y_bot), 2, Vector2i(15 + OFF.x, 4 + OFF.y))
	ground.set_cell(Vector2i(x0 + 1, y_bot), 2, Vector2i(16 + OFF.x, 4 + OFF.y))
	ground.set_cell(Vector2i(x0 + 2, y_bot), 2, Vector2i(17 + OFF.x, 4 + OFF.y))
