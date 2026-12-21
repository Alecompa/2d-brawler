extends RefCounted

const ID = "one_arrow"
const TITLE = "One Arrow"
const OBJECTIVE = "Fire through all 3 rings. Mint means lined up."
const ARENA = preload("res://assets/maps/arenas.gd").SHRINE
const REVISION = 1
const SEED = 9041
const HZ = 120
const LIMIT = 15 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [180, 360, 720]
const SPAWN = Vector2(40, 85)
# The shrine draws the roof, footing and crossbeam from slots 4, 6 and 7.
const DECKS = [
	[0, 85, 78], [280, 110, 320], [0, 124, 54], [277, 59, 320],
	[114, 40, 216], [245, 139, 280], [0, 153, 320], [128, 61, 202]
]
const X = [106, 172, 238]
const RADIUS = 8.0
const SPLITS = ["Near", "Mid", "Far"]
const CUES = ["arrow_low", "arrow_mid", "arrow_high"]


# The rings move independently. One rising window favours a jumping shot,
# the other lets the same arc pass from the starting ledge.
static func center(i, tick):
	var phase = TAU * (tick - [93, 128, 162][i]) / 300.0
	return Vector2(X[i], [72, 89, 117][i] - 14 * cos(phase) + [9, -10, 12][i] * sin(phase))


static func valid():
	return SPAWN.y == DECKS[0][1] and X[0] > DECKS[0][2] and X[2] < 320
