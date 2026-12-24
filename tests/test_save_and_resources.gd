extends RefCounted

static func run(runner: SceneTree) -> void:
	var stage_ids := ["fcfs", "sjf", "priority", "srtf", "round_robin"]
	for sid in stage_ids:
		var path := "res://data/stages/%s.tres" % sid
		var res := load(path) as StageData
		runner.call("assert_true", res != null, "StageData loads: " + path)
		if res:
			runner.call("assert_true", ResourceLoader.exists(res.room_path), "StageData room_path exists: " + res.room_path)

	for sk in ["cache_hint", "interrupt_freeze", "context_switch", "defrag_heal"]:
		var path := "res://data/skills/%s.tres" % sk
		var res := load(path) as OSSkillData
		runner.call("assert_true", res != null, "OSSkillData loads: " + path)

	var seen_egg_ids: Dictionary = {}
	var seen_buff_ids: Dictionary = {}
	for eid in ["egg_01_obsidian", "egg_02_amber", "egg_03_emerald", "egg_04_amethyst", "egg_05_astral", "egg_06_volcanic"]:
		var epath := "res://data/eggs/%s.tres" % eid
		var ed := load(epath) as MysteryEggData
		runner.call("assert_true", ed != null, "MysteryEggData loads: " + epath)
		if ed:
			runner.call("assert_true", not seen_egg_ids.has(ed.egg_id), "Unique egg_id: " + ed.egg_id)
			runner.call("assert_true", not seen_buff_ids.has(ed.buff_id), "Unique buff_id: " + ed.buff_id)
			seen_egg_ids[ed.egg_id] = true
			seen_buff_ids[ed.buff_id] = true

	var stats := RunStats.new()
	stats.correct_answers = 9
	stats.wrong_answers = 1
	stats.deaths = 0
	runner.call("assert_eq", stats.compute_grade(), "S", "RunStats S grade")
	stats.deaths = 1
	runner.call("assert_eq", stats.compute_grade(), "A", "RunStats A grade with 1 death")

	var scenes_to_load := [
		"res://ui/menu/main_menu.tscn",
		"res://ui/menu/settings_modal.tscn",
		"res://ui/menu/codex_modal.tscn",
		"res://ui/menu/sandbox_lab.tscn",
		"res://ui/battle/battle_scene.tscn",
		"res://ui/hud/game_hud.tscn",
		"res://ui/dialog/dialog_system.tscn",
		"res://ui/ending/ending_outro.tscn",
		"res://entities/enemies/slime/slime_enemy.tscn",
		"res://entities/enemies/sentinel/sentinel_enemy.tscn",
		"res://entities/enemies/necromancer/necromancer_enemy.tscn",
		"res://entities/enemies/phantom/phantom_enemy.tscn",
		"res://entities/enemies/dragon/dragon_enemy.tscn",
		"res://systems/world/data_shard.tscn",
		"res://systems/world/kernel_shrine.tscn",
		"res://systems/world/runic_signpost.tscn",
		"res://levels/forest/01_sanctuary.tscn",
		"res://levels/forest/02_fcfs_glade.tscn",
		"res://levels/forest/03_sjf_canopy.tscn",
		"res://levels/forest/04_priority_crypt.tscn",
		"res://levels/forest/05_srtf_hollow.tscn",
		"res://levels/forest/06_dragon_sanctum.tscn"
	]
	for spath in scenes_to_load:
		var packed := ResourceLoader.load(spath) as PackedScene
		runner.call("assert_true", packed != null, "Scene loads cleanly: " + spath)

	var room_paths := [
		"res://levels/forest/01_sanctuary.tscn",
		"res://levels/forest/02_fcfs_glade.tscn",
		"res://levels/forest/03_sjf_canopy.tscn",
		"res://levels/forest/04_priority_crypt.tscn",
		"res://levels/forest/05_srtf_hollow.tscn",
		"res://levels/forest/06_dragon_sanctum.tscn"
	]
	var total_shards: int = 0
	var room_instances: Dictionary = {}
	for rpath in room_paths:
		var packed := ResourceLoader.load(rpath) as PackedScene
		if packed == null:
			continue
		var inst := packed.instantiate()
		runner.call("assert_true", inst != null, "Room instantiates: " + rpath)
		if inst:
			room_instances[rpath] = inst
			var ground := inst.get_node_or_null("GroundLayer") as TileMapLayer
			runner.call("assert_true", ground != null and not ground.get_used_cells().is_empty(), "Room has GroundLayer tiles: " + rpath)
			runner.call("assert_true", inst.get_node_or_null("BackToForest") != null, "Room has BackToForest: " + rpath)
			runner.call("assert_true", inst.get_node_or_null("PitHazard") != null, "Room has PitHazard: " + rpath)
			runner.call("assert_true", inst.get_node_or_null("MysteryEgg") != null, "Room has MysteryEgg: " + rpath)
			for child in inst.get_children():
				if child.get_script() and str(child.get_script().resource_path).ends_with("data_shard.gd"):
					total_shards += 1

	runner.call("assert_eq", total_shards, 12, "All 12 DataShards present across 6 rooms")

	var seams := [
		["res://levels/forest/01_sanctuary.tscn", "LevelTransition", "res://levels/forest/02_fcfs_glade.tscn", "FromSanctuary"],
		["res://levels/forest/02_fcfs_glade.tscn", "ToCanopy", "res://levels/forest/03_sjf_canopy.tscn", "FromGlade"],
		["res://levels/forest/03_sjf_canopy.tscn", "ToCrypt", "res://levels/forest/04_priority_crypt.tscn", "FromCanopy"],
		["res://levels/forest/04_priority_crypt.tscn", "ToHollow", "res://levels/forest/05_srtf_hollow.tscn", "FromCrypt"],
		["res://levels/forest/05_srtf_hollow.tscn", "ToSanctum", "res://levels/forest/06_dragon_sanctum.tscn", "FromHollow"]
	]
	for seam in seams:
		var left_room: Node = room_instances.get(seam[0])
		var right_room: Node = room_instances.get(seam[2])
		if left_room and right_room:
			var tr_a := left_room.get_node_or_null(seam[1]) as Node2D
			var tr_b := right_room.get_node_or_null(seam[3]) as Node2D
			runner.call("assert_true", tr_a != null and tr_b != null, "Seam transitions exist: %s <-> %s" % [seam[1], seam[3]])
			if tr_a and tr_b:
				runner.call("assert_eq", str(tr_a.get("target_level")), seam[2], "Transition target_level matches: " + seam[1])
				runner.call("assert_eq", str(tr_a.get("target_area_name")), seam[3], "Transition target_area_name matches: " + seam[1])
				runner.call("assert_eq", str(tr_b.get("target_level")), seam[0], "Reciprocal target_level matches: " + seam[3])
				runner.call("assert_eq", str(tr_b.get("target_area_name")), seam[1], "Reciprocal target_area_name matches: " + seam[3])
				runner.call("assert_eq", int(round(tr_a.position.y)), int(round(tr_b.position.y)), "Seamless Y elevation matches across %s <-> %s" % [seam[1], seam[3]])

	var room_01: Node = room_instances.get("res://levels/forest/01_sanctuary.tscn")
	if room_01:
		var wb_west := room_01.get_node_or_null("WorldBoundaryWest")
		runner.call("assert_true", wb_west is StaticBody2D, "Room 01 has WorldBoundaryWest StaticBody2D")

	var room_06: Node = room_instances.get("res://levels/forest/06_dragon_sanctum.tscn")
	if room_06:
		var wb_east := room_06.get_node_or_null("WorldBoundaryEast")
		runner.call("assert_true", wb_east is StaticBody2D, "Room 06 has WorldBoundaryEast StaticBody2D")
		var dragon := room_06.get_node_or_null("DragonEnemy") as Node2D
		runner.call("assert_true", dragon != null, "Room 06 has DragonEnemy")
		if dragon:
			runner.call("assert_eq", int(round(dragon.position.y)), 352, "DragonEnemy root sits on STONE_FLOOR_Y (352)")
			var d_spr := dragon.get_node_or_null("AnimatedSprite2D") as Node2D
			runner.call("assert_true", d_spr != null and d_spr.position.y <= -85.0 and d_spr.position.y >= -100.0, "DragonEnemy AnimatedSprite2D is grounded (-100 <= y <= -85)")

	for inst in room_instances.values():
		inst.queue_free()
