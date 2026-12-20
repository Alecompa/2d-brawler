extends RefCounted

# Short calls follow the 600 ms mouth animation. Each syllable describes
# onset, duration, three pitch targets, vibrato depth and brightness.
const CALLS = [
	[[0, 170, 400, 751, 690, 0.01, 0.6], [195, 260, 680, 570, 360, 0.02, 0.4]],  # Byte
	[[0, 480, 340, 620, 280, 0.025, 0.2]],  # Miso
	[[0, 85, 625, 830, 710, 0.01, 0.7], [105, 290, 420, 805, 640, 0.035, 0.65]],  # Vex
	[[0, 126, 660, 880, 810, 0, 0.25], [158, 158, 820, 1080, 975, 0.014, 0.25]],  # Pip
	[[0, 390, 580, 830, 410, 0.045, 0.12]],  # Ghost
	[[0, 525, 175, 335, 152, 0.055, 0.85]],  # Tank
	[[0, 260, 350, 540, 475, 0.016, 0.33], [276, 236, 480, 645, 315, 0.03, 0.4]],  # Nori
	[
		[0, 95, 490, 565, 535, 0, 0.6],
		[128, 95, 622, 685, 645, 0, 0.6],
		[256, 169, 760, 935, 730, 0.02, 0.48]
	],  # Pixel
	[[0, 490, 138, 220, 110, 0.02, 0.72]], # Deep
	[[0, 90, 900, 1430, 1100, 0.02, 0.28], [130, 120, 1150, 1330, 920, 0, 0.3]], # Tiny
	[[0, 110, 330, 330, 330, 0, 0.8], [125, 110, 660, 660, 660, 0, 0.8], [250, 145, 440, 440, 440, 0, 0.8]], # Robotic
	[[0, 140, 240, 450, 395, 0.04, 0.5], [165, 425, 410, 940, 215, 0.08, 0.6]], # Dramatic
]


static func call_pcm(index, rate):
	var mix = PackedFloat32Array()
	for syllable in CALLS[index]:
		var start = roundi(syllable[0] * rate * 0.001)
		var count = roundi(syllable[1] * rate * 0.001)
		var phase = 0.0
		mix.resize(start + count)
		for i in count:
			var t = float(i) / count
			var hz = lerpf(syllable[2], syllable[3], smoothstep(0, 0.38, t))
			hz = lerpf(hz, syllable[4], smoothstep(0.38, 1, t))
			hz *= 1 + syllable[5] * sin(TAU * 7 * i / rate)
			phase += hz * TAU / rate
			# The nasal onset opens into a brighter vowel and rounds off again.
			var vowel = sin(t * PI)
			var tone = sin(phase) + 0.38 * sin(phase * 2 + 0.9 * vowel)
			tone += syllable[6] * vowel * (sin(phase * 3) + 0.38 * sin(phase * 4))
			var env = smoothstep(0, 0.12, t) * (1 - smoothstep(0.46, 1, t))
			mix[start + i] = 0.144 * tone * env
	if index == 4:
		var delay = roundi(rate * 0.128)
		var size = mix.size()
		mix.resize(size + delay)
		for i in range(size - 1, -1, -1):
			mix[i + delay] += 0.32 * mix[i]
	return mix


# Two bars of 150 BPM. The crown toss lands on the third beat.
static func fanfare():
	var voices = []
	for note in [
		[0, 72, 1],
		[1, 76, 1],
		[2, 79, 2],
		[4, 84, 3],
		[7, 81, 1],
		[8, 86, 4],
		[13, 84, 1],
		[14, 81, 2],
		[16, 79, 2],
		[18, 81, 2],
		[20, 84, 2],
		[22, 86, 2],
		[24, 88, 8]
	]:
		var hz = 440 * pow(2, (note[1] - 69) / 12.0)
		var ms = note[0] * 100
		voices.append(["pulse", ms, note[2] * 95, hz, hz, 0.153, 5])
		voices.append(["sine", ms, note[2] * 100, hz * 0.5, hz * 0.5, 0.13, 9])
		voices.append(["triangle", ms + 35, note[2] * 88, hz * 1.005, hz * 1.005, 0.07, 6])
	for i in 8:
		var bass = [131, 165, 175, 175, 147, 196, 131, 65][i]
		voices.append(["triangle", i * 400, 376, bass, bass, 0.21, 4])
		voices.append(["sine", i * 400, 105, 178, 53, 0.17])
		voices.append(["noise", i * 400 + 200, 66, 14400, 5400, 0.09])
	for i in 4:
		var hz = [1047, 1319, 1568, 2093][i]
		voices.append(["sine", 2400 + 100 * i, 480, hz, hz, 0.084, 8])
	return voices
