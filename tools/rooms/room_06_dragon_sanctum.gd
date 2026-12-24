extends RefCounted

static func build(kit) -> void:
	var r: Dictionary = kit.create_room_base(
		"06_dragon_sanctum",
		104,
		true,
		true,
		Color(0.97, 0.90, 0.92, 1.0),
		Color(0.94, 0.78, 0.78, 1.0),
		Color(1.0, 0.48, 0.24, 0.80),
		Vector2(6.0 * kit.TILE, kit.FLOOR_PX_Y)
	)
	var root: Node2D = r["root"]
	root.set_script(kit.shortcut_script)
	var back: TileMapLayer = r["back_wall"]
	var decor: TileMapLayer = r["back_decor"]
	var ground: TileMapLayer = r["ground"]

	# ==========================================================================
	# 1. CONTINUOUS ROYAL OBSIDIAN FLOOR (PAL 2) & UNDERSIDE CULVERT ARCHES
	# ==========================================================================
	kit.paint_castle_floor(ground, -4, 108, 22, 33, 2)
	for cx in [6, 12, 18, 24, 30, 36, 44, 50, 56, 62, 68, 74, 80, 86, 92, 98]:
		kit.paint_castle_culvert(ground, cx, 22, 2)

	# ==========================================================================
	# 2. VAULTED CATHEDRAL CEILING & EAST CITADEL WALL + WorldBoundaryEast
	# ==========================================================================
	# West doorway archway (y=6 soffit matching Room 05 East doorway height)
	kit.paint_castle_ceiling(ground, -4, 8, -2, 6, 2)
	# Vaulted 2:1 shallow ceiling rise into the Antechamber & Secret Spire (x=9..14, y=3..6)
	kit.paint_castle_fill(ground, 9, 14, -2, 2, 2)
	kit.paint_castle_sloped_ceiling_left(ground, 9, 3, 2, false)
	# High vaulted roof across Antechamber, Secret Spire, Grand Cathedral Nave & East Alcove (soffit at y=3)
	kit.paint_castle_ceiling(ground, 15, 101, -2, 3, 2)
	# Stepped ceiling drop-bosses above the 4 Grand Fluted Columns & East Alcove Pilaster (image2.png!)
	for col_x in [43, 57, 79, 93, 96]:
		kit.paint_castle_fill(ground, col_x, col_x + 1, 2, 3, 2)
		kit.paint_castle_ceiling(ground, col_x, col_x + 1, 3, 4, 2)

	# Solid tall obsidian East Citadel Wall + WorldBoundaryEast StaticBody2D
	kit.paint_castle_fill(ground, 102, 108, -2, 0, 2)
	kit.add_world_blocker(root, ground, false, 104, true, 2)

	# ==========================================================================
	# 3. BACKDROP MASONRY, CRIMSON-UNDERLIT DADO & DOUBLE-TIER GOTHIC WINDOWS
	# ==========================================================================
	# Full obsidian masonry across the cathedral interior
	kit.paint_castle_masonry(back, -4, 101, 4, 21, 2, false)
	# Subtle crimson-underlit obsidian dado along the lower Grand Cathedral Nave
	kit.paint_castle_masonry(back, 43, 95, 19, 21, 2, true)
	# Ornate obsidian ceiling trim frieze beneath the vaulted roof
	kit.paint_castle_ceiling_trim(back, 14, 40, 4, 2)
	kit.paint_castle_ceiling_trim(back, 45, 56, 4, 2)
	kit.paint_castle_ceiling_trim(back, 59, 78, 4, 2)
	kit.paint_castle_ceiling_trim(back, 81, 92, 4, 2)

	# Antechamber lower gallery gothic window beneath the Secret Spire (clean Pal 2 masonry above crown)
	kit.paint_castle_gothic_window(back, 34, 20, false)
	kit.paint_castle_masonry(back, 34, 37, 13, 14, 2, false)

	# Grand Cathedral Nave: Towering Double-Tier Gothic Arched Windows (image2.png!)
	# West Nave Bay (x=45..56)
	kit.paint_castle_gothic_window(back, 46, 20, true)
	kit.paint_castle_gothic_window(back, 51, 20, false)
	kit.paint_castle_gothic_window(back, 46, 12, true)
	kit.paint_castle_gothic_window(back, 51, 12, false)

	# Center Dragon Throne Nave (x=59..78, centered symmetrically behind DragonEnemy at x=69!)
	for wx in [60, 65, 70, 75]:
		var pier: bool = (wx != 75)
		kit.paint_castle_gothic_window(back, wx, 20, pier)
		kit.paint_castle_gothic_window(back, wx, 12, pier)

	# East Nave Bay (x=81..92)
	kit.paint_castle_gothic_window(back, 82, 20, true)
	kit.paint_castle_gothic_window(back, 87, 20, false)
	kit.paint_castle_gothic_window(back, 82, 12, true)
	kit.paint_castle_gothic_window(back, 87, 12, false)

	# East Shortcut Alcove recessed obsidian wall niche
	kit.paint_castle_wall_alcove(back, 98, 15, 2)

	# ==========================================================================
	# 4. GRAND FLUTED COLUMNS, PILASTERS, BASEBOARDS & ROYAL TAPESTRIES
	# ==========================================================================
	# Continuous floor baseboard skirting across the interior
	kit.paint_castle_baseboard(decor, -2, 101, 22, 2)

	# Antechamber & Alcove Carved Pilasters with Sword & Skull Relief Plaques (image2.png!)
	kit.paint_castle_pilaster(decor, 7, 7, 21, 2, "sword")
	kit.paint_castle_pilaster(decor, 13, 5, 21, 2, "sword")
	kit.paint_castle_pilaster(decor, 29, 4, 21, 2, "skull")
	kit.paint_castle_pilaster(decor, 96, 5, 21, 2, "sword")

	# 4 Grand Tall Fluted Columns framing the Dragon Cathedral Nave (image1.png!)
	for col_x in [43, 57, 79, 93]:
		kit.paint_castle_fluted_column(decor, col_x, 5, 21, 2)

	# Burnt Blood-Red Royal Tattered Tapestries (Set 1 Decor Color 1)
	# Antechamber banners
	kit.paint_tapestry(decor, 17, 4, 1, "tall")
	kit.paint_tapestry(decor, 24, 4, 1, "short")
	# Grand Cathedral Nave royal ceiling drapes (exact image2.png composition!)
	kit.paint_tapestry(decor, 45, 4, 1, "grand_left")
	kit.paint_tapestry(decor, 53, 4, 1, "mid")
	kit.paint_tapestry(decor, 59, 4, 1, "grand_left")
	kit.paint_tapestry(decor, 68, 4, 1, "short")
	kit.paint_tapestry(decor, 72, 4, 1, "grand_right")
	kit.paint_tapestry(decor, 82, 4, 1, "valance")
	kit.paint_tapestry(decor, 85, 4, 1, "grand_right")
	# East Shortcut Alcove royal ceiling drape (hugging y=4) + narrow recessed alcove banner (image.png right!)
	kit.paint_tapestry(decor, 98, 4, 1, "short")
	kit.paint_tapestry(decor, 99, 15, 0, "narrow")

	# Crisp 3-Tile Hanging Iron Chains (zero mid-chain breaks; clean shackle ends!)
	kit.paint_chain(decor, 4, 7, 9, "single")
	kit.paint_chain(decor, 16, 4, 6, "double")
	kit.paint_chain(decor, 21, 4, 6, "single")
	kit.paint_chain(decor, 27, 4, 6, "triple")
	kit.paint_chain(decor, 51, 4, 6, "single")
	kit.paint_chain(decor, 65, 4, 6, "double")
	kit.paint_chain(decor, 71, 4, 6, "double")
	kit.paint_chain(decor, 84, 4, 6, "single")

	# Continuous 2-tile suspension chains above hanging cathedral lanterns
	for lx in [50, 63, 75, 87, 99]:
		kit.paint_chain(decor, lx, 4, 5, "single")

	# Cobwebs tucked into upper vault corners
	kit.paint_cobweb(decor, 2, 7, "tl")
	kit.paint_cobweb(decor, 15, 4, "tl")
	kit.paint_cobweb(decor, 39, 12, "tr")
	kit.paint_cobweb(decor, 91, 4, "tr")

	# ==========================================================================
	# 5. WEST CITADEL ANTECHAMBER ARMORY & VERTICAL SECRET SPIRE CLIMB
	# ==========================================================================
	# Barred citadel windows & mounted armory shields/weapons (zero overlaps!)
	kit.paint_castle_barred_window(decor, 10, 14, 2)
	kit.paint_castle_barred_window(decor, 25, 14, 2)
	kit.paint_wall_shield(decor, 3, 14)
	kit.paint_wall_shield(decor, 22, 17)
	kit.paint_wall_shield(decor, 39, 16)
	kit.paint_wall_weapon(decor, 12, 17, "axe")
	kit.paint_wall_weapon(decor, 24, 17, "axe")
	kit.paint_wall_weapon(decor, 32, 16, "spear")

	# Armory floor racks, crates & skulls
	kit.paint_weapon_rack(decor, 15, 22, "halberd")
	kit.paint_crate(decor, 18, 22)
	kit.paint_crate(decor, 19, 22)
	kit.paint_weapon_rack(decor, 21, 22, "sword")
	kit.paint_weapon_rack(decor, 26, 22, "spear")
	kit.paint_crate(decor, 32, 22)
	kit.paint_weapon_rack(decor, 38, 22, "axe")
	kit.paint_skulls(decor, 41, 22, true)
	kit.paint_skulls(decor, 95, 22, true)

	# Round Robin scheduling signpost
	kit.add_signpost(root, 10.5, 22, "round_robin")

	# Vertical Double-Jump Climb: y=22 -> y=17 -> y=13 (shard_06_a) -> y=9 (SecretWall Spire + egg_06_volcanic)
	# Step 1 (y=17): Wooden cantilever anchored to pilaster x=13..14
	kit.paint_wood_cantilever(ground, decor, 15, 6, 17, "left")

	# Step 2 (y=13): Corbelled stone ledge holding shard_06_a + glowing guide crystals
	kit.paint_castle_corbel_ledge(ground, decor, 22, 7, 13, 2, "floating")
	kit.add_shard(root, "shard_06_a", 25.5, 11.5)
	kit.add_anim_prop(root, "crystal", 23.0, 13.0)
	kit.add_anim_prop(root, "crystal", 28.0, 13.0)

	# Step 3 (y=9): Wooden cantilever approach + Hidden Obsidian SecretWall Spire (x=33..40, y=4..8)
	kit.paint_wood_cantilever(ground, decor, 29, 4, 9, "right")
	# Thick 3-tile obsidian turret floor (y=9 floor top, y=10..11 soffit underside, exact image2.png top-right!)
	kit.paint_castle_floor(ground, 33, 40, 9, 10, 2)
	kit.paint_castle_wall_block(ground, 41, 42, 4, 9, 2)
	kit.paint_castle_ceiling(ground, 33, 42, 10, 11, 2)
	# Hidden Obsidian SecretWall covering x=33..40, y=4..8 (exact tile alignment, blends with Pal 2 masonry!)
	kit.add_secret_wall(root, 37.0, 6.5, 8, 5, "obsidian")
	kit.add_egg(root, "egg_06_volcanic", 38.0, 9)
	kit.add_anim_prop(root, "crystal", 35.5, 9.0)
	kit.add_anim_prop(root, "torch_warm", 39.5, 8.5)

	# ==========================================================================
	# 6. GRAND CATHEDRAL DRAGON ARENA, HIGH BALCONY & ATMOSPHERIC LIGHTING
	# ==========================================================================
	# High Double-Jump Balcony (y=13) anchored cleanly to East Fluted Column (x=93..94)
	kit.paint_castle_corbel_ledge(ground, decor, 85, 8, 13, 2, "right")
	kit.add_shard(root, "shard_06_b", 89.0, 11.5)
	kit.add_anim_prop(root, "crystal", 86.0, 13.0)
	kit.add_anim_prop(root, "crystal", 92.0, 13.0)

	# Pedestal Warm Torches lining the royal obsidian floor
	kit.add_anim_prop(root, "torch_warm_stand", 5.5, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 24.5, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 46.0, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 56.0, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 86.0, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 92.0, 22.0)
	kit.add_anim_prop(root, "torch_warm_stand", 98.0, 22.0)

	# Angled wall torch in the armory antechamber
	kit.add_anim_prop(root, "torch_warm_angled", 19.5, 14.5)

	# Glowing Hanging Lanterns suspended on chains from the vaulted cathedral ceiling
	kit.add_anim_prop(root, "lantern", 5.5, 7.0)
	kit.add_anim_prop(root, "lantern", 20.5, 4.0)
	kit.add_anim_prop(root, "lantern", 50.5, 5.5)
	kit.add_anim_prop(root, "lantern", 63.5, 5.5)
	kit.add_anim_prop(root, "lantern", 75.5, 5.5)
	kit.add_anim_prop(root, "lantern", 87.5, 5.5)
	kit.add_anim_prop(root, "lantern", 99.5, 5.5)

	# Clockwork Dragon Final Boss (exact grounded claws at Vector2(69.0 * 16, 352.0)!)
	kit.add_enemy(root, "dragon", 69.0, kit.DOOR_Y)

	# ==========================================================================
	# 7. TRANSITIONS: FromHollow (West) & ShortcutToWizard (East, hidden until cleared)
	# ==========================================================================
	kit.add_transition(root, "FromHollow", 1.0, kit.DOOR_Y, 0, "res://levels/forest/05_srtf_hollow.tscn", "ToSanctum", 8)
	var shortcut: Node2D = kit.add_transition(root, "ShortcutToWizard", 100.0, kit.DOOR_Y, 1, "res://levels/forest/01_sanctuary.tscn", "BackToForest", 8)
	shortcut.visible = false

	kit.save_room(root, "res://levels/forest/06_dragon_sanctum.tscn")
