extends RefCounted

const ID = "floor_is_lava"
const REVISION = 1
const SEED = 9032
const ARENA = preload("res://assets/maps/arenas.gd").CALDERA
const TITLE = "Floor Is Lava"
const OBJECTIVE = "Hit the switch, then climb back to the exit."
const HZ = 120
const LIMIT = 60 * HZ
const TARGETS = [480, 720, 1200]
const MEDALS = ["Gold", "Silver", "Bronze"]
const SPAWN = Vector2(26, 126)
const LAVA = 144
const SWITCH = Vector2(291, 98)
const EXIT = Vector2(27, 60)
# Left edge, height, right edge in art pixels.
const DECKS = [
	[0, 126, 53], [75, 125, 108], [134, 98, 181], [206, 85, 239],
	[262, 98, 320], [192, 62, 233], [95, 60, 137], [0, 60, 55]
]
const LIFTS = [1, 3]
const SPLITS = ["Out", "Flip", "Back", "Exit"]
const CUES = ["sprint_1", "lava_switch", "sprint_4", "sprint_bell"]


static func height(index, tick):
	var wave = cos(TAU * (tick % 300) / 300.0)
	return 105 + (20 * wave if index == 1 else -20 * wave)


static func sensors():
	return [
		Rect2(142, -60, 1, 204), Rect2(SWITCH - Vector2(8, 20), Vector2(16, 20)),
		Rect2(158, -60, 1, 204), Rect2(EXIT - Vector2(10, 23), Vector2(20, 23))
	]


static func valid():
	return SPAWN.y == DECKS[0][1] and EXIT.y == DECKS.back()[1] and SWITCH.y < LAVA
