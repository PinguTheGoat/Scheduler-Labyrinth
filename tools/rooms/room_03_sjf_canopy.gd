extends RefCounted

# Room 03: SJF Canopy & Outer Castle Battlements
# References:
# - West/Center: TileMap References and Terrain/image6.png (overgrown cliff cave arch + stone stair)
# - East: TileMap References and Terrain/image1.png right side (castle outer battlements overlooking crimson dusk citadel)
static func build(kit) -> void:
	var r: Dictionary = kit.create_room_base(
		"03_sjf_canopy", 100, true, true,
		Color(0.96, 0.94, 0.96, 1.0),
		Color(0.96, 0.90, 0.92, 1.0),
		Color(0.55, 0.95, 0.72, 0.70),
		Vector2(6.0 * kit.TILE, kit.FLOOR_PX_Y)
	)
	var root: Node2D = r["root"]
	var back: TileMapLayer = r["back_wall"]
	var decor: TileMapLayer = r["back_decor"]
	var ground: TileMapLayer = r["ground"]
	var fore: TileMapLayer = r["fore_decor"]

	# ==========================================================================
	# 1. WEST MOSSY ENTRY (x = -4..21, Set 2 Palette 2 teal-moss, y = 22)
	#    Matches Room 02 East seamless doorway at DOOR_Y = 22 (352.0px)
	# ==========================================================================
	kit.paint_terrain_grass_block(ground, -4, 21, 22, 32, 2, false, false)
	kit.scatter_wildflowers(decor, 3, 20, 22, 2)
	kit.scatter_pebbles(decor, 2, 19, 22, 2)

	# Weathered mossy ruins backdrop framing the West sanctuary threshold
	kit.paint_ruins_parapet(back, 3, 7, 22, true)
	kit.paint_ruins_obelisk(back, 11, 22, true, false)
	kit.add_anim_prop(root, "torch_blue_stand", 12.0, 22.0)

	# Interactive West Entry entities
	kit.add_shrine(root, 8.5, 22)
	kit.add_signpost(root, 15.5, 22, "sjf")

	# ==========================================================================
	# 2. CENTER OVERGROWN CLIFF & SCULPTED CAVE ARCH (x = 22..56, image6.png!)
	#    - Smooth mossy descent (y=22 -> y=24) beneath a multi-tiered sculpted cliff
	#    - Organic curved rocky cave arch framing the crimson dusk citadel sky
	#    - Lower mossy path with glowing crystals, shard_03_a, dark ruin parapet & stone stair
	#    - Upper cliff path reached via Double Jump -> brick SecretWall -> egg_03_emerald
	# ==========================================================================

	# Gentle grassy slope down into the shaded mossy grotto (y=22 -> y=24)
	kit.paint_terrain_slope_down(ground, 22, 23, 3, 2, true, 32)
	kit.paint_terrain_slope_down(ground, 25, 24, 3, 2, true, 32)
	kit.paint_terrain_grass_block(ground, 28, 45, 24, 32, 2, false, false)
	kit.scatter_wildflowers(decor, 28, 44, 24, 2)

	# One-way weathered wooden cavern step-up platform (y=18) for smooth climb to upper cliff
	kit.paint_ruins_wood_bridge(ground, back, 22, 26, 18, 24, [23, 25])

	# Sculpted BackWall cave arch framing (organic tapered rock arches with curved haunches, ZERO black voids!)
	var yo2: int = kit.terrain_y_off(2)
	# Lower cave arch left pier (x=28..31, widest at overhang ceiling & floor base, tapered mid-arch)
	kit.paint_terrain_cliff_wall(back, 28, 16, 23, true, 2, false)
	kit.paint_terrain_cliff_wall(back, 29, 17, 22, false, 2, false)
	# Organic flared rock haunch at top-right of lower pillar (x=30..31, y=16..17) & rocky slope base (x=30..31, y=23)
	back.set_cell(Vector2i(30, 16), kit.SRC_TERRAIN, Vector2i(34, 21 + yo2))
	back.set_cell(Vector2i(31, 16), kit.SRC_TERRAIN, Vector2i(35, 21 + yo2))
	back.set_cell(Vector2i(30, 17), kit.SRC_TERRAIN, Vector2i(32, 24 + yo2))
	back.set_cell(Vector2i(30, 22), kit.SRC_TERRAIN, Vector2i(9, 4 + yo2))
	back.set_cell(Vector2i(31, 22), kit.SRC_TERRAIN, Vector2i(10, 4 + yo2))
	back.set_cell(Vector2i(30, 23), kit.SRC_TERRAIN, Vector2i(9, 5 + yo2))
	back.set_cell(Vector2i(31, 23), kit.SRC_TERRAIN, Vector2i(10, 5 + yo2))

	# Upper cave arch left pier (x=29..32, organic curved haunch meeting roof & mossy base flare)
	kit.paint_terrain_cliff_wall(back, 29, 8, 12, true, 2, false)
	kit.paint_terrain_cliff_wall(back, 30, 9, 11, false, 2, false)
	back.set_cell(Vector2i(31, 8), kit.SRC_TERRAIN, Vector2i(34, 21 + yo2))
	back.set_cell(Vector2i(32, 8), kit.SRC_TERRAIN, Vector2i(35, 21 + yo2))
	back.set_cell(Vector2i(31, 9), kit.SRC_TERRAIN, Vector2i(32, 24 + yo2))
	back.set_cell(Vector2i(31, 12), kit.SRC_TERRAIN, Vector2i(9, 4 + yo2))
	back.set_cell(Vector2i(32, 12), kit.SRC_TERRAIN, Vector2i(10, 4 + yo2))

	# Main sculpted mossy cliff overhang (two-tiered curved rocky belly — exact image6.png!)
	kit.paint_terrain_floating_overhang(ground, decor, 28, 51, 13, 3, 2, true, false)
	# Deeper sculpted central rocky belly (x=32..47 dips to y=16 with hanging stalactites at y=17!)
	kit.paint_terrain_ceiling(ground, decor, 32, 47, 15, 16, 2, true, true, true)
	# Smooth solid core connecting overhang wings and central belly
	kit.paint_terrain_fill(ground, 33, 46, 14, 15, 2)

	# Continuous Multi-Tiered Upper Cliff Crown & Arch Roof (x=29..51, ZERO vertical cracks!)
	# Upper craggy peak crown y=0..4 (x=37..48) with smooth mossy slopes down to y=5 on both sides
	kit.paint_terrain_fill(ground, 39, 46, 0, 4, 2)
	kit.paint_terrain_cliff_wall(ground, 37, 0, 4, true, 2, false)
	kit.paint_terrain_cliff_wall(ground, 47, 0, 4, false, 2, false)
	kit.paint_terrain_slope_up(ground, 34, 5, 3, 2, true, 5)
	kit.paint_terrain_slope_down(ground, 49, 5, 3, 2, true, 5)
	# Continuous unbroken mossy roof deck across x=29..33 (left arch brow) seamlessly into x=34..51
	kit.paint_terrain_grass_block(ground, 29, 33, 5, 6, 2, true, false)
	kit.paint_terrain_fill(ground, 34, 49, 5, 6, 2)
	# Single unbroken rocky ceiling underside spanning x=29..50 (zero seam at x=35..36!)
	kit.paint_terrain_ceiling(ground, decor, 29, 50, 6, 7, 2, true, false, false)
	# Hanging stalactites over open upper cave walk (keeping SecretWall x=42..49 flush!)
	kit.paint_terrain_ceiling(ground, decor, 33, 41, 6, 7, 2, false, false, true)
	# Continuous organic right cliff wall closing the secret alcove (x=50..51, y=6..12)
	kit.paint_terrain_cliff_wall(ground, 50, 6, 12, false, 2, false)

	# Glowing crimson/teal cave vine & moss accents inside the cave mouth (image6.png!)
	kit.scatter_wildflowers(decor, 33, 38, 13, 1) # Subtle crimson glowing cave-moss tufts
	kit.scatter_wildflowers(decor, 29, 32, 13, 2)
	kit.scatter_wildflowers(decor, 39, 41, 13, 2)
	kit.add_anim_prop(root, "crystal", 31.5, 24.0)
	kit.add_anim_prop(root, "crystal", 38.5, 24.0)
	kit.add_anim_prop(root, "torch_blue_stand", 41.5, 24.0)

	# Recessed Upper Ruin Alcove concealed by full-width Brick SecretWall (x=42..49, y=8..12)
	kit.paint_castle_masonry(back, 42, 49, 8, 12, 0)
	kit.add_secret_wall(root, 46.0, 10.5, 8, 5, "brick")
	kit.add_egg(root, "egg_03_emerald", 48.0, 13)
	kit.add_anim_prop(root, "crystal", 46.5, 13.0)

	# Lower mossy path shard tucked beneath the glowing cave arch
	kit.add_shard(root, "shard_03_a", 35.5, 22.5)

	# Dark-slate ruined parapet & broken pillars behind the lower grass (exact image6.png center!)
	kit.paint_ruins_parapet(back, 40, 52, 24, true)
	kit.paint_ruins_obelisk(back, 42, 24, true, false)
	kit.paint_ruins_obelisk(back, 47, 24, true, false)

	# Smooth diagonal Set 2 stone staircase rising from lower grass (y=24) up to stone terrace (y=22)
	kit.paint_ruins_stone_terrace(ground, 46, 49, 24, 32, 2)
	kit.paint_ruins_stair_up(ground, 50, 24, 2, 32)
	kit.paint_ruins_stair_up(ground, 52, 23, 2, 32)
	kit.paint_ruins_stone_terrace(ground, 54, 56, 22, 32, 2)
	# Warm stone altar parapet & blue-torch shrine pillar at top of stairs (image6.png right!)
	kit.paint_ruins_parapet(back, 54, 56, 22, false)
	kit.paint_ruins_obelisk(back, 54, 22, false, false)
	kit.add_anim_prop(root, "torch_blue_stand", 55.0, 18.0)

	# ==========================================================================
	# 3. EAST CASTLE OUTER BATTLEMENTS (x = 57..104, EXACT image1.png right side!)
	#    - Set 1 Palette 0 green-trimmed stone castle walkway at y = 22 (352.0px)
	#    - Open viaduct colonnade below walkway (y=25..31) with grand tall fluted columns
	#      overlooking the crimson dusk Gothic Citadel City!
	#    - West Watchtower archway with tattered crimson tapestry + cantilevered wood balcony
	#    - Continuous stone masonry + crenellated battlements + warm torches on parapet piers
	#    - Halberd weapon rack, SentinelEnemy (SJF), East cantilevered wood balcony (shard_03_b)
	#    - Seamless Castle Gatehouse doorway into Room 04 Priority Crypt
	# ==========================================================================

	# Continuous Set 1 Palette 0 stone castle floor deck (2 tiles solid thick, y=22..23)
	kit.paint_castle_floor(ground, 57, 104, 22, 23, 0, false)
	# Solid bridge abutments on West (x=57..62) and East Gatehouse (x=91..104) with darkened culverts
	kit.paint_castle_fill(ground, 57, 62, 24, 32, 0)
	kit.paint_castle_fill(back, 59, 60, 23, 24, 0)
	kit.paint_castle_culvert(ground, 59, 22, 0)
	kit.paint_castle_fill(ground, 91, 104, 24, 32, 0)
	kit.paint_castle_fill(back, 93, 94, 23, 24, 0)
	kit.paint_castle_culvert(ground, 93, 22, 0)

	# Open-air viaduct colonnade BELOW the battlements walkway (x=63..90, y=24..32 — image1.png bottom-right!)
	kit.paint_castle_ceiling(ground, 63, 90, 24, 24, 0, false)
	kit.paint_castle_wall_block(ground, 62, 62, 24, 32, 0)
	kit.paint_castle_wall_block(ground, 91, 91, 24, 32, 0)
	# Distant lower parapet wall on back_wall behind the grand columns
	kit.paint_castle_battlements(back, 63, 90, 31)
	kit.paint_castle_floor(back, 63, 90, 32, 32, 0, false)
	# Grand tall fluted columns supporting the castle viaduct in front of lower battlements
	kit.paint_castle_fluted_column(decor, 66, 25, 31, 0)
	kit.paint_castle_fluted_column(decor, 76, 25, 31, 0)
	kit.paint_castle_fluted_column(decor, 86, 25, 31, 0)

	# West Castle Watchtower Archway (x=57..62): masonry-backed upper chamber y=5..15, open walk y=16..21!
	kit.paint_castle_masonry(back, 57, 62, 6, 21, 0)
	kit.paint_castle_ceiling_trim(back, 58, 61, 6, 0)
	kit.paint_castle_battlements(back, 57, 62, 5)
	# Crisp stone frame walls flanking the upper watchtower masonry (exact image1.png!)
	for wy in range(6, 14):
		var wrow: int = 11 + ((wy - 6) % 8)
		ground.set_cell(Vector2i(57, wy), kit.SRC_CASTLE, Vector2i(31, wrow))
		ground.set_cell(Vector2i(62, wy), kit.SRC_CASTLE, Vector2i(10, wrow))
	kit.paint_castle_floor(ground, 57, 62, 5, 5, 0, true)
	kit.paint_castle_ceiling(ground, 57, 62, 14, 15, 0, false)
	kit.paint_castle_baseboard(decor, 57, 62, 22, 0, false)
	kit.paint_castle_fluted_column(decor, 57, 16, 21, 0)
	kit.paint_castle_fluted_column(decor, 61, 16, 21, 0)
	kit.paint_tapestry(fore, 58, 7, 0, "tall") # Tattered crimson-magenta banner on weathered masonry (image1.png!)
	kit.paint_cobweb(decor, 60, 6, "tr")
	kit.paint_cobweb(decor, 59, 16, "tl")

	# Continuous Battlements Parapet Wall along walkway (x=63..90, y=17..21 — image1.png upper-right!)
	kit.paint_castle_masonry(back, 63, 90, 20, 21, 0)
	kit.paint_castle_battlements(back, 63, 90, 20)
	kit.paint_castle_baseboard(decor, 63, 90, 22, 0, false)

	# Warm torches cleanly mounted atop tall crenellated parapet piers (m==4 at x=67, 72, 77, 82, 87!)
	kit.add_anim_prop(root, "torch_warm_stand", 67.5, 17.3)
	kit.add_anim_prop(root, "torch_warm_stand", 82.5, 17.3)
	kit.add_anim_prop(root, "torch_warm_stand", 87.5, 17.3)

	# Armory Weapon Racks & props along the battlements (exact image1.png right side!)
	kit.paint_weapon_rack(decor, 69, 22, "halberd")
	kit.paint_weapon_rack(decor, 88, 22, "sword")
	kit.paint_crate(decor, 86, 22)

	# Cantilevered Wooden Balconies (one-way!) projecting from Watchtower & East Gatehouse (image1.png!)
	# West cantilever stops cleanly before x=67 torch pier; East cantilever holds shard_03_b above y=14!
	kit.paint_wood_cantilever(ground, decor, 63, 4, 14, "left")
	kit.paint_wood_cantilever(ground, decor, 83, 7, 14, "right")
	kit.add_shard(root, "shard_03_b", 86.0, 12.5)

	# SentinelEnemy (SJF) patrolling the open outer castle battlements, grounded cleanly at y=352-22
	kit.add_enemy(root, "sentinel", 75.5, kit.DOOR_Y)

	# East Castle Gatehouse Portal (x=90..104) -> seamless transition into Room 04 Castle Study!
	# Fill masonry from y=5..21 so zero crimson sky leaks behind the top-left ceiling bevel!
	kit.paint_castle_masonry(back, 90, 104, 5, 21, 0)
	kit.paint_castle_ceiling(ground, 90, 104, 0, 8, 0, false)
	kit.paint_castle_sloped_ceiling_left(ground, 90, 5, 0, true)
	kit.paint_castle_ceiling_trim(back, 90, 104, 9, 0)
	kit.paint_castle_baseboard(decor, 90, 104, 22, 0, true)
	kit.paint_castle_fluted_column(decor, 90, 9, 21, 0)
	kit.paint_castle_fluted_column(decor, 96, 9, 21, 0)
	kit.paint_castle_pilaster(decor, 93, 9, 21, 0, "sword")
	kit.paint_tapestry(decor, 98, 9, 0, "short")
	kit.paint_chain(decor, 92, 9, 13, "double")
	kit.paint_cobweb(decor, 92, 9, "tl")
	kit.add_anim_prop(root, "lantern", 94.0, 9.0)

	# ==========================================================================
	# 4. SEAMLESS WEST & EAST DOORWAY TRANSITIONS (y = 22 -> 352.0px)
	# ==========================================================================
	kit.add_transition(root, "FromGlade", 1.0, kit.DOOR_Y, 0, "res://levels/forest/02_fcfs_glade.tscn", "ToCanopy", 8)
	kit.add_transition(root, "ToCrypt", 98.5, kit.DOOR_Y, 1, "res://levels/forest/04_priority_crypt.tscn", "FromCanopy", 8)

	kit.save_room(root, "res://levels/forest/03_sjf_canopy.tscn")
