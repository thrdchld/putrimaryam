extends Node
class_name AudioManager

var muted: bool = false
var bgm_muted: bool = false

var _bgm_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _voice_cache: Dictionary = {}
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _streams: Dictionary = {}
var _coin_combo: int = 0
var _coin_combo_timer: float = 0.0

const SFX_MAP := {
	"click": "res://assets/audio/sfx_click.wav",
	"step": "res://assets/audio/sfx_step.wav",
	"jump": "res://assets/audio/sfx_jump.wav",
	"magic": "res://assets/audio/sfx_magic.wav",
	"coin": "res://assets/audio/sfx_coin.wav",
	"wrong": "res://assets/audio/sfx_wrong.wav",
	"hit": "res://assets/audio/sfx_hit.wav",
	"victory": "res://assets/audio/sfx_victory.wav",
	"splash": "res://assets/audio/sfx_splash.wav",
	"frog_1": "res://assets/audio/sfx_frog_1.wav",
	"frog_2": "res://assets/audio/sfx_frog_2.wav",
	"frog_3": "res://assets/audio/sfx_frog_3.wav",
	"frog_4": "res://assets/audio/sfx_frog_4.wav",
	"sunbeam": "res://assets/audio/sfx_sunbeam.wav",
	"pickup": "res://assets/audio/sfx_pickup.wav",
	"basket_ok": "res://assets/audio/sfx_basket_ok.wav",
	"tree_bloom": "res://assets/audio/sfx_tree_bloom.wav",
}

func _ready() -> void:
	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = "Master"
	_voice_player.volume_db = 1.5
	add_child(_voice_player)
	_voice_player.finished.connect(_on_voice_finished)

	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_sfx_pool.append(p)

	for key in SFX_MAP.keys():
		var path: String = SFX_MAP[key]
		if ResourceLoader.exists(path):
			_streams[key] = load(path)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Master"
	_bgm_player.volume_db = -11.0
	add_child(_bgm_player)

	var bgm_path := "res://assets/audio/bgm_storybook.ogg"
	if ResourceLoader.exists(bgm_path):
		var bgm_stream := load(bgm_path)
		if bgm_stream is AudioStreamOggVorbis:
			bgm_stream.loop = true
		elif bgm_stream is AudioStreamWAV:
			bgm_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			bgm_stream.loop_begin = 0
			bgm_stream.loop_end = int(bgm_stream.data.size() / 2)
		_bgm_player.stream = bgm_stream
		_bgm_player.finished.connect(_on_bgm_finished)
		if not muted and not bgm_muted:
			_bgm_player.play()

func _process(delta: float) -> void:
	if _coin_combo_timer > 0.0:
		_coin_combo_timer -= delta
		if _coin_combo_timer <= 0.0:
			_coin_combo = 0

func _on_bgm_finished() -> void:
	if not muted and not bgm_muted and _bgm_player.stream != null:
		_bgm_player.play()

func set_muted(val: bool) -> void:
	muted = val
	if muted:
		stop_narration()
	_sync_bgm()

func set_bgm_muted(val: bool) -> void:
	bgm_muted = val
	_sync_bgm()

func _sync_bgm() -> void:
	if _bgm_player == null or _bgm_player.stream == null:
		return
	if muted or bgm_muted:
		if _bgm_player.playing:
			_bgm_player.stop()
	else:
		if not _bgm_player.playing:
			_bgm_player.play()

func play(sfx_name: String, volume_db: float = -3.0, pitch_override: float = -1.0) -> void:
	if muted:
		return
	if not _streams.has(sfx_name):
		return
	var player: AudioStreamPlayer = _sfx_pool[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_pool.size()
	player.stream = _streams[sfx_name]
	player.volume_db = volume_db
	if pitch_override > 0.0:
		player.pitch_scale = pitch_override
	elif sfx_name == "coin":
		_coin_combo = mini(_coin_combo + 1, 8)
		_coin_combo_timer = 1.6
		player.pitch_scale = 0.96 + float(_coin_combo - 1) * 0.06
	elif sfx_name.begins_with("frog_"):
		player.pitch_scale = 1.0
	elif sfx_name == "step":
		player.pitch_scale = randf_range(0.88, 1.14)
	else:
		player.pitch_scale = randf_range(0.95, 1.05)
	player.play()

func play_note(semitone_offset: int, volume_db: float = -4.0) -> void:
	var pitch := pow(2.0, float(semitone_offset) / 12.0)
	play("coin", volume_db, clampf(pitch, 0.5, 2.0))

func set_ducked(is_ducked: bool) -> void:
	if _bgm_player == null:
		return
	var target_db := -21.0 if is_ducked else -11.0
	var tw := create_tween()
	tw.tween_property(_bgm_player, "volume_db", target_db, 0.25)

func play_narration(res_path: String) -> void:
	if _voice_player == null:
		return
	if _voice_player.playing:
		_voice_player.stop()
	if muted or res_path == "" or not ResourceLoader.exists(res_path):
		set_ducked(false)
		return
	var stream: AudioStream
	if _voice_cache.has(res_path):
		stream = _voice_cache[res_path]
	else:
		stream = load(res_path)
		if stream != null:
			_voice_cache[res_path] = stream
	if stream == null:
		set_ducked(false)
		return
	_voice_player.stream = stream
	set_ducked(true)
	_voice_player.play()

func stop_narration() -> void:
	if _voice_player != null and _voice_player.playing:
		_voice_player.stop()
	set_ducked(false)

func _on_voice_finished() -> void:
	set_ducked(false)

func ensure_bgm_playing() -> void:
	if muted or bgm_muted:
		return
	if _bgm_player != null and _bgm_player.stream != null and not _bgm_player.playing:
		_bgm_player.play()
