extends Node

const BGM_BUS := "BGM"
const SFX_BUS := "SFX"
const SFX_POOL_SIZE := 8
const DUEL_INTENSE_SILENT_DB := -60.0

const BGM_LOBBY_PATH := "res://assets/audio/bgm/bgm_lobby_prep.wav"
const BGM_DUEL_BASE_PATH := "res://assets/audio/bgm/bgm_duel_base.wav"
const BGM_DUEL_INTENSE_PATH := "res://assets/audio/bgm/bgm_duel_intense.wav"

const SFX_PATHS: Dictionary = {
	"ui_click": "res://assets/audio/sfx/sfx_ui_click.wav",
	"match_found": "res://assets/audio/sfx/sfx_match_found.wav",
	"turn_ready": "res://assets/audio/sfx/sfx_turn_ready.wav",
	"timer_tick": "res://assets/audio/sfx/sfx_timer_tick.wav",
	"draw_handle": "res://assets/audio/sfx/sfx_draw_handle.wav",
	"elastic_warp": "res://assets/audio/sfx/sfx_elastic_warp.wav",
	"carousel_swipe": "res://assets/audio/sfx/sfx_carousel_swipe.wav",
	"slider_tick": "res://assets/audio/sfx/sfx_slider_tick.wav",
	"trade_buy": "res://assets/audio/sfx/sfx_trade_buy.wav",
	"trade_short": "res://assets/audio/sfx/sfx_trade_short.wav",
	"coin_spill": "res://assets/audio/sfx/sfx_coin_spill.wav",
	"loss_close": "res://assets/audio/sfx/sfx_loss_close.wav",
	"victory_fanfare": "res://assets/audio/sfx/sfx_victory_fanfare.wav",
	"defeat": "res://assets/audio/sfx/sfx_defeat.wav",
}

var sfx_enabled: bool = true:
	set(value):
		sfx_enabled = value
		_apply_bus_mute()

var music_enabled: bool = true:
	set(value):
		music_enabled = value
		_apply_bus_mute()

var _bgm_bus_idx: int = -1
var _sfx_bus_idx: int = -1
var _lobby_player: AudioStreamPlayer
var _duel_base_player: AudioStreamPlayer
var _duel_intense_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _sfx_streams: Dictionary = {}
var _active_bgm: String = ""
var _pending_bgm: String = ""
var _pending_intense: bool = false
var _audio_unlocked: bool = true
var _duel_intense_active: bool = false
var _duck_tween: Tween
var _intense_tween: Tween
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_audio_unlocked = not OS.has_feature("web")
	_ensure_buses()
	_init_bgm_players()
	_init_sfx_pool()
	_apply_bus_mute()


func _process(_delta: float) -> void:
	if _audio_unlocked or not OS.has_feature("web"):
		return
	if bool(JavaScriptBridge.eval("Boolean(window.__audioGestureUnlocked)")):
		_unlock_audio()


func _input(event: InputEvent) -> void:
	if _audio_unlocked:
		return
	var is_gesture: bool = (
		(event is InputEventMouseButton and event.pressed)
		or (event is InputEventScreenTouch and event.pressed)
		or (event is InputEventKey and event.pressed)
	)
	if not is_gesture:
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__unlockAudio && window.__unlockAudio();")
	_unlock_audio()


func _unlock_audio() -> void:
	if _audio_unlocked:
		return
	_audio_unlocked = true
	if _pending_bgm == "lobby":
		_pending_bgm = ""
		play_lobby_bgm()
	elif _pending_bgm == "duel":
		var intense := _pending_intense
		_pending_bgm = ""
		play_duel_bgm(intense)


func _ensure_buses() -> void:
	_bgm_bus_idx = AudioServer.get_bus_index(BGM_BUS)
	if _bgm_bus_idx == -1:
		AudioServer.add_bus()
		_bgm_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_bgm_bus_idx, BGM_BUS)
		AudioServer.set_bus_send(_bgm_bus_idx, "Master")

	_sfx_bus_idx = AudioServer.get_bus_index(SFX_BUS)
	if _sfx_bus_idx == -1:
		AudioServer.add_bus()
		_sfx_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_sfx_bus_idx, SFX_BUS)
		AudioServer.set_bus_send(_sfx_bus_idx, "Master")


func _init_bgm_players() -> void:
	_lobby_player = _make_bgm_player(BGM_LOBBY_PATH, -4.0)
	_duel_base_player = _make_bgm_player(BGM_DUEL_BASE_PATH, -4.0)
	_duel_intense_player = _make_bgm_player(BGM_DUEL_INTENSE_PATH, DUEL_INTENSE_SILENT_DB)


