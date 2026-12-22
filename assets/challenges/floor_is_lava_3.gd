extends RefCounted

const ID = "floor_is_lava_3"
const REVISION = 1
const SEED = 9332
const ARENA = preload("res://assets/maps/arenas.gd").CALDERA
const TITLE = "Floor Is Lava"
const OBJECTIVE = "Flip three switches. Return to the left exit."
const HZ = 120
const LIMIT = 60 * HZ
const TARGETS = [900, 1380, 2040]
const MEDALS = ["Gold", "Silver", "Bronze"]
const SPAWN = Vector2(43, 126)
const LAVA = 144
const SWITCH = Vector2(291, 111)
const SECOND = Vector2(30, 67)
const THIRD = Vector2(290, 60)
const EXIT = Vector2(17, 126)
const DECKS = [
	[0, 126, 53], [75, 125, 108], [134, 108, 173], [206, 85, 239],
	[267, 111, 320], [197, 73, 244], [87, 67, 117], [0, 67, 50],
	[141, 54, 174], [267, 60, 320]
]
const LIFTS = [1, 3, 8]
const SPLITS = ["Out", "One", "Back", "Two", "Top", "Three", "Home", "Exit"]
const CUES = ["sprint_1", "lava_switch", "sprint_3", "lava_switch", "sprint_5", "lava_switch", "arrow_high", "sprint_bell"]


static func height(index, tick):
	if index == 8:
		return 65 - 11 * cos(TAU * (tick % 156) / 156.0)
	var wave = cos(TAU * (tick % 204) / 204.0)
	return 105 + (20 * wave if index == 1 else -20 * wave)


static func sensors():
	return [
		Rect2(142, -60, 1, 204), Rect2(SWITCH - Vector2(8, 20), Vector2(16, 20)),
		Rect2(158, -60, 1, 204), Rect2(SECOND - Vector2(8, 20), Vector2(16, 20)),
		Rect2(148, -60, 1, 204), Rect2(THIRD - Vector2(8, 20), Vector2(16, 20)),
		Rect2(155, -60, 1, 204), Rect2(EXIT - Vector2(10, 23), Vector2(20, 23))
	]


static func valid():
	return SPAWN.y == DECKS[0][1] and EXIT.y == SPAWN.y and THIRD.y == DECKS.back()[1] and SWITCH.y < LAVA
