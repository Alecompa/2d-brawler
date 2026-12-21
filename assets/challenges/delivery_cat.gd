extends RefCounted

const ID = "delivery_cat"
const REVISION = 1
const SEED = 9033
const ARENA = preload("res://assets/maps/arenas.gd").FREIGHT
const TITLE = "Delivery Cat"
const OBJECTIVE = "Grab the box on the left. Beat the fuse!"
const HZ = 120
const LIMIT = 9 * HZ
const TARGETS = [312, 480, 780]
const MEDALS = ["Gold", "Silver", "Bronze"]
const SPAWN = Vector2(56, 123)
const PACKAGE = Vector2(25, 86)
const CHUTE = Vector2(295, 70)
const BELT = 6
const BELT_SPEED = 36.0
const RECOVERY = 90
const DECKS = [
	[0, 86, 69], [190, 86, 239], [215, 111, 267], [263, 70, 320],
	[0, 123, 80], [279, 110, 320], [0, 144, 320]
]
const SPLITS = ["Box", "Belt", "Bay", "Post"]
const CUES = ["courier_box", "sprint_2", "sprint_4", "courier_post"]


static func sensors():
	return [
		Rect2(PACKAGE - Vector2(7, 13), Vector2(14, 13)),
		Rect2(122, -60, 1, 204), Rect2(208, -60, 1, 204),
		Rect2(CHUTE - Vector2(9, 20), Vector2(18, 20))
	]


static func valid():
	return SPAWN.y == DECKS[4][1] and CHUTE.y == DECKS[3][1] and PACKAGE.y == DECKS[0][1]
