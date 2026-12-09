class_name Sfx
extends RefCounted
## Piccoli suoni sintetizzati al volo (bip, sibili, scoppi): niente file audio.
## I suoni generati vengono tenuti in memoria e riusati.

static var _cache := {}


## Bip: onda quadra morbida. "sweep" sposta la frequenza verso la fine (Hz).
static func tone(freq: float, duration: float, sweep := 0.0, volume := 0.35) -> AudioStreamWAV:
	var key := "t%.0f_%.2f_%.0f_%.2f" % [freq, duration, sweep, volume]
	if _cache.has(key):
		return _cache[key]
	var rate := 22050
	var n := int(duration * rate)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		phase += TAU * (freq + sweep * t) / rate
		var v := clampf(sin(phase) * 2.5, -1.0, 1.0)  # quasi quadra: suono "elettronico"
		var env := minf(t * 30.0, 1.0) * (1.0 - t)
		data.encode_s16(i * 2, int(v * env * volume * 32767.0))
	_cache[key] = _wav(data, rate)
	return _cache[key]


## Rumore (sibilo o scoppio): "decay" alto = suono secco.
static func noise(duration: float, decay := 3.0, volume := 0.4, seed_value := 7) -> AudioStreamWAV:
	var key := "n%.2f_%.1f_%.2f_%d" % [duration, decay, volume, seed_value]
	if _cache.has(key):
		return _cache[key]
	var rate := 22050
	var n := int(duration * rate)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var data := PackedByteArray()
	data.resize(n * 2)
	var prev := 0.0
	for i in n:
		var t := float(i) / n
		prev = lerpf(prev, rng.randf_range(-1.0, 1.0), 0.6)
		var env := minf(t * 40.0, 1.0) * exp(-decay * t)
		data.encode_s16(i * 2, int(prev * env * volume * 32767.0))
	_cache[key] = _wav(data, rate)
	return _cache[key]


## Suona uno stream nel punto del nodo (si sente solo da vicino).
static func play_at(node: Node3D, stream: AudioStream, max_distance := 22.0, pitch := 1.0) -> void:
	if node == null or not node.is_inside_tree():
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.max_distance = max_distance
	player.unit_size = 6.0
	player.pitch_scale = pitch
	player.bus = &"Master"
	var scene := node.get_tree().current_scene
	(scene if scene else node.get_tree().root).add_child(player)
	player.global_position = node.global_position
	player.finished.connect(player.queue_free)
	player.play()


static func _wav(data: PackedByteArray, rate: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
