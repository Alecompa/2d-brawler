extends RefCounted

const ID = "return_to_sender_2"
const TITLE = "Return to Sender"
const OBJECTIVE = "Return twice. Break the shield, then jump up."
const ARENA = 1
const REVISION = 1
const SEED = 9143
const HZ = 120
const LIMIT = 9 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [408, 510, 696]
const SPAWN = Vector2(30, 146)
const GUNNER = Vector2(280, 112)
const SHIELD_X = 262
const LAUNCH = 144
const SECOND_DELAY = 132
const DECKS = [
	[0, 146, 98], [250, 112, 320], [96, 112, 159], [175, 112, 207],
	[140, 74, 175], [250, 74, 320]
]
const SPLITS = ["Shot", "Bat", "Crack", "Bat", "KO"]
const CUES = ["sender_fire", "sender_bat", "shatter", "sender_bat", "sender_ko"]


static func valid():
	return SPAWN.y == DECKS[0][1] and GUNNER.y == DECKS[1][1] and LAUNCH + SECOND_DELAY < LIMIT
