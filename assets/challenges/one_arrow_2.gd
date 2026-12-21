extends RefCounted

const ID = "one_arrow_2"
const TITLE = "One Arrow"
const OBJECTIVE = "Climb to the gold perch. Thread five rings."
const ARENA = preload("res://assets/maps/arenas.gd").SHRINE
const REVISION = 1
const SEED = 9141
const HZ = 120
const LIMIT = 18 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [228, 450, 840]
const SPAWN = Vector2(18, 138)
const DECKS = [
	[0, 138, 50], [285, 114, 320], [0, 65, 36], [284, 59, 320],
	[120, 40, 228], [54, 96, 93], [0, 153, 320], [137, 61, 211]
]
const X = [113, 152, 191, 230, 269]
const RADIUS = 7.0
const SPLITS = ["I", "II", "III", "IV", "V"]
const CUES = ["arrow_low", "sprint_2", "arrow_mid", "sprint_4", "arrow_high"]
const MID = [79, 85, 95, 109, 127]


# Stagger the windows by the bow's flight time from the perch. The early
# window is above the ledge, while the later one takes a standing shot.
static func center(i, tick):
	var phase = TAU * (tick - (127 + 20 * i)) / 360.0
	var swing = 10 if i % 2 == 0 else -12
	return Vector2(X[i], MID[i] - 14 * cos(phase) + swing * sin(phase))


static func valid():
	return SPAWN.y == DECKS[0][1] and X[0] > DECKS[5][2] and X.back() < 320
