extends RefCounted

const ID = "bullet_ballet"
const TITLE = "Bullet Ballet"
const OBJECTIVE = "Dodge the pink lanes. Survive 8, 12 or 16 s."
const ARENA = preload("res://assets/maps/arenas.gd").CONCERT
const REVISION = 1
const SEED = 9042
const HZ = 120
const LIMIT = 16 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [LIMIT, 12 * HZ, 8 * HZ]
const SPAWN = Vector2(160, 140)
const DECKS = [[0, 140, 320]]
const SPLITS = ["Open", "Beat", "Rush", "Solo"]
const CUES = ["ballet_turn", "ballet_medal", "ballet_medal", "ballet_gold"]
const BAR = 4 * HZ
const WARNING = 84
const SWEEP = 32
# Impact starts on the beat. Zero sweeps the floor. Otherwise leave a
# gap centred at the given x, narrowing with each four-second phrase.
const WAVES = [
	[120, 0], [300, 90], [420, 0],
	[540, 175], [720, 245], [840, 0],
	[960, 155], [1080, 65], [1200, 0], [1320, 154],
	[1440, 246], [1560, 0], [1680, 156], [1800, 65]
]


static func wave(tick):
	for i in WAVES.size():
		var age = tick - WAVES[i][0]
		if age >= -WARNING and age < SWEEP:
			return i
	return -1


static func gap(i):
	return 44 - 5 * floori(float(WAVES[i][0]) / BAR)


# Collision and drawing use the same rectangles, including the leading edge.
static func lanes(i, age):
	var x = WAVES[i][1]
	var t = clampf(float(age) / (SWEEP - 1), 0, 1)
	if x == 0:
		var left = roundi(338 * (t if i % 2 == 0 else 1 - t)) - 18
		return [Rect2(left, 124, 18, 18)]
	var y = roundi(143 * t)
	var half = gap(i)
	return [Rect2(0, y, x - half, 12), Rect2(x + half, y, 320 - x - half, 12)]


static func valid():
	return DECKS[0][1] == SPAWN.y and WAVES.back()[0] + SWEEP < LIMIT