func _make_bgm_player(path: String, volume_db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = BGM_BUS
	p.volume_db = volume_db
	var stream := _load_looping_stream(path)
	if stream != null:
		p.stream = stream
	add_child(p)
	return p


func _load_looping_stream(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		push_warning("ChiptuneAudioManager: missing BGM " + path)
		return null
	var res := ResourceLoader.load(path)
	if res is AudioStreamWAV and (res as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_DISABLED:
		var wav := res.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var length_sec := wav.get_length()
		if length_sec > 0.0 and wav.mix_rate > 0:
			wav.loop_end = int(round(length_sec * float(wav.mix_rate)))
		return wav
	return res as AudioStream


func _init_sfx_pool() -> void:
	for key in SFX_PATHS.keys():
		var path: String = SFX_PATHS[key]
		if ResourceLoader.exists(path):
			_sfx_streams[key] = ResourceLoader.load(path)
		else:
			push_warning("ChiptuneAudioManager: missing SFX " + path)

	for _i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = SFX_BUS
		add_child(p)
		_sfx_pool.append(p)


func _apply_bus_mute() -> void:
	if _bgm_bus_idx != -1:
		AudioServer.set_bus_mute(_bgm_bus_idx, not music_enabled)
	if _sfx_bus_idx != -1:
		AudioServer.set_bus_mute(_sfx_bus_idx, not sfx_enabled)


func play_lobby_bgm() -> void:
	if not _audio_unlocked:
		_pending_bgm = "lobby"
		return
	if _active_bgm == "lobby" and _lobby_player != null and _lobby_player.playing:
		return
	if _duel_base_player != null:
		_duel_base_player.stop()
	if _duel_intense_player != null:
		_duel_intense_player.stop()
	_duel_intense_active = false
	_active_bgm = "lobby"
	if _lobby_player != null and _lobby_player.stream != null:
		_lobby_player.volume_db = -4.0
		_lobby_player.play()


func play_duel_bgm(intense: bool = false) -> void:
	if not _audio_unlocked:
		_pending_bgm = "duel"
		_pending_intense = intense
		return
	if _active_bgm == "duel" and _duel_base_player != null and _duel_base_player.playing:
		set_duel_intensity(intense)
		return
	if _lobby_player != null:
		_lobby_player.stop()
	_active_bgm = "duel"
	_duel_intense_active = intense
	if _duel_base_player != null and _duel_base_player.stream != null:
		_duel_base_player.volume_db = -4.0
		_duel_base_player.play(0.0)
	if _duel_intense_player != null and _duel_intense_player.stream != null:
		_duel_intense_player.volume_db = -4.0 if intense else DUEL_INTENSE_SILENT_DB
		_duel_intense_player.play(0.0)


func set_duel_intensity(intense: bool) -> void:
	if _duel_intense_player == null or _duel_intense_active == intense:
		return
	_duel_intense_active = intense
	if _intense_tween != null and _intense_tween.is_valid():
		_intense_tween.kill()
	var target_db := -4.0 if intense else DUEL_INTENSE_SILENT_DB
	_intense_tween = create_tween()
	_intense_tween.tween_property(_duel_intense_player, "volume_db", target_db, 1.2)


func stop_bgm() -> void:
	_active_bgm = ""
	_pending_bgm = ""
	_duel_intense_active = false
	if _lobby_player != null:
		_lobby_player.stop()
	if _duel_base_player != null:
		_duel_base_player.stop()
	if _duel_intense_player != null:
		_duel_intense_player.stop()


func _duck_bgm() -> void:
	if _bgm_bus_idx == -1 or not music_enabled:
		return
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	AudioServer.set_bus_volume_db(_bgm_bus_idx, -8.0)
	_duck_tween = create_tween()
	_duck_tween.tween_method(
		func(db: float) -> void: AudioServer.set_bus_volume_db(_bgm_bus_idx, db),
		-8.0,
		0.0,
		0.6
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _play_sfx(key: String, volume_db: float = 0.0, pitch_min: float = 1.0, pitch_max: float = 1.0, duck: bool = false) -> void:
	if not sfx_enabled or _sfx_pool.is_empty() or not _audio_unlocked:
		return
	var stream: AudioStream = _sfx_streams.get(key, null)
	if stream == null:
		return
	if duck:
		_duck_bgm()
	var player := _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_pool.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = _rng.randf_range(pitch_min, pitch_max) if pitch_max > pitch_min else pitch_min
	player.play()


func play_click() -> void:
	_play_sfx("ui_click", -6.0, 0.95, 1.05)


func play_match_found() -> void:
	_play_sfx("match_found", 0.0, 1.0, 1.0, true)


func play_lock() -> void:
	_play_sfx("turn_ready", -4.0, 1.0, 1.0)


func play_turn_ready() -> void:
	_play_sfx("turn_ready", -4.0, 1.0, 1.0)


func play_timer_tick(seconds_left: int = 5) -> void:
	var t := clampf(float(5 - seconds_left) / 4.0, 0.0, 1.0)
	var pitch := lerpf(1.0, 1.15, t)
	_play_sfx("timer_tick", -2.0, pitch, pitch)


func play_draw_handle() -> void:
	_play_sfx("draw_handle", -8.0, 0.90, 1.10)


func play_elastic_warp() -> void:
	_play_sfx("elastic_warp", -2.0, 0.98, 1.02, true)


func play_carousel_swipe() -> void:
	_play_sfx("carousel_swipe", -7.0, 0.95, 1.05)


func play_slider_tick() -> void:
	_play_sfx("slider_tick", -10.0, 0.98, 1.08)


func play_trade(is_long: bool) -> void:
	_play_sfx("trade_buy" if is_long else "trade_short", -3.0, 1.0, 1.0)


func play_coin_spill() -> void:
	_play_sfx("coin_spill", -4.0, 0.85, 1.20)


func play_loss_close() -> void:
	_play_sfx("loss_close", -4.0, 0.95, 1.05)


func play_victory() -> void:
	_play_sfx("victory_fanfare", 2.0, 1.0, 1.0, true)


func play_defeat() -> void:
	_play_sfx("defeat", 0.0, 1.0, 1.0, true)
