extends RefCounted

const ID = "nine_seconds"
const TITLE = "Nine Seconds"
const OBJECTIVE = "Beat all three rivals in 9 s. Watch their aim!"
const ARENA = 2
const REVISION = 1
const SEED = 9052
const HZ = 120
const LIMIT = 9 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [192, 480, 960]
const SPAWN = Vector2(29, 142)
const DECKS = [[0, 142, 135], [212, 142, 320], [0, 69, 98], [163, 106, 297], [67, 106, 128], [108, 69, 184]]
const PATROLS = [[250, 294, 142], [224, 265, 106], [25, 68, 69]]
const PERIOD = 225
const SHIELDS = false
const FIRE_AT = [145, 215, 308]
const SPLITS = ["1st", "2nd", "3rd"]
const CUES = ["nine_ko", "nine_ko", "nine_clear"]


static func valid():
	return SPAWN.y == DECKS[0][1] and PATROLS.size() == 3 and LIMIT == 1080
