extends RefCounted

# Keep the original spawn indices and permanent crown. New routes have no sockets.
const RAIN = [
	[60, 506, 320], [960, 506, 1220], [60, 366, 492], [788, 366, 1220],
	[320, 506, 960], [532, 242, 748], [0, 622, 1280], [60, 222, 320], [960, 222, 1220]
]
const SNOW = [
	[32, 484, 300], [980, 484, 1248], [232, 344, 448], [832, 344, 1048],
	[288, 224, 992], [300, 484, 980], [0, 624, 1280], [568, 344, 712]
]
const ERUPTION = [
	[100, 440, 348], [932, 440, 1180], [348, 308, 544], [736, 308, 932],
	[0, 264, 180], [1100, 264, 1280], [548, 212, 732], [0, 588, 388],
	[892, 588, 1280], [412, 544, 868]
]
const DARK = [
	[36, 524, 260], [1020, 524, 1244], [344, 392, 552], [728, 392, 936],
	[60, 260, 280], [1000, 260, 1220], [532, 232, 748], [220, 620, 560],
	[720, 620, 1060], [260, 524, 640], [640, 524, 1020]
]
const BRIDGE = 5
const RAFT = 9
# The left and right bridge sections share one orbital pass.
const LANES = [9, 10]
const ORBIT_PERIOD = 9.0
const IMPACTS = [3.0, 4.25]
const WARNING = 1.55
const FLIGHT = 1.05
const ROCK_RADIUS = 42.0
# Spillways at the two inside balcony lips, down to the shared crossing.
const FALLS = [
	Rect2(RAIN[2][2], RAIN[2][1], 68, RAIN[4][1] - RAIN[2][1]),
	Rect2(RAIN[3][0] - 68, RAIN[3][1], 68, RAIN[4][1] - RAIN[3][1])
]
const WET_SPEED = 0.45
const PERIOD = 6.0
