extends RefCounted

const ID = "sunset_sprint"
const REVISION = 2
const SEED = 9031
const ARENA = 0
const TITLE = "Sunset Sprint"
const OBJECTIVE = "Cross five gates in order and ring the bell!"
const HZ = 120
const LIMIT = 60 * HZ
const TARGETS = [4 * HZ, 8 * HZ, 12 * HZ]
const MEDALS = ["Gold", "Silver", "Bronze"]
# Art pixels, feet at the sill. The bell uses its centre.
const SPAWN = Vector2(26, 126.5)
const GATES = [
	Vector2(80, 91.5), Vector2(160, 60.5),
	Vector2(260, 126.5), Vector2(160, 121.75), Vector2(295, 91.5)
]
const BELL = Vector2(261, 42)
const GATE_SIZE = Vector2(18, 24)
const BELL_SIZE = Vector2(18, 18)
const SPLITS = ["1", "2", "3", "4", "5", "Bell"]
const CUES = ["sprint_1", "sprint_2", "sprint_3", "sprint_4", "sprint_5", "sprint_bell"]


static func sensors():
	var result = []
	for gate in GATES:
		result.append(Rect2(gate - Vector2(GATE_SIZE.x / 2, GATE_SIZE.y), GATE_SIZE))
	result.append(Rect2(BELL - BELL_SIZE / 2, BELL_SIZE))
	return result


static func valid():
	var maps = preload("res://assets/maps/arenas.gd")
	var room = Rect2(Vector2.ZERO, maps.SIZES[ARENA] / 4)
	if not room.has_point(SPAWN) or CUES.size() != GATES.size() + 1:
		return false
	var last = 0
	for ticks in TARGETS:
		if ticks <= last or ticks > LIMIT:
			return false
		last = ticks
	# The array defines travel order, including both changes of direction.
	var triggers = sensors()
	for i in triggers.size():
		if not room.encloses(triggers[i]):
			return false
		for j in i:
			if triggers[i].intersects(triggers[j]):
				return false
	return true
