extends RefCounted

# City stages use the first seven skyline themes. Claw Lab stays last.
const Train = preload("res://assets/maps/train.gd")
const Concert = preload("res://assets/maps/concert.gd")
const Districts = preload("res://assets/maps/districts.gd")
const Variants = preload("res://assets/maps/variants.gd")
const NAMES = [
	"Sunset Relay",
	"Split Summit",
	"High Voltage",
	"Switchyard",
	"Twin Peaks",
	"Sky Market",
	"Neon Canyon",
	"Petal Pass",
	"Cinder Pit",
	"Orbit Nine",
	"Midnight Express",
	"Neon Concert",
	"Skyhook Construction",
	"Frozen Harbour",
	"Storm Tower",
	"Flood District",
	"Rain Relay",
	"Snow Pass",
	"Eruption Pit",
	"Dark Orbit",
	"Lucky Freight",
	"Claw Lab"
]
const MEDIUM = 5
const LARGE = 6
const SHRINE = 7
const CALDERA = 8
const ORBIT = 9
const TRAIN = 10
const CONCERT = 11
const SKYHOOK = 12
const HARBOUR = 13
const STORM = 14
const FLOOD = 15
const RAIN = 16
const SNOW = 17
const ERUPTION = 18
const DARK = 19
const FREIGHT = 20
const TRAINING = FREIGHT + 1
const ORIGINAL = {RAIN: 0, SNOW: SHRINE, ERUPTION: CALDERA, DARK: ORBIT}
# Fixed dispensers only. Carried gear and glitch kits have their own rules.
const POOLS = {SHRINE: [1, 6], CALDERA: [2, 8], ORBIT: [5, 9]}
const THEMES = {SHRINE: "BOW / KATANA", CALDERA: "BOMB / STICKY", ORBIT: "RICOCHET / GRAPPLE"}
# Simulation coordinates have four units per sprite pixel.
const STANDARD = Vector2(1280, 720)
const SIZES = [
	STANDARD, STANDARD, STANDARD, STANDARD, STANDARD,
	Vector2(1920, 1080), Vector2(2560, 1440),
	STANDARD, STANDARD, STANDARD, Train.SIZE, STANDARD,
	STANDARD, STANDARD, STANDARD, STANDARD,
	STANDARD, STANDARD, STANDARD, STANDARD,
	STANDARD, # Lucky Freight
	STANDARD # Claw Lab
]

# One-way ledges [left, height, right]. The first four also host fighters.
const MAPS = [
	[
		[60, 506, 320],
		[960, 506, 1220],
		[60, 366, 492],
		[788, 366, 1220],
		[515, 487, 765],
		[532, 242, 748],
		[0, 622, 1280],
		[60, 222, 320],
		[960, 222, 1220]
	],
	[
		[24, 425, 256],
		[1024, 425, 1256],
		[340, 536, 536],
		[744, 536, 940],
		[200, 282, 448],
		[832, 282, 1080],
		[520, 397, 760],
		[0, 622, 584],
		[696, 622, 1280]
	],
	[
		[86, 552, 370],
		[910, 552, 1194],
		[80, 276, 352],
		[928, 276, 1200],
		[302, 415, 538],
		[742, 415, 978],
		[512, 286, 768],
		[392, 620, 888]
	],
	[
		[0, 480, 236],
		[1044, 480, 1280],
		[356, 310, 568],
		[712, 310, 924],
		[280, 580, 518],
		[762, 580, 1000],
		[520, 448, 760],
		[0, 210, 208],
		[1072, 210, 1280],
		[0, 620, 228],
		[1052, 620, 1280]
	],
	[
		[32, 544, 250],
		[1030, 544, 1248],
		[312, 272, 524],
		[756, 272, 968],
		[150, 406, 390],
		[890, 406, 1130],
		[512, 444, 768],
		[250, 620, 1030]
	],
	# Sky Market: alternating stalls above a continuous lower street.
	[
		[96, 768, 400],
		[1520, 768, 1824],
		[452, 476, 728],
		[1192, 476, 1468],
		[0, 464, 288],
		[1632, 464, 1920],
		[268, 616, 544],
		[1376, 616, 1652],
		[784, 624, 1136],
		[596, 784, 844],
		[1076, 784, 1324],
		[812, 328, 1108],
		[0, 928, 1920]
	],
	# Neon Canyon: two climbable towers, a central crossing and a split base.
	[
		[232, 940, 560],
		[2000, 940, 2328],
		[640, 628, 920],
		[1640, 628, 1920],
		[0, 1088, 328],
		[2232, 1088, 2560],
		[560, 1088, 940],
		[1620, 1088, 2000],
		[0, 1240, 1136],
		[1424, 1240, 2560],
		[1064, 1072, 1496],
		[840, 920, 1136],
		[1424, 920, 1720],
		[1132, 772, 1428],
		[452, 784, 756],
		[1804, 784, 2108],
		[0, 784, 232],
		[2328, 784, 2560],
		[188, 632, 476],
		[2084, 632, 2372],
		[364, 480, 688],
		[1872, 480, 2196],
		[948, 488, 1228],
		[1332, 488, 1612],
		[1172, 628, 1388]
	],
	# Petal Pass. Two low approaches flank the ridge above a long duelling lane.
	[
		[32, 484, 300],
		[980, 484, 1248],
		[232, 344, 448],
		[832, 344, 1048],
		[288, 224, 992],
		[460, 480, 820],
		[0, 624, 1280],
		[448, 344, 832]
	],
	# Cinder Pit. Lob into a low central bowl or climb the outside steps.
	[
		[100, 440, 348],
		[932, 440, 1180],
		[348, 308, 544],
		[736, 308, 932],
		[0, 264, 180],
		[1100, 264, 1280],
		[408, 540, 872],
		[0, 588, 280],
		[1000, 588, 1280]
	],
	# Orbit Nine. Two rings of isolated docking pads around a central gap.
	[
		[36, 524, 260],
		[1020, 524, 1244],
		[344, 392, 552],
		[728, 392, 936],
		[60, 260, 280],
		[1000, 260, 1220],
		[532, 232, 748],
		[288, 620, 560],
		[720, 620, 992]
	],
	Train.MAP,
	Concert.MAP,
	Districts.MAPS[0], Districts.MAPS[1], Districts.MAPS[2], Districts.MAPS[3],
	Variants.RAIN, Variants.SNOW, Variants.ERUPTION, Variants.DARK,
	# Lucky Freight. The two central loading bays can be reached from either side.
	[
		[48, 492, 344], [936, 492, 1232],
		[240, 324, 500], [780, 324, 1040],
		[516, 212, 764], [464, 460, 816],
		[0, 620, 1280], [0, 200, 156], [1124, 200, 1280]
	],
	# Claw Lab: a sprint lane, a central gap and staggered wall exits.
	[
		[40, 492, 300],
		[980, 492, 1240],
		[280, 348, 488],
		[792, 348, 1000],
		[0, 212, 176],
		[1104, 212, 1280],
		[540, 216, 740],
		[0, 632, 1280]
	]
]

