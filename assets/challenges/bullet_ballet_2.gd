extends RefCounted

const ID = "bullet_ballet_2"
const TITLE = "Bullet Ballet"
const OBJECTIVE = "Jump twin sweeps. Survive 12, 16 or 20 s."
const ARENA = preload("res://assets/maps/arenas.gd").CONCERT
const REVISION = 1
const SEED = 9142
const HZ = 120
const LIMIT = 20 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [LIMIT, 16 * HZ, 12 * HZ]
const SPAWN = Vector2(160, 140)
const DECKS = [[0, 140, 320]]
const SPLITS = ["Open", "Beat", "Rush", "Solo", "Coda"]
const CUES = ["ballet_turn", "ballet_turn", "ballet_medal", "ballet_medal", "ballet_gold"]
const BAR = 4 * HZ
const WARNING = 80
const SWEEP = 32
# The pairs of low notes cross from opposite ends. There is a beat to
# reposition after each jump before the next downstroke reaches the floor.
const WAVES = [
	[120, 240], [240, 0], [360, 152],
	[480, 68], [600, 0], [720, 155], [840, 246],
	[960, 0], [1080, 155], [1200, 70], [1320, 156],
	[1440, 0], [1560, 242], [1680, 146], [1800, 60],
	[1920, 0], [2040, 156], [2160, 250], [2280, 0]
]


static func wave(tick):
	for i in WAVES.size():
		var age = tick - WAVES[i][0]
		if age >= -WARNING and age < SWEEP:
			return i
	return -1


static func gap(i):
	return 35 - 4 * floori(float(WAVES[i][0]) / BAR)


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
