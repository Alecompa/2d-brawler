extends RefCounted

const ID = "delivery_cat_2"
const REVISION = 1
const SEED = 9233
const ARENA = preload("res://assets/maps/arenas.gd").FREIGHT
const TITLE = "Delivery Cat"
const OBJECTIVE = "Grab the box. Scan right. Deliver top left!"
const HZ = 120
const LIMIT = 9 * HZ
const TARGETS = [540, 780, 1020]
const MEDALS = ["Gold", "Silver", "Bronze"]
const SPAWN = Vector2(56, 123)
const PACKAGE = Vector2(25, 86)
const SCAN = Vector2(292, 110)
const CHUTE = Vector2(50, 55)
const BELT = 6
const BELT_SPEED = 52.0
const RECOVERY = 90
const DECKS = [
	[0, 86, 69], [188, 86, 234], [216, 111, 252], [22, 55, 74],
	[0, 123, 80], [272, 110, 320], [0, 144, 320],
	[108, 63, 149], [249, 73, 291]
]
const SPLITS = ["Box", "Scan", "Post"]
const CUES = ["courier_box", "lava_switch", "courier_post"]


static func sensors():
	return [
		Rect2(PACKAGE - Vector2(7, 13), Vector2(14, 13)),
		Rect2(SCAN - Vector2(9, 20), Vector2(18, 20)),
		Rect2(CHUTE - Vector2(9, 20), Vector2(18, 20))
	]


static func valid():
	return SPAWN.y == DECKS[4][1] and CHUTE.y == DECKS[3][1] and PACKAGE.y == DECKS[0][1]
