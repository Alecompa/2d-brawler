extends RefCounted

const Effects = preload("res://assets/audio/effects.gd")
const Performances = preload("res://code/audio/performances.gd")
const RATE = 22050
# Reuse immutable PCM between scene instances. Each player owns its own stream.
static var cue_data = {}


static func build(parent: Node) -> Dictionary:
	var sounds = {}
	for spec in Effects.PRESETS:
		sounds[spec[0]] = player_for(parent, simple(spec))
	for key in cue_keys():
		sounds[key] = player_for(parent, cue(key))
	return sounds


static func cue_keys():
	var keys = Effects.CUES.keys()
	for i in Performances.CALLS.size():
		keys.append("meow" + str(i))
	keys.append("victory")
	return keys


static func player_for(parent: Node, stream: AudioStreamWAV) -> AudioStreamPlayer:
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.max_polyphony = 4
	parent.add_child(player)
	return player


static func wav(bytes: PackedByteArray) -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	return stream


static func simple(spec: Array) -> AudioStreamWAV:
	var bytes = PackedByteArray()
	var n = int(spec[3] * RATE)
	bytes.resize(n * 2)
	var phase = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(spec[0])
	var noisy = spec[0] in ["fire", "shatter", "crack"]
	for i in n:
		var t = float(i) / n
		phase += lerpf(spec[1], spec[2], t) * TAU / RATE
		var wave = signf(sin(phase)) * 0.5
		if noisy:
			wave += rng.randf_range(-0.65, 0.65)
		bytes.encode_s16(i * 2, int(wave * 6200 * (1 - t)))
	return wav(bytes)


static func cue(key: String) -> AudioStreamWAV:
	if cue_data.has(key):
		return wav(cue_data[key])
	var mix = PackedFloat32Array()
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(key)
	if key.begins_with("meow"):
		mix = Performances.call_pcm(key.trim_prefix("meow").to_int(), RATE)
	else:
		var voices = Performances.fanfare() if key == "victory" else Effects.CUES[key]
		for voice in voices:
			add_voice(mix, voice, rng)
	var bytes = PackedByteArray()
	bytes.resize(mix.size() * 2)
	# Roll off DC from slow clock noise and keep headroom for overlapping cues.
	var bias = 0.0
	for i in mix.size():
		bias += (mix[i] - bias) * 0.009
		var wave = 0.36 * tanh((mix[i] - bias) / 0.4)
		var fade = minf(1.0, (mix.size() - i - 1) / 64.0)
		bytes.encode_s16(i * 2, roundi(wave * fade * 32767))
	cue_data[key] = bytes
	return wav(bytes)


static func add_voice(mix: PackedFloat32Array, voice: Array, rng: RandomNumberGenerator):
	var start = roundi(voice[1] * RATE * 0.001)
	var count = roundi(voice[2] * RATE * 0.001)
	var attack = roundi((voice[6] if voice.size() > 6 else 1) * RATE * 0.001)
	if mix.size() < start + count:
		mix.resize(start + count)
	var step = float(voice[3]) / RATE
	var bend = pow(float(voice[4]) / voice[3], 1.0 / count)
	var phase = 0.0
	var wave = 0.0
	for i in count:
		phase += step
		step *= bend
		if phase >= 1.0:
			phase -= 1.0
			if voice[0] == "noise":
				wave = rng.randf_range(-1, 1)
		match voice[0]:
			"sine":
				wave = sin(phase * TAU)
			"triangle":
				wave = 1.0 - absf(phase * 4.0 - 2.0)
			"pulse":
				wave = 1.0 if phase < 0.25 else -1.0 / 3.0
		var env = float(i) / attack if i < attack else float(count - i) / (count - attack)
		mix[start + i] += wave * voice[5] * env
