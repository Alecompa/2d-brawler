extends RefCounted

const Effects = preload("res://assets/audio/effects.gd")


static func build(parent: Node) -> Dictionary:
	var sounds = {}
	for spec in Effects.PRESETS:
		var stream = AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		var bytes = PackedByteArray()
		var n = int(spec[3] * 22050)
		bytes.resize(n * 2)
		var phase = 0.0
		for i in n:
			var t = float(i) / n
			phase += lerpf(spec[1], spec[2], t) * TAU / 22050
			var wave = sign(sin(phase)) * 0.5
			if spec[0].begins_with("meow"):
				wave = (sin(phase) + 0.4 * sin(phase * 2)) * sin(PI * t) * 0.65
			if spec[0] in ["fire", "boom", "ko", "shatter", "crack"]:
				wave += randf_range(-0.65, 0.65)
			bytes.encode_s16(i * 2, int(wave * 6200 * (1 - t)))
		stream.data = bytes
		var player = AudioStreamPlayer.new()
		player.stream = stream
		player.max_polyphony = 4
		parent.add_child(player)
		sounds[spec[0]] = player
	return sounds
