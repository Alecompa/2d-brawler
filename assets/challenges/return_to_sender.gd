extends RefCounted

const ID = "return_to_sender"
const TITLE = "Return to Sender"
const OBJECTIVE = "Face right. Swing the bat to send the shot back."
const ARENA = 1 # Split Summit
const REVISION = 1
const SEED = 9043
const HZ = 120
const LIMIT = 6 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [204, 264, 360]
const SPAWN = Vector2(34, 128)
const GUNNER = Vector2(281, 92)
const LAUNCH = 138
const DECKS = [[0, 128, 99], [250, 92, 320], [96, 92, 161], [178, 92, 207]]
const SPLITS = ["Shot", "Bat", "KO"]
const CUES = ["sender_fire", "sender_bat", "sender_ko"]


static func valid():
	return SPAWN.y == DECKS[0][1] and GUNNER.y == DECKS[1][1] and LAUNCH < LIMIT
