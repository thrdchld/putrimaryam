extends Node
class_name AudioManager

var muted: bool = false
var bgm_muted: bool = false

var _bgm_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _bark_player: AudioStreamPlayer
var _voice_cache: Dictionary = {}
var _bgm_cache: Dictionary = {}
var _ambient_cache: Dictionary = {}
var _bark_cache: Dictionary = {}
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _streams: Dictionary = {}
var _coin_combo: int = 0
var _coin_combo_timer: float = 0.0
var _active_chapter_audio: int = 0
var _is_ducked: bool = false
var _bark_cooldown: float = 0.0
var _last_bark_id: String = ""

const BGM_BASE_DB: float = -11.5
const BGM_DUCK_DB: float = -21.5
const AMB_BASE_DB: float = -18.5
const AMB_DUCK_DB: float = -26.0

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

const BGM_MAP := {
	0: "res://assets/audio/bgm_storybook.ogg",
	1: "res://assets/audio/bgm_ch1.ogg",
	2: "res://assets/audio/bgm_ch2.ogg",
	3: "res://assets/audio/bgm_ch3.ogg",
	4: "res://assets/audio/bgm_ch4.ogg",
	5: "res://assets/audio/bgm_ch5.ogg",
}

const AMBIENT_MAP := {
	1: "res://assets/audio/amb_ch1.ogg",
	2: "res://assets/audio/amb_ch2.ogg",
	3: "res://assets/audio/amb_ch3.ogg",
	4: "res://assets/audio/amb_ch4.ogg",
	5: "res://assets/audio/amb_ch5.ogg",
}

const VOICE_BARK_MAP := {
	"maryam_jump": "res://assets/audio/vb_maryam_jump.ogg",
	"maryam_yay": "res://assets/audio/vb_maryam_yay.ogg",
	"maryam_oops": "res://assets/audio/vb_maryam_oops.ogg",
	"maryam_hi": "res://assets/audio/vb_maryam_hi.ogg",
	"bubu_cheer": "res://assets/audio/vb_bubu_cheer.ogg",
	"bubu_rescue": "res://assets/audio/vb_bubu_rescue.ogg",
	"bubu_hint": "res://assets/audio/vb_bubu_hint.ogg",
	"bubu_wow": "res://assets/audio/vb_bubu_wow.ogg",
	"guide_tap": "res://assets/audio/vb_guide_tap.ogg",
	"ch2_listen": "res://assets/audio/vb_ch2_listen.ogg",
	"ch2_yourturn": "res://assets/audio/vb_ch2_yourturn.ogg",
	"guide_go": "res://assets/audio/vb_guide_go.ogg",
}

func _ready() -> void:
	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = "Master"
	_voice_player.volume_db = 1.5
	add_child(_voice_player)
	_voice_player.finished.connect(_on_voice_finished)

	_bark_player = AudioStreamPlayer.new()
	_bark_player.bus = "Master"
	_bark_player.volume_db = 0.5
	add_child(_bark_player)
	_bark_player.finished.connect(_on_bark_finished)

	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_sfx_pool.append(p)

	for key in SFX_MAP.keys():
		var path: String = SFX_MAP[key]
		if ResourceLoader.exists(path):
			_streams[key] = load(path)

	for ch_key in BGM_MAP.keys():
		var bp: String = BGM_MAP[ch_key]
		if ResourceLoader.exists(bp):
			var st := _load_looping_stream(bp)
			if st != null:
				_bgm_cache[ch_key] = st

	for ch_key in AMBIENT_MAP.keys():
		var ap: String = AMBIENT_MAP[ch_key]
		if ResourceLoader.exists(ap):
			var ast := _load_looping_stream(ap)
			if ast != null:
				_ambient_cache[ch_key] = ast

	for bk in VOICE_BARK_MAP.keys():
		var vp: String = VOICE_BARK_MAP[bk]
		if ResourceLoader.exists(vp):
			var vst = load(vp)
			if vst != null:
				if vst is AudioStreamOggVorbis:
					vst.loop = false
				_bark_cache[bk] = vst

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Master"
	_bgm_player.volume_db = BGM_BASE_DB
	add_child(_bgm_player)
	_bgm_player.finished.connect(_on_bgm_finished)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = "Master"
	_ambient_player.volume_db = AMB_BASE_DB
	add_child(_ambient_player)
	_ambient_player.finished.connect(_on_ambient_finished)

	if _bgm_cache.has(0):
		_bgm_player.stream = _bgm_cache[0]
		if not muted and not bgm_muted:
			_bgm_player.play()

func _load_looping_stream(path: String) -> AudioStream:
	var st = load(path)
	if st is AudioStreamOggVorbis:
		st.loop = true
	elif st is AudioStreamWAV:
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_begin = 0
		st.loop_end = int(st.data.size() / 2)
	return st

func _process(delta: float) -> void:
	if _coin_combo_timer > 0.0:
		_coin_combo_timer -= delta
		if _coin_combo_timer <= 0.0:
			_coin_combo = 0
	if _bark_cooldown > 0.0:
		_bark_cooldown = maxf(0.0, _bark_cooldown - delta)

