## Phase 5 procedural neighborhood audio synthesizer.
## Synthesizes 16-bit mono PCM AudioStreamWAV streams in GDScript with zero
## external audio file dependencies.
class_name NeighborhoodAudio
extends Node3D

const MIX_RATE := 22050
const BGM_NOTES := [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 440.00, 392.00]

var current_zone: StringName = &"street"
var current_surface: StringName = &"asphalt"

var _bgm_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _footstep_player: AudioStreamPlayer
var _copter_player: AudioStreamPlayer
var _chime_player: AudioStreamPlayer

var _ambient_streams: Dictionary = {}
var _footstep_streams: Dictionary = {}
var _player: CharacterBody3D
var _step_timer := 0.0


func _ready() -> void:
	_build_streams()
	_build_players()
	_connect_signals()
	_find_player()
	if _bgm_player != null:
		_bgm_player.play()
	if _ambient_player != null:
		_ambient_player.play()


func _exit_tree() -> void:
	if EventBus.flight_started.is_connected(_on_flight_started):
		EventBus.flight_started.disconnect(_on_flight_started)
	if EventBus.flight_landed.is_connected(_on_flight_landed):
		EventBus.flight_landed.disconnect(_on_flight_landed)
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.toast_requested.is_connected(_on_toast_requested):
		EventBus.toast_requested.disconnect(_on_toast_requested)
	for player in [_bgm_player, _ambient_player, _footstep_player, _copter_player, _chime_player]:
		if player != null:
			player.stop()
			player.stream = null
	_ambient_streams.clear()
	_footstep_streams.clear()
	_player = null


func _process(delta: float) -> void:
	if _player == null:
		_find_player()
	if _player == null:
		return

	var pos := _player.global_position
	var next_zone := evaluate_zone_for_position(pos)
	if next_zone != current_zone:
		current_zone = next_zone
		if _ambient_player != null and _ambient_streams.has(current_zone):
			_ambient_player.stream = _ambient_streams[current_zone]
			_ambient_player.play()

	var flight_ctrl = _player.get("flight_controller")
	var is_flying := flight_ctrl != null and bool(flight_ctrl.get("is_flying"))
	if is_flying:
		update_copter_pitch_for_speed(_player.velocity.length())
	else:
		update_copter_pitch_for_speed(0.0)
	var planar_speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	if not is_flying and _player.is_on_floor() and planar_speed > 0.25:
		var next_surface := detect_surface_at(pos)
		if next_surface != current_surface:
			current_surface = next_surface
			if _footstep_player != null and _footstep_streams.has(current_surface):
				_footstep_player.stream = _footstep_streams[current_surface]
		_step_timer -= delta
		if _step_timer <= 0.0:
			if _footstep_player != null:
				_footstep_player.play()
			_step_timer = 0.30 if planar_speed > 4.5 else 0.44
	else:
		_step_timer = 0.05


func update_copter_pitch_for_speed(speed: float) -> float:
	var pitch := clampf(0.95 + speed / 30.0, 0.95, 1.28)
	if _copter_player != null:
		_copter_player.pitch_scale = pitch
	return pitch


func evaluate_zone_for_position(world_pos: Vector3) -> StringName:
	if absf(world_pos.z - 118.8) < 22.0:
		return &"river"
	if world_pos.z >= 140.0:
		return &"hill"
	if world_pos.x < -75.0 and absf(world_pos.z + 6.75) < 25.0:
		return &"park"
	if Vector2(world_pos.x - 103.95, world_pos.z - 56.7).length() < 24.0:
		return &"open_lot"
	return &"street"


func detect_surface_at(world_pos: Vector3) -> StringName:
	if absf(world_pos.x) < 6.75 and absf(world_pos.z - 118.8) < 12.5:
		return &"wood"
	if absf(world_pos.z + 43.20) < 7.5 or absf(world_pos.z - 31.05) < 6.1 or absf(world_pos.x) < 6.75 or (absf(world_pos.x - 76.95) < 5.4 and absf(world_pos.z + 4.05) < 105.0):
		return &"asphalt"
	return &"grass"


func _find_player() -> void:
	var builder := get_parent()
	var world := builder.get_parent() if builder != null else null
	if world != null:
		_player = world.get_node_or_null("Player") as CharacterBody3D


func _build_streams() -> void:
	_ambient_streams[&"street"] = _synth_ambient_stream(220.0, 0.14, 2.0, 11)
	_ambient_streams[&"river"] = _synth_ambient_stream(165.0, 0.28, 2.0, 23)
	_ambient_streams[&"hill"] = _synth_ambient_stream(293.66, 0.18, 2.0, 37)
	_ambient_streams[&"park"] = _synth_ambient_stream(329.63, 0.16, 2.0, 53)
	_ambient_streams[&"open_lot"] = _synth_ambient_stream(246.94, 0.15, 2.0, 71)

	_footstep_streams[&"asphalt"] = _synth_footstep_stream(190.0, 0.12, 28.0)
	_footstep_streams[&"grass"] = _synth_footstep_stream(120.0, 0.14, 18.0)
	_footstep_streams[&"wood"] = _synth_footstep_stream(260.0, 0.12, 24.0)


func _build_players() -> void:
	_bgm_player = _add_player("BGMPlayer", _synth_bgm_stream(), -16.0)
	_ambient_player = _add_player("AmbientPlayer", _ambient_streams[current_zone], -22.0)
	_footstep_player = _add_player("FootstepPlayer", _footstep_streams[current_surface], -15.0)
	_copter_player = _add_player("CopterPlayer", _synth_copter_stream(), -14.0)
	_chime_player = _add_player("ChimePlayer", _synth_chime_stream(), -14.0)


