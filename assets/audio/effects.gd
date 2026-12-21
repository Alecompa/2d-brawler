extends RefCounted

# Event, start frequency (Hz), end frequency (Hz), duration (seconds).
const PRESETS = [
	["jump", 300, 770, 0.1],
	["fire", 680, 45, 0.09],
	["grab", 670, 1250, 0.09],
	["stick", 940, 720, 0.05],
	["toss", 360, 125, 0.10],
	["steal", 1800, 390, 0.12],
	["warp", 420, 1520, 0.2],
	["heart", 890, 1300, 0.17],
	["shatter", 2700, 320, 0.16],
	["crack", 240, 56, 0.105],
	["zap", 1200, 150, 0.14],
	["ding", 936, 1420, 0.19],
	["pop", 550, 108, 0.085],
	["charge", 230, 1600, 0.34],
]

# Layered one-shots. Each voice has a start and length in ms, initial and
# final frequency in Hz, gain and optional attack in ms. For noise, frequency
# is the chip clock. Voices share the cue's fixed gain so layers can answer
# each other without bringing quiet tails up to full volume.
const CUES = {
	"lava_switch": [
		["noise", 0, 52, 4200, 280, 0.15],
		["triangle", 0, 112, 220, 196, 0.29],
		["pulse", 68, 94, 659, 659, 0.12],
		["triangle", 132, 210, 986, 988, 0.29]
	],
	"lava_burn": [
		["noise", 0, 365, 10200, 380, 0.17],
		["triangle", 0, 228, 230, 48, 0.32],
		["sine", 76, 158, 315, 80, 0.22]
	],
	"courier_box": [
		["triangle", 0, 87, 390, 392, 0.30],
		["triangle", 58, 90, 587, 587, 0.29],
		["sine", 111, 178, 784, 784, 0.26]
	],
	"courier_tick": [
		["pulse", 0, 57, 880, 880, 0.13],
		["triangle", 0, 86, 440, 436, 0.24]
	],
	"courier_drop": [
		["noise", 0, 70, 4300, 350, 0.15],
		["triangle", 0, 132, 370, 168, 0.32],
		["triangle", 98, 134, 220, 104, 0.29]
	],
	"courier_post": [
		["noise", 0, 48, 5000, 700, 0.12],
		["triangle", 0, 134, 523, 523, 0.31],
		["triangle", 94, 156, 659, 659, 0.28],
		["triangle", 186, 230, 784, 784, 0.31],
		["sine", 274, 375, 1046, 1046, 0.24]
	],
	"courier_out": [
		["pulse", 0, 121, 659, 622, 0.14],
		["pulse", 121, 122, 392, 370, 0.14],
		["triangle", 230, 263, 247, 110, 0.29]
	],
	"sprint_1": [
		["triangle", 0, 164, 515, 523, 0.30],
		["pulse", 0, 58, 1046, 1046, 0.105],
		["sine", 46, 151, 1046, 1046, 0.12]
	],
	"sprint_2": [
		["triangle", 0, 164, 578, 587, 0.30],
		["pulse", 0, 58, 1174, 1174, 0.105],
		["sine", 46, 151, 1174, 1174, 0.12]
	],
	"sprint_3": [
		["triangle", 0, 164, 650, 659, 0.30],
		["pulse", 0, 58, 1318, 1318, 0.105],
		["sine", 46, 151, 1318, 1318, 0.12]
	],
	"sprint_4": [
		["triangle", 0, 164, 774, 784, 0.30],
		["pulse", 0, 58, 1568, 1568, 0.105],
		["sine", 46, 151, 1568, 1568, 0.12]
	],
	"sprint_5": [
		["triangle", 0, 164, 868, 880, 0.30],
		["pulse", 0, 58, 1760, 1760, 0.105],
		["sine", 46, 151, 1760, 1760, 0.12]
	],
	"sprint_bell": [
		["noise", 0, 24, 15200, 640, 0.12],
		["sine", 0, 810, 1047, 1046, 0.27],
		["sine", 0, 486, 2095, 2093, 0.12],
		["sine", 0, 184, 2847, 2840, 0.09],
		["triangle", 38, 460, 523, 523, 0.13],
		["sine", 143, 672, 1568, 1568, 0.14]
	],
	"sprint_miss": [
		["triangle", 0, 140, 392, 330, 0.22],
		["pulse", 96, 182, 262, 196, 0.14]
	],
	"unbox":
	[
		["noise", 0, 54, 14000, 540, 0.19],
		["triangle", 0, 60, 300, 85, 0.25],
		["pulse", 28, 72, 660, 659, 0.12],
		["triangle", 83, 105, 988, 988, 0.21],
		["sine", 142, 175, 1318, 1320, 0.18]
	],
	"coil":
	[
		["triangle", 0, 200, 124, 740, 0.22, 15],
		["sine", 0, 198, 256, 1410, 0.145, 32],
		["noise", 35, 158, 560, 4200, 0.08],
		["pulse", 108, 88, 740, 1030, 0.085]
	],
	"perfect":
	[
		["noise", 0, 29, 18100, 3100, 0.17],
		["sine", 0, 119, 774, 784, 0.23],
		["triangle", 37, 141, 1175, 1175, 0.19],
		["sine", 84, 216, 1568, 1575, 0.21],
		["sine", 118, 145, 2349, 2356, 0.08]
	],
	"riposte":
	[
		["noise", 0, 155, 900, 16100, 0.14, 9],
		["triangle", 0, 94, 920, 171, 0.22],
		["sine", 27, 118, 1360, 372, 0.17]
	],
	"stomp":
	[
		["noise", 0, 55, 5200, 540, 0.2],
		["sine", 0, 110, 184, 47, 0.29],
		["triangle", 39, 166, 200, 990, 0.205],
		["sine", 101, 133, 510, 1110, 0.125]
	],
	"flop":
	[
		["sine", 0, 116, 430, 89, 0.23],
		["triangle", 0, 130, 298, 58, 0.16],
		["noise", 58, 110, 4300, 410, 0.16],
		["sine", 114, 120, 119, 51, 0.18]
	],
	"spring":
	[
		["triangle", 0, 102, 142, 609, 0.2],
		["sine", 17, 154, 390, 950, 0.18],
		["sine", 72, 132, 570, 1020, 0.12]
	],
	"alarm":
	[
		["pulse", 0, 120, 456, 441, 0.14],
		["triangle", 0, 118, 910, 890, 0.18],
		["pulse", 175, 125, 350, 330, 0.155],
		["triangle", 175, 130, 704, 670, 0.17]
	],
	"crush":
	[
		["noise", 0, 152, 14500, 460, 0.23],
		["sine", 0, 264, 162, 36, 0.27],
		["triangle", 24, 150, 447, 68, 0.15],
		["noise", 98, 164, 8510, 480, 0.14],
		["sine", 133, 156, 736, 603, 0.09]
	],
	# Three stepped pulses over a rising, grainy electrical hum.
	"sizzle":
	[
		["triangle", 0, 710, 112, 376, 0.18, 30],
		["noise", 0, 725, 650, 10300, 0.12, 45],
		["pulse", 0, 180, 392, 440, 0.108],
		["pulse", 278, 146, 587, 623, 0.12],
		["pulse", 501, 110, 784, 880, 0.13],
		["pulse", 654, 92, 1175, 1244, 0.145]
	],
	"shock":
	[
		["noise", 0, 164, 20300, 2120, 0.26],
		["pulse", 0, 113, 1790, 121, 0.15],
		["sine", 6, 216, 190, 43, 0.26],
		["noise", 64, 152, 15600, 4300, 0.17],
		["triangle", 81, 164, 834, 82, 0.16]
	],
	# A wet launch, an inflating two-note glissando and a short glassy pop.
	"bubble":
	[
		["sine", 0, 115, 192, 985, 0.29],
		["noise", 0, 52, 8000, 1600, 0.12],
		["triangle", 54, 101, 371, 1175, 0.15],
		["sine", 112, 81, 640, 1568, 0.14]
	],
	"trap":
	[
		["triangle", 0, 255, 190, 750, 0.16, 12],
		["sine", 0, 208, 265, 787, 0.23],
		["sine", 94, 253, 350, 1050, 0.18, 20],
		["sine", 190, 165, 784, 1175, 0.12]
	],
	# A short pocket of air, a low falling body and a soft second droplet.
	"blop":
	[
		["sine", 0, 46, 175, 460, 0.205, 4],
		["sine", 19, 157, 376, 82, 0.29, 6],
		["triangle", 23, 109, 490, 144, 0.088, 8],
		["noise", 12, 49, 2900, 530, 0.065],
		["sine", 101, 107, 208, 99, 0.108, 8]
	],
	"plink":
	[
		["noise", 0, 40, 19800, 6300, 0.22],
		["sine", 0, 80, 1400, 265, 0.26],
		["triangle", 10, 119, 1760, 1750, 0.135],
		["sine", 37, 113, 2349, 2341, 0.11]
	],
	# Two quick paw taps, a rising C-major figure and a high bell answer.
	"ui_unlock": [
		["triangle", 0, 108, 497, 523, 0.21, 3],
		["pulse", 0, 62, 1047, 1047, 0.078, 3],
		["triangle", 82, 124, 649, 659, 0.21, 3],
		["pulse", 82, 72, 1319, 1319, 0.078, 3],
		["triangle", 164, 176, 784, 784, 0.20, 4],
		["sine", 164, 96, 1568, 1568, 0.09, 3],
		["sine", 292, 510, 1047, 1047, 0.17, 5],
		["triangle", 292, 340, 523, 523, 0.115, 7],
		["sine", 296, 260, 2093, 2093, 0.068, 3],
		["sine", 410, 210, 1568, 1568, 0.078, 4],
		["sine", 496, 238, 2093, 2093, 0.055, 4]
	],
	# Two coils chirp in opposite directions. A separate latch marks a transfer.
	"magnet":
	[
		["triangle", 0, 167, 280, 1480, 0.22],
		["pulse", 0, 135, 570, 230, 0.105],
		["sine", 32, 164, 1540, 362, 0.168],
		["noise", 21, 91, 15700, 5000, 0.13],
		["triangle", 92, 93, 730, 297, 0.11],
	],
	"snatch":
	[
		["noise", 0, 34, 16800, 4300, 0.20],
		["sine", 0, 76, 290, 82, 0.22],
		["noise", 45, 33, 14500, 2500, 0.19],
		["pulse", 58, 78, 1175, 1175, 0.117],
		["triangle", 93, 124, 1760, 1750, 0.16],
		["sine", 108, 136, 880, 880, 0.128],
	],
	# A rising minor fifth with a tightening three-beat pulse, then a low discharge.
	"well":
	[
		["triangle", 0, 824, 80, 224, 0.184, 48],
		["sine", 25, 805, 121, 334, 0.159, 85],
		["noise", 0, 693, 800, 10200, 0.119, 110],
		["pulse", 164, 134, 208, 292, 0.079, 12],
		["pulse", 384, 110, 294, 392, 0.096, 12],
		["pulse", 532, 101, 392, 587, 0.091, 9],
		["sine", 608, 224, 587, 1175, 0.119, 14],
	],
	"burst":
	[
		["noise", 0, 184, 19900, 3180, 0.27],
		["sine", 0, 264, 228, 48, 0.27],
		["triangle", 5, 331, 374, 52, 0.215],
		["pulse", 11, 120, 588, 117, 0.099],
		["noise", 96, 231, 12300, 2300, 0.143],
		["sine", 150, 219, 92, 42, 0.11],
	],
	# Two-stage ignition. The motor catches just as the missile accelerates.
	"rocket":
	[
		["noise", 0, 47, 18300, 3800, 0.26],
		["pulse", 2, 62, 270, 66, 0.15],
		["triangle", 0, 123, 175, 42, 0.27],
		["noise", 68, 308, 2300, 16500, 0.26, 42],
		["sine", 72, 270, 90, 490, 0.14, 30],
		["triangle", 110, 231, 173, 680, 0.10, 12],
	],
	"detonate":
	[
		["noise", 0, 97, 20900, 3700, 0.32],
		["triangle", 0, 275, 211, 36, 0.32],
		["sine", 8, 363, 103, 39, 0.23],
		["noise", 29, 439, 13800, 800, 0.24],
		["noise", 139, 128, 7500, 3200, 0.115],
		["pulse", 205, 63, 135, 45, 0.09],
	],
	# A hollow rising arpeggio followed by a short reversed glissando on arrival.
	"orb":
	[
		["triangle", 0, 134, 180, 784, 0.23],
		["sine", 0, 122, 392, 392, 0.16],
		["pulse", 49, 114, 587, 587, 0.104],
		["sine", 99, 167, 988, 988, 0.17],
		["triangle", 148, 157, 1568, 1568, 0.12],
	],
	"swap":
	[
		["sine", 0, 92, 1750, 147, 0.21],
		["noise", 0, 100, 16000, 4600, 0.172],
		["pulse", 49, 74, 988, 392, 0.112],
		["triangle", 84, 191, 294, 1175, 0.217],
		["sine", 143, 166, 784, 784, 0.143],
		["sine", 165, 190, 1175, 1175, 0.126],
	],
	# Two metal clicks and a descending pulse, after the last shot's attack.
	"empty":
	[
		["noise", 112, 22, 18500, 6400, 0.26],
		["pulse", 115, 52, 940, 780, 0.14],
		["noise", 183, 26, 13200, 2100, 0.22],
		["pulse", 186, 95, 445, 278, 0.17],
		["triangle", 188, 87, 870, 540, 0.11],
	],
	"dry":
	[
		["noise", 0, 18, 12300, 3800, 0.23],
		["pulse", 2, 45, 445, 278, 0.16],
		["triangle", 6, 53, 828, 488, 0.11],
	],
	# Blaster. A short pulse leaves space between volleys.
	"fire0":
	[
		["noise", 0, 20, 18000, 5400, 0.14],
		["pulse", 0, 90, 1160, 130, 0.17],
		["sine", 1, 107, 430, 67, 0.18],
		["pulse", 36, 90, 1160, 130, 0.042],
	],
	# Bow. Detuned string pair and a delayed air rush.
	"fire1":
	[
		["noise", 0, 24, 14000, 8000, 0.21],
		["triangle", 2, 231, 357, 307, 0.16],
		["triangle", 2, 218, 362, 313, 0.09],
		["pulse", 2, 85, 1070, 917, 0.06],
		["noise", 16, 120, 4200, 15500, 0.097, 21],
	],
	# Bomb. Pin, tube and launch whistle.
	"fire2":
	[
		["sine", 0, 48, 2210, 1990, 0.1],
		["noise", 5, 85, 7500, 850, 0.21],
		["triangle", 10, 151, 221, 78, 0.25],
		["sine", 31, 214, 515, 1180, 0.125, 31],
	],
	# Scatter. Wide noisy report, then the action clicks shut.
	"fire3":
	[
		["noise", 0, 178, 18400, 1680, 0.31],
		["sine", 1, 130, 238, 62, 0.225],
		["pulse", 2, 74, 160, 53, 0.1],
		["noise", 135, 49, 10400, 3450, 0.145],
		["triangle", 158, 53, 687, 298, 0.087],
	],
	# Double. Two close attacks share a lower detuned tail.
	"fire4":
	[
		["noise", 0, 93, 20400, 3100, 0.27],
		["triangle", 0, 106, 259, 69, 0.235],
		["noise", 31, 191, 17600, 750, 0.3],
		["sine", 31, 243, 145, 44, 0.25],
		["pulse", 34, 148, 112, 58, 0.105],
	],
	# Ricochet. Rising chirp contrasts with the downward bank sound.
	"fire5":
	[
		["pulse", 0, 119, 207, 1350, 0.155],
		["triangle", 19, 122, 414, 2700, 0.096],
		["noise", 0, 27, 12000, 5000, 0.19],
		["sine", 0, 86, 190, 84, 0.165],
	],
	# Katana. Air parts first, then the steel rings.
	"slash":
	[
		["noise", 0, 102, 2800, 20800, 0.235, 21],
		["triangle", 8, 84, 2250, 388, 0.12, 12],
		["sine", 30, 250, 1400, 1393, 0.105],
		["sine", 30, 167, 2297, 2271, 0.07],
		["sine", 30, 86, 3730, 3640, 0.048],
	],
	# Bat. Keep the low whoosh separate from the contact cue.
	"swing":
	[
		["noise", 0, 154, 2800, 760, 0.224, 51],
		["triangle", 3, 145, 351, 78, 0.15, 41],
		["sine", 27, 148, 228, 90, 0.11, 22],
	],
	# Sticky. The second bubble peels away from the first.
	"fire8":
	[
		["noise", 0, 77, 7200, 1980, 0.14],
		["triangle", 0, 136, 155, 777, 0.237],
		["sine", 74, 101, 314, 1320, 0.16],
		["pulse", 76, 80, 457, 1862, 0.063],
		["sine", 139, 66, 1040, 478, 0.08],
	],
	# Grapple. Rising cable under a slowing ratchet.
	"hook":
	[
		["triangle", 0, 179, 226, 1510, 0.19, 12],
		["noise", 0, 47, 15000, 4100, 0.21],
		["pulse", 14, 29, 920, 570, 0.132],
		["pulse", 45, 28, 890, 470, 0.121],
		["pulse", 85, 32, 805, 374, 0.117],
		["noise", 137, 77, 9600, 1600, 0.17],
		["sine", 137, 119, 590, 202, 0.156],
	],
	# Boomerang. Three pulses spin up to a bright, upward whistle.
	"blade":
	[
		["noise", 0, 40, 18800, 7300, 0.21],
		["triangle", 0, 84, 280, 100, 0.19],
		["sine", 3, 121, 659, 1319, 0.128, 12],
		["noise", 35, 54, 2700, 15000, 0.143, 17],
		["pulse", 51, 53, 660, 887, 0.102, 5],
		["noise", 94, 44, 4200, 17900, 0.104, 13],
		["triangle", 106, 81, 880, 1320, 0.143, 8],
		["noise", 143, 56, 6100, 18700, 0.082, 11],
	],
	# Turn. Two falling notes announce danger even off camera.
	"return":
	[
		["noise", 0, 34, 17800, 9400, 0.11],
		["pulse", 0, 85, 1568, 1568, 0.13],
		["sine", 0, 98, 784, 784, 0.108],
		["triangle", 65, 139, 1175, 895, 0.17],
		["sine", 65, 156, 588, 449, 0.14],
		["noise", 89, 84, 14600, 2400, 0.12, 12],
	],
	# Lid. Air and an uneven, hollow clatter as the rim wobbles away.
	"lid":
	[
		["noise", 0, 128, 3700, 13200, 0.206, 19],
		["triangle", 0, 102, 480, 131, 0.18],
		["sine", 9, 87, 984, 810, 0.118],
		["pulse", 54, 44, 493, 336, 0.124],
		["sine", 53, 83, 926, 711, 0.09],
		["noise", 96, 78, 9800, 2200, 0.114, 18],
		["sine", 113, 95, 690, 390, 0.092],
	],
	# Block. A hard attack followed by the lid's inharmonic metallic ring.
	"block":
	[
		["noise", 0, 34, 20400, 6100, 0.249],
		["sine", 0, 76, 254, 111, 0.19],
		["triangle", 0, 113, 2085, 2074, 0.102],
		["sine", 2, 175, 1267, 1262, 0.107],
		["sine", 4, 264, 675, 664, 0.114],
		["sine", 4, 239, 654, 647, 0.076],
		["noise", 35, 44, 14800, 7300, 0.109],
	],
	# Two short pickup notes and a longer octave on the downbeat.
	"round":
	[
		["pulse", 0, 132, 523, 523, 0.115],
		["triangle", 0, 139, 262, 262, 0.139],
		["pulse", 101, 135, 784, 784, 0.115],
		["triangle", 101, 144, 392, 392, 0.139],
		["pulse", 202, 337, 1047, 1047, 0.108],
		["triangle", 202, 348, 523, 523, 0.133],
		["sine", 202, 205, 179, 66, 0.169],
		["noise", 202, 95, 18800, 7400, 0.089],
	],
	"catch":
	[
		["triangle", 0, 69, 301, 110, 0.179],
		["noise", 0, 41, 9900, 1470, 0.134],
		["pulse", 6, 95, 880, 880, 0.098],
		["pulse", 63, 135, 1319, 1319, 0.09],
		["sine", 63, 149, 2638, 2638, 0.066],
	],
	"bank":
	[
		["noise", 0, 22, 18500, 4200, 0.125],
		["sine", 0, 104, 2217, 814, 0.151],
		["triangle", 3, 88, 3520, 1320, 0.099],
	],
	"ko":
	[
		["noise", 0, 101, 19800, 2400, 0.254],
		["sine", 0, 149, 274, 59, 0.241],
		["pulse", 20, 119, 784, 725, 0.125],
		["pulse", 96, 123, 622, 580, 0.121],
		["pulse", 172, 212, 392, 113, 0.113],
		["triangle", 172, 247, 196, 56, 0.134],
	],
	"boom":
	[
		["noise", 0, 232, 21780, 2340, 0.289],
		["sine", 0, 258, 186, 36, 0.212],
		["noise", 37, 473, 3380, 447, 0.235],
		["triangle", 51, 383, 108, 38, 0.155],
		["noise", 117, 296, 8900, 1110, 0.118],
	],
	"bonk":
	[
		["noise", 0, 41, 11300, 2250, 0.265],
		["sine", 0, 157, 418, 265, 0.186],
		["sine", 1, 90, 850, 611, 0.134],
		["triangle", 2, 151, 210, 74, 0.138],
	],
	# Flyby. A thin whistle crosses the head before its wider wake arrives.
	"flyby":
	[
		["noise", 0, 98, 16700, 3800, 0.125, 22],
		["sine", 3, 92, 2500, 580, 0.102, 14],
		["triangle", 15, 99, 1210, 208, 0.064, 9],
		["noise", 23, 100, 4400, 1270, 0.088, 12],
	],
	# Fuse ticks. Both use the same snap. The final warning jumps an octave.
	"fuse":
	[
		["noise", 0, 30, 18700, 3700, 0.137],
		["triangle", 1, 58, 822, 757, 0.142],
		["sine", 1, 36, 1591, 1520, 0.055],
	],
	"urgent":
	[
		["noise", 0, 24, 18700, 3700, 0.137],
		["triangle", 1, 48, 1644, 1514, 0.158],
		["pulse", 2, 39, 822, 757, 0.089],
	],
	# Menu controls. The cursor is short enough for fast scrolling.
	"ui_move":
	[
		["triangle", 0, 39, 590, 790, 0.144],
		["sine", 0, 23, 1180, 1579, 0.041],
		["noise", 0, 14, 12200, 4600, 0.065],
	],
	"ui_pick":
	[
		["triangle", 0, 74, 784, 784, 0.154],
		["sine", 0, 62, 392, 392, 0.094],
		["triangle", 49, 108, 1047, 1047, 0.156],
		["pulse", 49, 87, 523, 523, 0.07],
	],
	"ui_back":
	[
		["triangle", 0, 65, 659, 659, 0.147],
		["sine", 0, 53, 330, 330, 0.096],
		["triangle", 46, 99, 392, 345, 0.153],
		["pulse", 46, 67, 196, 173, 0.064],
	],
}