# Four spawn weapons plus the following extra ledges per arena.
# The first extra ledge is the gold station. Preserve the full Claw Lab rack.
const EXTRA = [[5], [6], [6], [6, 7, 8], [6], [8, 9, 10], [13, 11, 12, 24], [4, 7], [6], [6], Train.EXTRA, Concert.EXTRA,
	Districts.EXTRA[0], Districts.EXTRA[1], Districts.EXTRA[2], Districts.EXTRA[3],
	[5], [4], [6], [6], [4, 5]
]
const PRIZES = [[4, 6], [5, 4], [8, 5], [4, 8], [6, 3], [3, 4], [9, 5], [6], [8], [5], Train.PRIZES, Concert.PRIZES,
	Districts.PRIZES[0], Districts.PRIZES[1], Districts.PRIZES[2], Districts.PRIZES[3],
	[4, 6], [6], [8], [5], [4, 3]
]
# Duel rules. Each arena keeps its own weapons and fixed places for them, given
# as a ledge and the distance from its middle. Pairs mirror each other. Every
# place is about three bodies or more away from all four starts.
const OWN = [
	[0, 7, 3, 1], [1, 0, 6, 2], [5, 4, 0, 7], [3, 0, 2, 8], [1, 9, 0, 6],
	[0, 3, 7, 9], [1, 9, 5, 0], [1, 6], [2, 8], [5, 9],
	[0, 7, 4, 3], [0, 4, 7, 3], [9, 2, 0, 7], [1, 8, 3, 7], [4, 6, 0, 2],
	[5, 3, 1, 7], [0, 1, 6, 8], [1, 6, 3], [2, 8, 4], [5, 9, 0], [0, 3, 7, 2]
]
const FAR = [
	[[6, -240], [6, 240], [7, -60], [8, 60]],
	[[4, 0], [5, 0], [7, -112], [8, 112]],
	[[4, 0], [5, 0], [7, -150], [7, 150]],
	[[4, 0], [5, 0], [7, 0], [8, 0]],
	[[4, 0], [5, 0], [7, -150], [7, 150]],
	[[4, 0], [5, 0], [9, 0], [10, 0], [12, -480], [12, 480]],
	[[6, 0], [7, 0], [11, 0], [12, 0], [20, 0], [21, 0], [24, 0]],
	[[6, -260], [6, 260], [5, 0], [7, 112]],
	[[4, 0], [5, 0], [7, -60], [8, 60]],
	[[4, 0], [5, 0], [7, 0], [8, 0]],
	[[6, 0], [7, 0], [5, -150], [5, 150]],
	[[5, -60], [6, 60], [9, -260], [9, 260]],
	[[7, 0], [8, 0], [6, -90], [6, 90]],
	[[5, 0], [7, 0], [8, -480], [8, 480]],
	[[8, 0], [9, 0], [6, 130], [7, -130]],
	[[5, 0], [7, 0], [6, 0]],
	[[6, -240], [6, 240], [7, -60], [8, 60], [4, 0]],
	[[6, -260], [6, 260], [7, 0]],
	[[4, 0], [5, 0], [7, -110], [8, 110]],
	[[4, 0], [5, 0], [7, 0], [8, 0]],
	[[7, 0], [8, 0], [6, -260], [6, 260]]
]
const REFILL = 8.0
const GOLD_REFILL = 12.0

# Insulated wood. Other ledges conduct only on the surface hit.
const WOOD = {SHRINE: [2, 3, 4, 7], MEDIUM: [6, 7, 9, 10]}
