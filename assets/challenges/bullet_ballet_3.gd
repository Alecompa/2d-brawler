extends RefCounted

const ID = "bullet_ballet_3"
const TITLE = "Bullet Ballet"
const OBJECTIVE = "Seven bars. Survive 20, 24 or 28 s."
const ARENA = preload("res://assets/maps/arenas.gd").CONCERT
const REVISION = 1
const SEED = 9152
const HZ = 120
const LIMIT = 28 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [LIMIT, 24 * HZ, 20 * HZ]
const SPAWN = Vector2(160, 140)
const DECKS = [[0, 140, 320]]
const SPLITS = ["Open", "Beat", "Rush", "Solo", "Turn", "Rise", "Coda"]
const CUES = ["ballet_turn", "ballet_turn", "ballet_turn", "ballet_turn", "ballet_medal", "ballet_medal", "ballet_gold"]
const BAR = 4 * HZ
const WARNING = 80
const SWEEP = 32
# The pairs of low notes cross from opposite ends. There is a beat to
# reposition after each jump before the next downstroke reaches the floor.
const WAVES = [
	[120, 80], [240, 0], [360, 168],
	[480, 252], [600, 0], [720, 165], [840, 74],
	[960, 0], [1080, 165], [1200, 250], [1320, 164],
	[1440, 0], [1560, 78], [1680, 174], [1800, 260],
	[1920, 0], [2040, 164], [2160, 70], [2280, 0],
	[2400, 68], [2520, 156], [2640, 250], [2760, 0],
	[2880, 156], [3000, 66], [3120, 154], [3240, 0]
]


static func wave(tick):
	for i in WAVES.size():
		var age = tick - WAVES[i][0]
		if age >= -WARNING and age < SWEEP:
			return i
	return -1


static func gap(i):
	return 34 - 3 * floori(float(WAVES[i][0]) / BAR)


static func lanes(i, age):
	var x = WAVES[i][1]
	var t = clampf(float(age) / (SWEEP - 1), 0, 1)
	if x == 0:
		var left = roundi(338 * t) - 18
		return [Rect2(left, 124, 18, 18), Rect2(302 - left, 124, 18, 18)]
	var y = roundi(143 * t)
	var half = gap(i)
	return [Rect2(0, y, x - half, 12), Rect2(x + half, y, 320 - x - half, 12)]


static func valid():
	return DECKS[0][1] == SPAWN.y and WAVES.back()[0] + SWEEP < LIMIT
