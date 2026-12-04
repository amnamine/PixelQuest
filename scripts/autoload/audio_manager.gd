extends Node

const SFX_POOL_SIZE: int = 12
const SAMPLE_RATE: int = 22050

const SFX_PATHS: Dictionary = {
	"jump": "res://assets/kenney/digital-audio/Audio/phaseJump2.ogg",
	"land": "res://assets/kenney/interface-sounds/Audio/drop_002.ogg",
	"coin": "res://assets/kenney/digital-audio/Audio/powerUp7.ogg",
	"gem": "res://assets/kenney/digital-audio/Audio/threeTone2.ogg",
	"food": "res://assets/kenney/digital-audio/Audio/powerUp4.ogg",
	"hurt": "res://assets/kenney/digital-audio/Audio/lowDown.ogg",
	"die": "res://assets/kenney/digital-audio/Audio/phaserDown3.ogg",
	"stomp": "res://assets/kenney/digital-audio/Audio/pepSound3.ogg",
	"spring": "res://assets/kenney/digital-audio/Audio/phaseJump5.ogg",
	"break": "res://assets/kenney/digital-audio/Audio/spaceTrash2.ogg",
	"key": "res://assets/kenney/digital-audio/Audio/twoTone2.ogg",
	"door": "res://assets/kenney/interface-sounds/Audio/open_002.ogg",
	"checkpoint": "res://assets/kenney/digital-audio/Audio/powerUp9.ogg",
	"click": "res://assets/kenney/interface-sounds/Audio/click_002.ogg",
	"hover": "res://assets/kenney/interface-sounds/Audio/tick_001.ogg",
	"win": "res://assets/kenney/music-jingles/jingles_NES03.ogg",
	"lose": "res://assets/kenney/music-jingles/jingles_NES00.ogg",
	"shoot": "res://assets/kenney/digital-audio/Audio/laser4.ogg",
	"boss_hit": "res://assets/kenney/digital-audio/Audio/zap1.ogg",
	"boss_die": "res://assets/kenney/music-jingles/jingles_NES12.ogg",
	"level_complete": "res://assets/kenney/music-jingles/jingles_NES09.ogg",
}

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _sfx_cache: Dictionary = {}

var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _active_music: AudioStreamPlayer
var _current_track: String = ""
var _music_cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sfx_bus := "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	var music_bus := "Music" if AudioServer.get_bus_index("Music") >= 0 else "Master"

	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = sfx_bus
		add_child(p)
		_sfx_players.append(p)

	_music_a = AudioStreamPlayer.new()
	_music_a.bus = music_bus
	add_child(_music_a)

	_music_b = AudioStreamPlayer.new()
	_music_b.bus = music_bus
	add_child(_music_b)

	_active_music = _music_a


func _exit_tree() -> void:
	_sfx_cache.clear()
	_music_cache.clear()


func play_sfx(key: String, pitch_jitter: float = 0.05) -> void:
	var stream := _get_sfx_stream(key)
	if stream == null:
		return
	var player := _sfx_players[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % SFX_POOL_SIZE
	player.stream = stream
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 1.0
	player.play()


func play_music(track_name: String, fade_time: float = 0.5) -> void:
	if track_name == _current_track and _active_music.playing:
		return
	_current_track = track_name
	var stream := _get_music_stream(track_name)
	if stream == null:
		return

	var next_player := _music_b if _active_music == _music_a else _music_a
	var prev_player := _active_music
	_active_music = next_player

	next_player.stream = stream
	next_player.volume_db = -40.0
	next_player.play()

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(next_player, "volume_db", -6.0, fade_time)
	if prev_player.playing:
		tw.tween_property(prev_player, "volume_db", -40.0, fade_time)
		tw.chain().tween_callback(prev_player.stop)


func stop_music(fade_time: float = 0.3) -> void:
	_current_track = ""
	if not _active_music.playing:
		return
	var p := _active_music
	var tw := create_tween()
	tw.tween_property(p, "volume_db", -40.0, fade_time)
	tw.tween_callback(p.stop)


func _get_sfx_stream(key: String) -> AudioStream:
	if _sfx_cache.has(key):
		return _sfx_cache[key]
	var path: String = SFX_PATHS.get(key, "")
	if not path.is_empty() and ResourceLoader.exists(path):
		var res := load(path) as AudioStream
		if res != null:
			_sfx_cache[key] = res
			return res
	var fallback := _make_beep_wav(440.0, 0.12)
	_sfx_cache[key] = fallback
	return fallback


func _get_music_stream(track_name: String) -> AudioStream:
	if _music_cache.has(track_name):
		return _music_cache[track_name]
	var stream := _generate_chiptune_loop(track_name)
	_music_cache[track_name] = stream
	return stream


func _make_beep_wav(freq: float, duration: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / float(SAMPLE_RATE)
		var env := 1.0 - (float(i) / float(count))
		var sample := sin(TAU * freq * t) * env * 0.35
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, s16)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.data = data
	return wav


func _generate_chiptune_loop(track_name: String) -> AudioStreamWAV:
	var melodies: Dictionary = {
		"menu": [261.63, 329.63, 392.00, 523.25, 392.00, 329.63, 293.66, 349.23],
		"world1": [261.63, 293.66, 329.63, 392.00, 329.63, 392.00, 440.00, 392.00],
		"world2": [293.66, 349.23, 440.00, 392.00, 349.23, 329.63, 293.66, 261.63],
		"world3": [329.63, 392.00, 493.88, 523.25, 493.88, 440.00, 392.00, 329.63],
		"world4": [220.00, 261.63, 246.94, 220.00, 196.00, 220.00, 261.63, 293.66],
		"world5": [196.00, 233.08, 261.63, 293.66, 261.63, 233.08, 196.00, 174.61],
		"boss": [146.83, 174.61, 196.00, 146.83, 220.00, 196.00, 174.61, 164.81],
	}
	var notes: Array = melodies.get(track_name, melodies["world1"])
	var note_dur := 0.28 if track_name != "boss" else 0.20
	var total_dur := note_dur * float(notes.size())
	var total_samples := int(SAMPLE_RATE * total_dur)
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	for i in total_samples:
		var t := float(i) / float(SAMPLE_RATE)
		var note_idx := mini(int(t / note_dur), notes.size() - 1)
		var local_t := t - float(note_idx) * note_dur
		var env := minf(local_t / 0.015, 1.0) * maxf(0.0, 1.0 - (local_t / note_dur) * 0.7)
		var freq: float = float(notes[note_idx])
		var bass_freq: float = freq * 0.5
		var lead := (1.0 if fmod(t * freq, 1.0) < 0.5 else -1.0) * 0.14
		var bass := sin(TAU * bass_freq * t) * 0.16
		var sample := (lead * env + bass) * 0.55
		var s16 := clampi(int(sample * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, s16)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total_samples
	wav.data = data
	return wav
