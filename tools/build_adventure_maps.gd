extends SceneTree

const MapKitScript = preload("res://tools/map_kit.gd")
const ROOM_ORDER: Array[String] = [
	"res://tools/rooms/room_01_sanctuary.gd",
	"res://tools/rooms/room_02_fcfs_glade.gd",
	"res://tools/rooms/room_03_sjf_canopy.gd",
	"res://tools/rooms/room_04_priority_crypt.gd",
	"res://tools/rooms/room_05_srtf_hollow.gd",
	"res://tools/rooms/room_06_dragon_sanctum.gd"
]
const ROOM_ALIASES := {
	"1": 0, "01": 0, "sanctuary": 0,
	"2": 1, "02": 1, "glade": 1,
	"3": 2, "03": 2, "canopy": 2,
	"4": 3, "04": 3, "crypt": 3,
	"5": 4, "05": 4, "hollow": 4,
	"6": 5, "06": 5, "sanctum": 5
}

func _initialize() -> void:
	await process_frame
	var kit = MapKitScript.new()

	var target: String = OS.get_environment("ROOM_ID").strip_edges().to_lower()
	var user_args := OS.get_cmdline_user_args()
	if not user_args.is_empty():
		target = user_args[0].strip_edges().to_lower()

	if not target.is_empty():
		if not ROOM_ALIASES.has(target):
			push_error("Unknown room id: " + target)
			quit(1)
			return
		var script_path: String = ROOM_ORDER[int(ROOM_ALIASES[target])]
		var room_script := load(script_path)
		if room_script == null:
			push_error("Failed to load " + script_path)
			quit(1)
			return
		room_script.call("build", kit)
		quit(0)
		return

	for script_path in ROOM_ORDER:
		var room_script := load(script_path)
		if room_script == null:
			push_error("Failed to load " + script_path)
			quit(1)
			return
		room_script.call("build", kit)

	print("All 6 modular PixelPlatformer maps built successfully.")
	quit(0)
