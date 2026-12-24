extends SceneTree

const MapKitScript = preload("res://tools/map_kit.gd")
const ROOM_SCRIPTS := {
	"1": "res://tools/rooms/room_01_sanctuary.gd",
	"01": "res://tools/rooms/room_01_sanctuary.gd",
	"sanctuary": "res://tools/rooms/room_01_sanctuary.gd",
	"2": "res://tools/rooms/room_02_fcfs_glade.gd",
	"02": "res://tools/rooms/room_02_fcfs_glade.gd",
	"glade": "res://tools/rooms/room_02_fcfs_glade.gd",
	"3": "res://tools/rooms/room_03_sjf_canopy.gd",
	"03": "res://tools/rooms/room_03_sjf_canopy.gd",
	"canopy": "res://tools/rooms/room_03_sjf_canopy.gd",
	"4": "res://tools/rooms/room_04_priority_crypt.gd",
	"04": "res://tools/rooms/room_04_priority_crypt.gd",
	"crypt": "res://tools/rooms/room_04_priority_crypt.gd",
	"5": "res://tools/rooms/room_05_srtf_hollow.gd",
	"05": "res://tools/rooms/room_05_srtf_hollow.gd",
	"hollow": "res://tools/rooms/room_05_srtf_hollow.gd",
	"6": "res://tools/rooms/room_06_dragon_sanctum.gd",
	"06": "res://tools/rooms/room_06_dragon_sanctum.gd",
	"sanctum": "res://tools/rooms/room_06_dragon_sanctum.gd"
}

func _initialize() -> void:
	await process_frame
	var room_id: String = OS.get_environment("ROOM_ID").strip_edges().to_lower()
	var user_args := OS.get_cmdline_user_args()
	if not user_args.is_empty():
		room_id = user_args[0].strip_edges().to_lower()

	if room_id.is_empty() or not ROOM_SCRIPTS.has(room_id):
		push_error("Usage: ROOM_ID=1..6 (or -- <1..6|sanctuary|glade|canopy|crypt|hollow|sanctum>) godot --headless --path . --script res://tools/build_room.gd")
		quit(1)
		return

	var kit = MapKitScript.new()
	var script_path: String = ROOM_SCRIPTS[room_id]
	var room_script := load(script_path)
	if room_script == null:
		push_error("Failed to load room builder: " + script_path)
		quit(1)
		return
	room_script.call("build", kit)
	quit(0)