func _add_player(node_name: String, stream: AudioStreamWAV, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	return player


func _connect_signals() -> void:
	if not EventBus.flight_started.is_connected(_on_flight_started):
		EventBus.flight_started.connect(_on_flight_started)
	if not EventBus.flight_landed.is_connected(_on_flight_landed):
		EventBus.flight_landed.connect(_on_flight_landed)
	if not EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.connect(_on_dialogue_requested)
	if not EventBus.toast_requested.is_connected(_on_toast_requested):
		EventBus.toast_requested.connect(_on_toast_requested)


func _on_flight_started() -> void:
	if _copter_player != null and is_inside_tree() and not _copter_player.playing:
		_copter_player.play()


func _on_flight_landed() -> void:
	if _copter_player != null and _copter_player.playing:
		_copter_player.stop()


func _on_dialogue_requested(_speaker: String, _text: String) -> void:
	_play_chime()


func _on_toast_requested(_message: String) -> void:
	_play_chime()


func _play_chime() -> void:
	if _chime_player != null and is_inside_tree():
		_chime_player.play()


func _synth_bgm_stream() -> AudioStreamWAV:
	var duration := 4.0
	var sample_count := int(roundf(duration * float(MIX_RATE)))
	var note_count := BGM_NOTES.size()
	var note_duration := duration / float(note_count)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	for i in sample_count:
		var t := float(i) / float(MIX_RATE)
		var note_idx := mini(int(t / note_duration), note_count - 1)
		var local_t := t - float(note_idx) * note_duration
		var freq: float = BGM_NOTES[note_idx]
		var attack := minf(local_t / 0.015, 1.0)
		var decay := exp(-local_t * 5.2)
		var tail_fade := minf((note_duration - local_t) / 0.02, 1.0)
		var env := attack * decay * tail_fade
		var tone := sin(TAU * freq * local_t) * 0.55 + sin(TAU * freq * 2.0 * local_t) * 0.16
		samples[i] = tone * env * 0.45
	return _pack_wav(samples, true)


func _synth_ambient_stream(base_freq: float, noise_level: float, duration: float, seed_val: int) -> AudioStreamWAV:
	var sample_count := int(roundf(duration * float(MIX_RATE)))
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var lp := 0.0
	var k1 := roundf(base_freq * duration) / duration
	var k2 := roundf(base_freq * 1.5 * duration) / duration
	for i in sample_count:
		var t := float(i) / float(MIX_RATE)
		var mod := 0.65 + 0.35 * sin(TAU * (1.0 / duration) * t)
		var white := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.08)
		var pad := (sin(TAU * k1 * t) * 0.25 + sin(TAU * k2 * t) * 0.12) * mod
		var loop_env := sin(PI * float(i) / float(sample_count))
		samples[i] = (pad + lp * noise_level * (0.4 + 0.6 * loop_env)) * 0.35
	return _pack_wav(samples, true)


func _synth_footstep_stream(base_freq: float, duration: float, decay_rate: float) -> AudioStreamWAV:
	var sample_count := int(roundf(duration * float(MIX_RATE)))
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(base_freq)
	for i in sample_count:
		var t := float(i) / float(MIX_RATE)
		var env := minf(t / 0.004, 1.0) * exp(-t * decay_rate)
		var thump := sin(TAU * base_freq * t * (1.0 - t * 2.0)) * 0.55
		var scuff := rng.randf_range(-1.0, 1.0) * 0.35
		samples[i] = (thump + scuff) * env * 0.65
	return _pack_wav(samples, false)


func _synth_copter_stream() -> AudioStreamWAV:
	var duration := 1.0
	var sample_count := int(roundf(duration * float(MIX_RATE)))
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var lp := 0.0
	for i in sample_count:
		var t := float(i) / float(MIX_RATE)
		var pulse := 0.55 + 0.45 * sin(TAU * 14.0 * t)
		var hum := sin(TAU * 112.0 * t) * 0.35 + sin(TAU * 224.0 * t) * 0.15
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.14)
		samples[i] = (hum + lp * 0.28) * pulse * 0.42
	return _pack_wav(samples, true)


func _synth_chime_stream() -> AudioStreamWAV:
	var duration := 0.45
	var sample_count := int(roundf(duration * float(MIX_RATE)))
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	for i in sample_count:
		var t := float(i) / float(MIX_RATE)
		var s := 0.0
		if t < 0.22:
			var e1 := minf(t / 0.01, 1.0) * exp(-t * 14.0)
			s += (sin(TAU * 523.25 * t) + 0.3 * sin(TAU * 1046.5 * t)) * e1
		if t >= 0.12:
			var t2 := t - 0.12
			var e2 := minf(t2 / 0.01, 1.0) * exp(-t2 * 10.0)
			s += (sin(TAU * 659.25 * t2) + 0.3 * sin(TAU * 1318.5 * t2)) * e2
		samples[i] = s * 0.45
	return _pack_wav(samples, false)


func _pack_wav(samples: PackedFloat32Array, looped: bool) -> AudioStreamWAV:
	var sample_count := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for i in sample_count:
		var val := clampf(samples[i], -1.0, 1.0)
		bytes.encode_s16(i * 2, int(roundf(val * 32767.0)))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	if looped:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = sample_count
	else:
		wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return wav
