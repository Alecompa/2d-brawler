extends RefCounted

const ID = "delivery_cat_3"
const REVISION = 1
const SEED = 9333
const ARENA = preload("res://assets/maps/arenas.gd").FREIGHT
const TITLE = "Delivery Cat"
const OBJECTIVE = "Scan right, then left. Deliver on the roof!"
const HZ = 120
const LIMIT = 9 * HZ
const TARGETS = [720, 930, 1050]
const MEDALS = ["Gold", "Silver", "Bronze"]
const SPAWN = Vector2(56, 123)
const PACKAGE = Vector2(23, 80)
const SCAN = Vector2(292, 110)
const SECOND = Vector2(50, 55)
const CHUTE = Vector2(248, 64)
const BELT = 6
const BELT_SPEED = 52.0
const RECOVERY = 90
const DECKS = [
	[0, 80, 60], [188, 86, 234], [216, 111, 252], [22, 55, 74],
	[0, 123, 80], [272, 110, 320], [0, 144, 320],
	[102, 63, 154], [224, 64, 272]
]
const SPLITS = ["Box", "East", "West", "Post"]
const CUES = ["courier_box", "lava_switch", "lava_switch", "courier_post"]


static func sensors():
	return [
		Rect2(PACKAGE - Vector2(7, 13), Vector2(14, 13)),
		Rect2(SCAN - Vector2(9, 20), Vector2(18, 20)),
		Rect2(SECOND - Vector2(9, 20), Vector2(18, 20)),
		Rect2(CHUTE - Vector2(9, 20), Vector2(18, 20))
	]


static func valid():
	return SPAWN.y == DECKS[4][1] and SECOND.y == DECKS[3][1] and CHUTE.y == DECKS[8][1] and PACKAGE.y == DECKS[0][1]
