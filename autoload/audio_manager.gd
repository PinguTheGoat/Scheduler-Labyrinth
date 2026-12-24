extends Node

const BGM_TRACKS: Dictionary[String, String] = {
	"title": "res://audio/bgm/title.wav",
	"forest": "res://audio/bgm/forest.wav",
	"battle": "res://audio/bgm/battle.wav",
	"boss": "res://audio/bgm/boss.wav",
	"victory": "res://audio/bgm/victory.wav"
}

const SFX_PATHS: Dictionary[String, String] = {
	"jump": "res://audio/sfx/jump.wav",
	"land": "res://audio/sfx/land.wav",
	"dash": "res://audio/sfx/dash.wav",
	"step": "res://audio/sfx/step.wav",
	"shard": "res://audio/sfx/shard.wav",
	"heal": "res://audio/sfx/heal.wav",
	"ui_hover": "res://audio/sfx/ui_hover.wav",
	"ui_click": "res://audio/sfx/ui_click.wav",
	"dialog_blip": "res://audio/sfx/dialog_blip.wav",
	"attack_hit": "res://audio/sfx/attack_hit.wav",
	"crit_hit": "res://audio/sfx/crit_hit.wav",
	"player_hurt": "res://audio/sfx/player_hurt.wav",
	"timer_tick": "res://audio/sfx/timer_tick.wav",
	"stage_clear": "res://audio/sfx/stage_clear.wav",
	"skill_use": "res://audio/sfx/skill_use.wav"
}

var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _active_music: AudioStreamPlayer
var _current_bgm: String = ""
var _sfx_pool: Array[AudioStreamPlayer] = []
var _ui_pool: Array[AudioStreamPlayer] = []
var _stream_cache: Dictionary[String, AudioStream] = {}
var _bgm_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_a = _make_music_player("MusicA")
	_music_b = _make_music_player("MusicB")
	_active_music = _music_a

	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.name = "SFX_%d" % i
		p.bus = &"SFX"
		p.max_polyphony = 2
		add_child(p)
		_sfx_pool.append(p)

	for i in range(4):
		var p := AudioStreamPlayer.new()
		p.name = "UI_%d" % i
		p.bus = &"UI"
		p.max_polyphony = 2
		add_child(p)
		_ui_pool.append(p)

	apply_saved_volumes()

func _make_music_player(player_name: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = player_name
	p.bus = &"Music"
	p.volume_db = -40.0
	add_child(p)
	return p

func apply_saved_volumes() -> void:
	var cfg := get_node_or_null("/root/GameConfig")
	if cfg == null:
		return
	set_bus_volume(&"Master", float(cfg.get("master_volume")))
	set_bus_volume(&"Music", float(cfg.get("music_volume")))
	set_bus_volume(&"SFX", float(cfg.get("sfx_volume")))
	set_bus_volume(&"UI", float(cfg.get("ui_volume")))

func set_bus_volume(bus_name: StringName, linear_0_to_1: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped := clampf(linear_0_to_1, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_linear(idx, clamped)

func play_bgm(track_name: String, fade_seconds: float = 0.8) -> void:
	if track_name == _current_bgm and _active_music != null and _active_music.playing:
		return
	var path: String = BGM_TRACKS.get(track_name, "")
	if path.is_empty():
		return
	var stream := _load_looping_wav(path)
	if stream == null:
		return

	_current_bgm = track_name
	var next_player: AudioStreamPlayer = _music_b if _active_music == _music_a else _music_a
	var prev_player: AudioStreamPlayer = _active_music

	next_player.stream = stream
	next_player.volume_db = -36.0
	next_player.play()

	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween().set_parallel(true)
	_bgm_tween.tween_property(next_player, "volume_db", -4.0, fade_seconds)
	if prev_player.playing:
		_bgm_tween.tween_property(prev_player, "volume_db", -40.0, fade_seconds)
		_bgm_tween.chain().tween_callback(prev_player.stop)
	_active_music = next_player

func stop_bgm(fade_seconds: float = 0.4) -> void:
	_current_bgm = ""
	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if _active_music and _active_music.playing:
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_active_music, "volume_db", -40.0, fade_seconds)
		_bgm_tween.tween_callback(_active_music.stop)

func play_sfx(sfx_name: String, pitch_jitter: float = 0.06, base_pitch: float = 1.0) -> void:
	_play_from_pool(sfx_name, _sfx_pool, pitch_jitter, base_pitch)

func play_ui(sfx_name: String, pitch_jitter: float = 0.03, base_pitch: float = 1.0) -> void:
	_play_from_pool(sfx_name, _ui_pool, pitch_jitter, base_pitch)

func _play_from_pool(sfx_name: String, pool: Array[AudioStreamPlayer], pitch_jitter: float, base_pitch: float = 1.0) -> void:
	var path: String = SFX_PATHS.get(sfx_name, "")
	if path.is_empty():
		return
	var stream := _load_sfx_wav(path)
	if stream == null:
		return

	var target: AudioStreamPlayer = pool[0]
	for p in pool:
		if not p.playing:
			target = p
			break
	target.stream = stream
	target.pitch_scale = base_pitch + randf_range(-pitch_jitter, pitch_jitter)
	target.play()

func _load_looping_wav(path: String) -> AudioStream:
	if _stream_cache.has(path + "_loop"):
		return _stream_cache[path + "_loop"]
	var res := load(path)
	if res is AudioStreamWAV:
		var wav := (res as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
		_stream_cache[path + "_loop"] = wav
		return wav
	return res as AudioStream

func _load_sfx_wav(path: String) -> AudioStream:
	if _stream_cache.has(path):
		return _stream_cache[path]
	var res := load(path)
	if res is AudioStream:
		_stream_cache[path] = res
	return res as AudioStream
