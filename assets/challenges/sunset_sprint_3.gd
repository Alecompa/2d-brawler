extends RefCounted

const ID = "sunset_sprint_3"
const REVISION = 1
const SEED = 9331
const ARENA = 0
const TITLE = "Sunset Sprint"
const OBJECTIVE = "Cross nine gates. Drop left, then fly right!"
const HZ = 120
const LIMIT = 60 * HZ
const TARGETS = [1080, 1560, 2280]
const MEDALS = ["Gold", "Silver", "Bronze"]
const SPAWN = Vector2(26, 126.5)
const GATES = [
	Vector2(66, 91.5), Vector2(177, 60.5), Vector2(264, 126.5),
	Vector2(144, 121.75), Vector2(48, 126.5), Vector2(294, 91.5),
	Vector2(240, 55.5), Vector2(52, 55.5), Vector2(115, 91.5)
]
const BELL = Vector2(278, 42)
const GATE_SIZE = Vector2(18, 24)
const BELL_SIZE = Vector2(18, 18)
const SPLITS = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "Bell"]
const CUES = ["sprint_1", "sprint_2", "sprint_3", "sprint_4", "sprint_5", "arrow_mid", "arrow_high", "sprint_4", "sprint_5", "sprint_bell"]


static func sensors():
	var result = []
	for gate in GATES:
		result.append(Rect2(gate - Vector2(GATE_SIZE.x / 2, GATE_SIZE.y), GATE_SIZE))
	result.append(Rect2(BELL - BELL_SIZE / 2, BELL_SIZE))
	return result


static func valid():
	var triggers = sensors()
	for i in triggers.size():
		if not Rect2(0, 0, 320, 180).encloses(triggers[i]):
			return false
		for j in i:
			if triggers[i].intersects(triggers[j]):
				return false
	return true
