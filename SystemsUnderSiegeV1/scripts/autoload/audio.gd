extends Node
## Procedural sound cues. No external audio files are required or licensed.

const RATE := 22050
const POOL_SIZE := 10

var unlocked: bool = false
var clips: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _ambient: AudioStreamPlayer = null


func _ready() -> void:
	_build_clips()
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		_players.append(player)
	_ambient = AudioStreamPlayer.new()
	_ambient.bus = "Master"
	add_child(_ambient)
	apply_volumes()


func _build_clips() -> void:
	clips["ui_hover"] = _tone(880.0, 0.05, "sine", 2.0, 0.28)
	clips["ui_confirm"] = _chord([660.0, 990.0], 0.16, 0.24)
	clips["ui_error"] = _tone(170.0, 0.20, "square", 1.2, 0.22)
	clips["pulse"] = _sweep(420.0, 1250.0, 0.22, 0.30)
	clips["disable"] = _chord([330.0, 495.0, 660.0], 0.26, 0.26)
	clips["correct"] = _chord([523.0, 659.0, 784.0], 0.34, 0.25)
	clips["wrong"] = _tone(220.0, 0.26, "triangle", 1.0, 0.24)
	clips["badge"] = _chord([523.0, 784.0, 1046.0], 0.55, 0.26)
	clips["mission"] = _chord([392.0, 523.0, 659.0, 784.0], 0.75, 0.24)
	clips["station"] = _sweep(300.0, 800.0, 0.35, 0.18)
	clips["ambient"] = _ambient_loop()


func _tone(freq: float, duration: float, waveform: String, decay: float, gain: float) -> AudioStreamWAV:
	var frames := int(RATE * duration)
	var bytes := PackedByteArray()
	for i in frames:
		var t := float(i) / float(RATE)
		var phase := TAU * freq * t
		var sample := 0.0
		match waveform:
			"square":
				sample = 1.0 if sin(phase) >= 0.0 else -1.0
			"triangle":
				sample = 2.0 / PI * asin(sin(phase))
			"saw":
				sample = 2.0 * (freq * t - floor(freq * t)) - 1.0
			_:
				sample = sin(phase)
		var envelope := pow(maxf(0.0, 1.0 - float(i) / float(frames)), decay)
		_append_sample(bytes, sample * envelope * gain)
	return _wav(bytes, false)


func _chord(frequencies: Array, duration: float, gain: float) -> AudioStreamWAV:
	var frames := int(RATE * duration)
	var bytes := PackedByteArray()
	for i in frames:
		var t := float(i) / float(RATE)
		var envelope := pow(maxf(0.0, 1.0 - float(i) / float(frames)), 1.7)
		var sample := 0.0
		for freq in frequencies:
			sample += sin(TAU * float(freq) * t)
		sample /= float(frequencies.size())
		_append_sample(bytes, sample * envelope * gain)
	return _wav(bytes, false)


func _sweep(from_freq: float, to_freq: float, duration: float, gain: float) -> AudioStreamWAV:
	var frames := int(RATE * duration)
	var bytes := PackedByteArray()
	var phase := 0.0
	for i in frames:
		var fraction := float(i) / float(frames)
		var freq := from_freq + (to_freq - from_freq) * fraction
		phase += TAU * freq / float(RATE)
		var envelope := sin(PI * fraction)
		_append_sample(bytes, sin(phase) * envelope * gain)
	return _wav(bytes, false)


func _ambient_loop() -> AudioStreamWAV:
	var frames := RATE * 4
	var bytes := PackedByteArray()
	for i in frames:
		var t := float(i) / float(RATE)
		var hum := sin(TAU * 55.0 * t) * 0.055 + sin(TAU * 110.0 * t) * 0.025
		var shimmer := sin(TAU * 880.0 * t) * 0.008 * (0.5 + 0.5 * sin(TAU * 0.25 * t))
		_append_sample(bytes, hum + shimmer)
	return _wav(bytes, true)


func _append_sample(bytes: PackedByteArray, value: float) -> void:
	var sample := int(clampf(value * 32767.0, -32768.0, 32767.0))
	bytes.append(sample & 0xFF)
	bytes.append((sample >> 8) & 0xFF)


func _wav(bytes: PackedByteArray, loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func unlock() -> void:
	if unlocked:
		return
	unlocked = true
	AudioServer.set_bus_mute(0, false)
	apply_volumes()
	play("ui_confirm", 0.4)


func apply_volumes() -> void:
	var settings: Dictionary = Progress.settings
	var master := clampf(float(settings.get("master_volume", 0.9)), 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master, 0.0001)))
	if _ambient != null:
		_ambient.volume_db = linear_to_db(maxf(master * float(settings.get("music_volume", 0.45)), 0.0001))


func play(sound: String, volume_scale: float = 1.0) -> void:
	if not unlocked or not clips.has(sound):
		return
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = clips[sound]
	var sfx := clampf(float(Progress.settings.get("sfx_volume", 0.9)), 0.0, 1.0)
	player.volume_db = linear_to_db(maxf(sfx * volume_scale, 0.0001))
	player.play()


func start_ambient() -> void:
	if not unlocked or _ambient == null:
		return
	_ambient.stream = clips["ambient"]
	if not _ambient.playing:
		_ambient.play()


func stop_ambient() -> void:
	if _ambient != null and _ambient.playing:
		_ambient.stop()
