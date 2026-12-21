extends RefCounted

const ID = "nine_seconds_2"
const TITLE = "Nine Seconds"
const OBJECTIVE = "Dodge their shots. Hit while shields are down."
const ARENA = 2
const REVISION = 1
const SEED = 9054
const HZ = 120
const LIMIT = 9 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [468, 768, 1020]
const SPAWN = Vector2(29, 142)
const DECKS = [[0, 142, 70], [236, 142, 320], [15, 69, 94], [208, 106, 278], [85, 106, 123], [141, 69, 173]]
const PATROLS = [[250, 294, 142], [224, 265, 106], [25, 68, 69]]
const PERIOD = 240
const SHIELDS = true
const FIRE_AT = [103, 206, 352]
const SPLITS = ["1st", "2nd", "3rd"]
const CUES = ["nine_ko", "nine_ko", "nine_clear"]


static func valid():
	return SPAWN.y == DECKS[0][1] and PATROLS.size() == 3 and LIMIT == 1080
