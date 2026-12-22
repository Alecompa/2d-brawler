extends RefCounted

const ID = "return_to_sender_3"
const TITLE = "Return to Sender"
const OBJECTIVE = "Break both shields. Return three shots."
const ARENA = 1
const REVISION = 1
const SEED = 9153
const HZ = 120
const LIMIT = 11 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [588, 684, 888]
const SPAWN = Vector2(30, 146)
const GUNNER = Vector2(280, 112)
const SHIELD_X = 262
const LAUNCH = 144
const SECOND_DELAY = 132
const DECKS = [
	[0, 146, 98], [250, 112, 320], [96, 112, 159], [164, 112, 207],
	[140, 74, 175], [250, 74, 320]
]
const SPLITS = ["Shot", "Bat", "Crack", "Bat", "Crack", "Bat", "KO"]
const CUES = ["sender_fire", "sender_bat", "shatter", "sender_bat", "shatter", "sender_bat", "sender_ko"]


static func valid():
	return SPAWN.y == DECKS[0][1] and GUNNER.y == DECKS[1][1] and LAUNCH + SECOND_DELAY < LIMIT
