extends RefCounted

const ID = "cat_burglar_2"
const TITLE = "Cat Burglar"
const OBJECTIVE = "Steal three keys. Crack the safe, then escape!"
const ARENA = 4
const REVISION = 1
const SEED = 9053
const HZ = 120
const LIMIT = 30 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [1008, 1320, 2040]
const SPAWN = Vector2(22, 139)
const DECKS = [[0, 139, 158], [158, 139, 320], [0, 102, 117], [206, 65, 320],
	[120, 102, 230], [108, 65, 179], [0, 65, 76]]
const PATROLS = [[243, 293, 139], [48, 92, 102], [243, 288, 65]]
const VAULT = Vector2(30, 65)
const EXIT = Vector2(289, 139)
const SPLITS = ["1st", "2nd", "3rd", "Safe", "Exit"]
const CUES = ["burglar_grab", "burglar_grab", "burglar_grab", "burglar_open", "burglar_exit"]


static func valid():
	return SPAWN.y == DECKS[0][1] and EXIT.y == DECKS[1][1] and VAULT.y == DECKS[6][1] and PATROLS.size() == 3
