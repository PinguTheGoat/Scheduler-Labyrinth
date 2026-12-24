extends RefCounted

static func build(kit) -> void:
	var r: Dictionary = kit.create_room_base(
		"04_priority_crypt", 100, true, true,
		Color(0.95, 0.91, 0.98, 1.0),
		Color(0.92, 0.80, 0.86, 1.0),
		Color(0.75, 0.55, 0.98, 0.75),
		Vector2(6.0 * kit.TILE, kit.FLOOR_PX_Y)
	)
	var root: Node2D = r["root"]
	var back: TileMapLayer = r["back_wall"]
	var decor: TileMapLayer = r["back_decor"]
	var ground: TileMapLayer = r["ground"]

	# ==========================================================================
	# ZONE 1: WEST CASTLE STUDY & ALCHEMY LIBRARY (x = -4..34, exact image.png!)
	# ==========================================================================
	# Continuous green-trimmed castle floor (y=22) extending seamlessly across West doorway
	kit.paint_castle_floor(ground, -4, 34, 22, 33, 0)
	# Underside culvert arches along the study foundation (flush under green trim, exact image.png!)
	for cx in [5, 10, 15, 20, 25, 30]:
		kit.paint_castle_culvert(ground, cx, 22, 0)

	# Seamless West entry castle hallway (x=-4..3) rising into sculpted sloped study ceiling!
	kit.paint_castle_ceiling(ground, -4, 3, -2, 12, 0) # Enclosed entry portal matching Room 03 Gatehouse
	kit.paint_castle_fill(ground, 4, 33, -2, 8, 0)
	kit.paint_castle_sloped_ceiling_left(ground, 3, 9, 0, true) # 4x4 steep bevel x=3..6, y=9..12 (seamless from x=3!)
	ground.set_cell(Vector2i(3, 12), kit.SRC_CASTLE, Vector2i(14, 4)) # Bridge flush soffit at x=3, y=12
	kit.paint_castle_ceiling(ground, 7, 19, -2, 10, 0) # High vaulted study soffit y=10 (border y=9)
	kit.paint_castle_sloped_ceiling_right(ground, 20, 9, 0, false) # 6x4 gentle 2:1 slope x=20..25, y=9..12 (flush!)
	kit.paint_castle_ceiling(ground, 26, 33, -2, 12, 0) # Lower study alcove soffit y=12 (border y=11)
	# Crisp vertical stone riser on x=33 (y=7..11) stepping up into Grand Gallery ceiling (y=6)
	for ry in range(7, 12):
		ground.set_cell(Vector2i(33, ry), kit.SRC_CASTLE, Vector2i(10, 11 + ((ry - 7) % 8)))

	# Weathered brick masonry back wall behind West portal & study
	kit.paint_castle_masonry(back, -4, 34, 9, 21, 0)
	kit.paint_castle_ceiling_trim(back, -4, 3, 13, 0)
	kit.paint_castle_ceiling_trim(back, 8, 19, 11, 0)
	kit.paint_castle_ceiling_trim(back, 26, 33, 13, 0)

	# Vertical stone pilasters dividing the study bays (image.png)
	kit.paint_castle_pilaster(decor, 5, 13, 21, 0, "none")
	kit.paint_castle_pilaster(decor, 10, 11, 21, 0, "none")
	kit.paint_castle_pilaster(decor, 17, 11, 21, 0, "none")
	kit.paint_castle_pilaster(decor, 25, 13, 21, 0, "none")

	# Study Arched Stone Window (frame on decor over intact masonry; clear ONLY inner 2x2 sky pane!)
	# Zero corner sky triangles + crimson short drape hangs right over arch crown (exact image.png!)
	for dy in range(4):
		for dx in range(4):
			if (dx == 1 or dx == 2) and (dy == 1 or dy == 2):
				back.erase_cell(Vector2i(12 + dx, 13 + dy))
			else:
				decor.set_cell(Vector2i(12 + dx, 13 + dy), kit.SRC_CASTLE, Vector2i(92 + dx, 6 + dy))

	# Runic baseboard in entry portal + ornate stone balustrade running through study & corridor!
	kit.paint_castle_baseboard(decor, -4, 5, 22, 0, true)
	kit.paint_stone_balustrade(decor, 6, 34, 22)

	# Crimson tattered drapes hugging ceiling & window arch crown (exact image.png 3-drape layout!)
	kit.paint_tapestry(decor, 7, 11, 0, "tall")
	kit.paint_tapestry(decor, 13, 11, 0, "short")
	kit.paint_tapestry(decor, 18, 11, 0, "tall")

	# Alchemy Study furniture grounded cleanly at y=22
	kit.paint_alchemy_shelf(decor, 7, 22)
	kit.add_anim_prop(root, "crystal", 10.0, 22.0)
	kit.paint_study_table(decor, 12, 22, true)
	kit.paint_bookshelf(decor, 18, 22, "filled")
	kit.paint_wall_shield(decor, 22, 16)

	# Low alcove right of study: corbelled crystal shelf, wall alcove banner, spear & cobwebs
	kit.paint_castle_corbel_ledge(ground, decor, 26, 3, 17, 0, "left")
	kit.add_anim_prop(root, "crystal", 27.5, 17.0)
	kit.paint_castle_wall_alcove(back, 31, 14, 0)
	kit.paint_tapestry(decor, 32, 15, 0, "narrow")
	kit.paint_wall_weapon(decor, 30, 16, "spear")
	kit.paint_cobweb(decor, 26, 13, "tl")
	kit.paint_cobweb(decor, 22, 12, "wide")
	kit.paint_cobweb(decor, 32, 13, "tr")

	# Study glowing hanging lanterns & Priority signpost
	kit.add_anim_prop(root, "lantern", 10.5, 11.0)
	kit.add_anim_prop(root, "lantern", 23.5, 12.0)
	kit.add_signpost(root, 29.0, 22, "priority")

	# ==========================================================================
	# ZONE 2: GRAND ARCHED-WINDOW GALLERY & SUBTERRANEAN TOMB (x = 34..67)
	# ==========================================================================
	# High vaulted gallery ceiling (y=-2..6, soffit at y=6)
	kit.paint_castle_ceiling(ground, 34, 68, -2, 6, 0)

	# Base gallery masonry wall covering x=34..67 (zero sky gap at x=34!)
	kit.paint_castle_masonry(back, 34, 67, 7, 21, 0)

	# Continuous dark gothic stone frieze belt course across window arcade (exact image2.png!)
	for fx in range(38, 64):
		back.set_cell(Vector2i(fx, 6), kit.SRC_CASTLE, Vector2i(69 + ((fx - 38) % 3), 15))
		back.set_cell(Vector2i(fx, 7), kit.SRC_CASTLE, Vector2i(69 + ((fx - 38) % 3), 16))
		back.set_cell(Vector2i(fx, 14), kit.SRC_CASTLE, Vector2i(69 + ((fx - 38) % 3), 15))
		back.set_cell(Vector2i(fx, 15), kit.SRC_CASTLE, Vector2i(69 + ((fx - 38) % 3), 16))

	# 2-Tier Towering Gothic Arched Window Arcade (5 bays wide, exact image2.png!)
	# Upper tier (y=6..13) opens to crimson dusk sky; Lower tier (y=14..21) opens to Gothic Citadel!
	for wx in [39, 44, 49, 54, 59]:
		var with_pier: bool = wx < 59
		kit.paint_castle_gothic_window(back, wx, 13, with_pier)
		kit.paint_castle_gothic_window(back, wx, 21, with_pier)

	# Framing Stone Pilasters with Carved Sword (upper) & Skull (lower) Relief Plaques!
	kit.paint_castle_pilaster(decor, 36, 7, 13, 0, "sword")
	kit.paint_castle_pilaster(decor, 36, 14, 21, 0, "skull")
	kit.paint_wall_shield(decor, 34, 15)
	kit.paint_castle_pilaster(decor, 64, 7, 13, 0, "sword")
	kit.paint_castle_pilaster(decor, 64, 14, 21, 0, "skull")

	# Grand Cathedral Crimson Drapes across upper gallery ceiling (exact image2.png!)
	kit.paint_tapestry(decor, 45, 7, 0, "grand_left")
	kit.paint_tapestry(decor, 51, 7, 0, "short")
	kit.paint_tapestry(decor, 53, 7, 0, "grand_right")

	# Gallery Main Floor (y=22..23) with 4-tile Crypt Drop Shaft at x=54..57
	kit.paint_castle_floor(ground, 35, 53, 22, 23, 0)
	kit.paint_castle_floor(ground, 58, 67, 22, 23, 0)
	# Clean dark brick masonry behind the Crypt Drop Shaft (y=21..24) so zero sky leaks in!
	kit.paint_castle_masonry(back, 53, 58, 22, 24, 0)
	# Solid foundation beneath right gallery edge (x=59..67)
	kit.paint_castle_fill(ground, 59, 67, 24, 33, 0)

	# Gallery Platforms (One-Way Cantilevered Wooden Walkways + Corbelled Stone Ledges!)
	kit.paint_castle_corbel_ledge(ground, decor, 45, 4, 18, 0, "floating")
	kit.add_anim_prop(root, "crystal", 47.0, 18.0)
	kit.paint_wood_cantilever(ground, decor, 38, 5, 15, "left")
	kit.paint_wood_cantilever(ground, decor, 50, 5, 11, "right")
	kit.paint_castle_corbel_ledge(ground, decor, 55, 8, 11, 0, "floating")
	kit.add_shard(root, "shard_04_a", 59.5, 9.5)

	# Hanging iron chains (exact 3-tile cycle so hook sits only at bottom!), cobwebs, crates & lanterns
	kit.paint_chain(decor, 41, 7, 9, "double")
	kit.paint_chain(decor, 44, 7, 9, "single")
	kit.paint_chain(decor, 62, 7, 9, "triple")
	kit.paint_cobweb(decor, 38, 7, "tl")
	kit.paint_cobweb(decor, 62, 7, "tr")
	kit.paint_crate(decor, 42, 22)
	kit.paint_crate(decor, 51, 22)
	kit.paint_crate(decor, 52, 22)
	kit.add_anim_prop(root, "lantern", 39.5, 7.0)
	kit.add_anim_prop(root, "lantern", 62.5, 7.0)

	# --- SUBTERRANEAN STONE TOMB (y=29 floor, y=24..28 interior, exact image1.png crypt!) ---
	# Solid black foundation flanking tomb + clean single inner stone wall edges on x=36 & x=58
	kit.paint_castle_fill(ground, 34, 35, 24, 33, 0)
	kit.paint_castle_fill(ground, 59, 61, 24, 33, 0)
	for wy in range(24, 29):
		ground.set_cell(Vector2i(36, wy), kit.SRC_CASTLE, Vector2i(10, 11 + ((wy - 24) % 8)))
		ground.set_cell(Vector2i(58, wy), kit.SRC_CASTLE, Vector2i(31, 11 + ((wy - 24) % 8)))
	# Solid tomb floor at y=29..33 (exact span x=36..58, zero double-wall seam!)
	kit.paint_castle_floor(ground, 36, 58, 29, 33, 0)
	# Tomb brick masonry back wall + barred crypt windows + atmospheric cobwebs & chains
	kit.paint_castle_masonry(back, 37, 57, 24, 28, 0)
	kit.paint_castle_barred_window(decor, 39, 25, 0)
	kit.paint_castle_barred_window(decor, 45, 25, 0)
	kit.paint_castle_barred_window(decor, 52, 25, 0)
	kit.paint_cobweb(decor, 37, 24, "tl")
	kit.paint_cobweb(decor, 51, 24, "wide")
	kit.paint_chain(decor, 54, 24, 26, "double")
	kit.paint_wall_weapon(decor, 42, 25, "axe")
	kit.paint_skulls(decor, 43, 29, true)
	kit.paint_crate(decor, 53, 29)
	# One-way corbelled stone step in drop shaft so player easily climbs back up to y=22!
	kit.paint_castle_corbel_ledge(ground, decor, 55, 3, 26, 0, "right")
	# Brick SecretWall hiding Amethyst Egg reliquary (covers x=47..50, y=24..28)
	kit.add_secret_wall(root, 49.0, 26.5, 4, 5, "brick")
	kit.add_egg(root, "egg_04_amethyst", 40.5, 29)
	kit.add_anim_prop(root, "torch_warm_angled", 44.3, 27.8)
	kit.add_anim_prop(root, "torch_warm_stand", 38.0, 29.0)

	# ==========================================================================
	# ZONE 3: EAST NECROMANCER THRONE HALL (x = 68..104)
	# ==========================================================================
	# Continuous castle floor y=22 extending seamlessly past East doorway (x=68..104)
	kit.paint_castle_floor(ground, 68, 104, 22, 33, 0)
	for cx in [69, 75, 81, 87, 93]:
		kit.paint_castle_culvert(ground, cx, 22, 0)

	# Vaulted throne hall ceiling (y=-2..6) stepping cleanly down to East exit portal (y=-2..11 matching Room 05!)
	kit.paint_castle_ceiling(ground, 68, 95, -2, 6, 0)
	kit.paint_castle_ceiling(ground, 96, 104, -2, 11, 0)
	for ry in range(7, 11):
		ground.set_cell(Vector2i(96, ry), kit.SRC_CASTLE, Vector2i(31, 11 + ((ry - 7) % 8)))

	# Full brick masonry back wall & ceiling trim
	kit.paint_castle_masonry(back, 68, 104, 7, 21, 0)
	kit.paint_castle_ceiling_trim(back, 68, 95, 7, 0)
	kit.paint_castle_ceiling_trim(back, 96, 104, 12, 0)

	# Twin gothic arched windows flanking the Necromancer's throne (blend top frieze seamlessly into brick!)
	kit.paint_castle_gothic_window(back, 75, 20, false)
	kit.paint_castle_gothic_window(back, 84, 20, false)
	kit.paint_castle_masonry(back, 75, 78, 13, 14, 0)
	kit.paint_castle_masonry(back, 84, 87, 13, 14, 0)

	# Grand tall fluted columns & relief pilasters framing the arena
	kit.paint_castle_fluted_column(back, 71, 7, 21, 0)
	kit.paint_castle_fluted_column(back, 90, 7, 21, 0)
	kit.paint_castle_pilaster(decor, 67, 7, 21, 0, "sword")
	kit.paint_castle_pilaster(decor, 94, 7, 21, 0, "skull")

	# Throne crimson drapes, runic baseboard skirting, armory racks, spears & cobwebs
	kit.paint_tapestry(decor, 80, 7, 0, "tall")
	kit.paint_tapestry(decor, 74, 7, 0, "short")
	kit.paint_tapestry(decor, 87, 7, 0, "short")
	kit.paint_castle_baseboard(decor, 69, 104, 22, 0, true)
	kit.paint_wall_weapon(decor, 73, 16, "spear")
	kit.paint_wall_weapon(decor, 89, 16, "spear")
	kit.paint_wall_shield(decor, 97, 15)
	kit.paint_weapon_rack(decor, 69, 22, "halberd")
	kit.paint_weapon_rack(decor, 92, 22, "spear")
	kit.paint_skulls(decor, 74, 22, true)
	kit.paint_skulls(decor, 88, 22, false)
	kit.paint_cobweb(decor, 69, 7, "tl")
	kit.paint_cobweb(decor, 92, 7, "tr")
	kit.paint_cobweb(decor, 97, 12, "tl")
	kit.paint_chain(decor, 73, 7, 9, "single")
	kit.paint_chain(decor, 89, 7, 9, "single")

	# Throne lighting: hanging lanterns + standing pedestal warm torches
	kit.add_anim_prop(root, "lantern", 74.0, 7.0)
	kit.add_anim_prop(root, "lantern", 88.5, 7.0)
	kit.add_anim_prop(root, "torch_warm_stand", 70.0, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 92.5, 22.0)

	# Upper Double-Jump stone ledge holding shard_04_b (clean clearance above Necromancer label!)
	kit.paint_castle_corbel_ledge(ground, decor, 78, 7, 14, 0, "floating")
	kit.add_shard(root, "shard_04_b", 81.5, 12.5)

	# Necromancer Boss (Priority) grounded at y=352.0
	kit.add_enemy(root, "necromancer", 81.5, kit.DOOR_Y)

	# Seamless West & East Room Transitions at exact DOOR_Y = 22 (352.0px)
	kit.add_transition(root, "FromCanopy", 1.0, kit.DOOR_Y, 0, "res://levels/forest/03_sjf_canopy.tscn", "ToCrypt", 8)
	kit.add_transition(root, "ToHollow", 98.5, kit.DOOR_Y, 1, "res://levels/forest/05_srtf_hollow.tscn", "FromCrypt", 8)
	kit.save_room(root, "res://levels/forest/04_priority_crypt.tscn")
