extends RefCounted

const ID = "nine_seconds_3"
const TITLE = "Nine Seconds"
const OBJECTIVE = "Two waves. Six KOs. Nine rounds. Nine seconds."
const ARENA = 2
const REVISION = 1
const SEED = 9056
const HZ = 120
const LIMIT = 9 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [678, 876, 1050]
const SPAWN = Vector2(29, 142)
const DECKS = [[0, 142, 128], [228, 142, 320], [0, 69, 108], [201, 106, 291],
	[67, 106, 133], [214, 69, 286]]
const PATROLS = [[264, 285, 142], [224, 261, 106], [25, 51, 69]]
const RETURN = [Vector2(260, 69), Vector2(232, 106), Vector2(279, 142)]
const PERIOD = 220
const SHIELDS = true
const FIRE_AT = [94, 195, 270]
const SPLITS = ["1st", "2nd", "3rd", "4th", "5th", "6th"]
const CUES = ["nine_ko", "nine_ko", "nine_ko", "nine_ko", "nine_ko", "nine_clear"]


static func valid():
	return SPAWN.y == DECKS[0][1] and PATROLS.size() == 3 and RETURN.size() == 3 and LIMIT == 1080
