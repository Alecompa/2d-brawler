extends RefCounted

const ID = "one_arrow_3"
const TITLE = "One Arrow"
const OBJECTIVE = "Scale both steps. Thread seven rings."
const ARENA = preload("res://assets/maps/arenas.gd").SHRINE
const REVISION = 1
const SEED = 9151
const HZ = 120
const LIMIT = 18 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [306, 522, 900]
const SPAWN = Vector2(18, 148)
# Shrine art anchors its lintel, feet and tie to floors 4, 6 and 7.
const DECKS = [
	[0, 148, 40], [285, 114, 320], [0, 67, 25], [284, 59, 320],
	[117, 34, 222], [63, 80, 90], [96, 153, 320], [131, 57, 210], [39, 114, 62]
]
const X = [113, 140, 167, 194, 221, 248, 275]
const RADIUS = 6.5
const SPLITS = ["I", "II", "III", "IV", "V", "VI", "VII"]
const CUES = ["arrow_low", "sprint_2", "arrow_mid", "sprint_4", "arrow_low", "arrow_mid", "arrow_high"]
const MID = [63, 66, 72, 79, 88, 100, 113]


# Stagger the windows by the bow's flight time from the perch. The early
# window is above the ledge, while the later one takes a standing shot.
static func center(i, tick):
	var phase = TAU * (tick - (205 + 14 * i)) / 324.0
	var swing = 10 if i % 2 == 0 else -12
	return Vector2(X[i], MID[i] - 14 * cos(phase) + swing * sin(phase))


static func valid():
	return SPAWN.y == DECKS[0][1] and X[0] > DECKS[5][2] and X.back() < 320