func _on_bgm_finished() -> void:
	if not muted and not bgm_muted and _bgm_player.stream != null:
		_bgm_player.play()

func _on_ambient_finished() -> void:
	if not muted and _ambient_player.stream != null and _active_chapter_audio > 0:
		_ambient_player.play()

func set_chapter_audio(ch_num: int) -> void:
	var target_ch: int = clampi(ch_num, 0, 5)
	if target_ch == _active_chapter_audio and _bgm_player.stream != null:
		_sync_bgm()
		_sync_ambient()
		return
	_active_chapter_audio = target_ch

	# Switch BGM track with gentle fade
	var next_bgm: AudioStream = _bgm_cache.get(target_ch, _bgm_cache.get(0, null))
	if next_bgm != null and _bgm_player.stream != next_bgm:
		_bgm_player.stream = next_bgm
		if not muted and not bgm_muted:
			_bgm_player.volume_db = -30.0
			_bgm_player.play()
			var tw := create_tween()
			tw.tween_property(_bgm_player, "volume_db", BGM_DUCK_DB if _is_ducked else BGM_BASE_DB, 0.45)

	# Switch ambient nature track (ch 1..5 only; silent on menus)
	if target_ch == 0 or not _ambient_cache.has(target_ch):
		if _ambient_player.playing:
			var tw_out := create_tween()
			tw_out.tween_property(_ambient_player, "volume_db", -42.0, 0.35)
			tw_out.tween_callback(_ambient_player.stop)
		_ambient_player.stream = null
	else:
		var next_amb: AudioStream = _ambient_cache[target_ch]
		if _ambient_player.stream != next_amb or not _ambient_player.playing:
			_ambient_player.stream = next_amb
			if not muted:
				_ambient_player.volume_db = -38.0
				_ambient_player.play()
				var tw_in := create_tween()
				tw_in.tween_property(_ambient_player, "volume_db", AMB_DUCK_DB if _is_ducked else AMB_BASE_DB, 0.55)

func set_muted(val: bool) -> void:
	muted = val
	if muted:
		stop_narration()
		if _bark_player != null and _bark_player.playing:
			_bark_player.stop()
	_sync_bgm()
	_sync_ambient()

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

func _sync_ambient() -> void:
	if _ambient_player == null or _ambient_player.stream == null:
		return
	if muted or _active_chapter_audio <= 0:
		if _ambient_player.playing:
			_ambient_player.stop()
	else:
		if not _ambient_player.playing:
			_ambient_player.play()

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

func play_voice_bark(bark_id: String, min_cooldown: float = 1.8, volume_db: float = 0.5, force: bool = false) -> bool:
	if muted or _bark_player == null:
		return false
	if not _bark_cache.has(bark_id):
		return false
	# Never interrupt full story narration
	if _voice_player != null and _voice_player.playing:
		return false
	if not force and _bark_cooldown > 0.0:
		return false
	_bark_cooldown = min_cooldown
	_last_bark_id = bark_id
	_bark_player.stream = _bark_cache[bark_id]
	_bark_player.volume_db = volume_db
	_bark_player.pitch_scale = randf_range(0.98, 1.03)
	if not _is_ducked and _bgm_player != null:
		var tw := create_tween()
		tw.tween_property(_bgm_player, "volume_db", BGM_BASE_DB - 5.0, 0.12)
	_bark_player.play()
	return true

func _on_bark_finished() -> void:
	if not _is_ducked and _bgm_player != null:
		var tw := create_tween()
		tw.tween_property(_bgm_player, "volume_db", BGM_BASE_DB, 0.25)

func set_ducked(is_ducked: bool) -> void:
	_is_ducked = is_ducked
	if _bgm_player != null:
		var target_db := BGM_DUCK_DB if is_ducked else BGM_BASE_DB
		var tw := create_tween()
		tw.tween_property(_bgm_player, "volume_db", target_db, 0.25)
	if _ambient_player != null and _ambient_player.playing:
		var amb_db := AMB_DUCK_DB if is_ducked else AMB_BASE_DB
		var tw2 := create_tween()
		tw2.tween_property(_ambient_player, "volume_db", amb_db, 0.25)

func play_narration(res_path: String) -> void:
	if _voice_player == null:
		return
	if _bark_player != null and _bark_player.playing:
		_bark_player.stop()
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
	if muted:
		return
	if not bgm_muted and _bgm_player != null and _bgm_player.stream != null and not _bgm_player.playing:
		_bgm_player.play()
	if _active_chapter_audio > 0 and _ambient_player != null and _ambient_player.stream != null and not _ambient_player.playing:
		_ambient_player.play()

func get_active_chapter_audio() -> int:
	return _active_chapter_audio

func get_loaded_bgm_count() -> int:
	return _bgm_cache.size()

func get_loaded_ambient_count() -> int:
	return _ambient_cache.size()

func get_loaded_bark_count() -> int:
	return _bark_cache.size()

func has_voice_bark(bark_id: String) -> bool:
	return _bark_cache.has(bark_id)
