extends RefCounted

const ID = "cat_burglar_3"
const TITLE = "Cat Burglar"
const OBJECTIVE = "Grab three keys. Open both safes in order."
const ARENA = 4
const REVISION = 1
const SEED = 9055
const HZ = 120
const LIMIT = 30 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [1260, 1680, 2520]
const SPAWN = Vector2(22, 139)
const DECKS = [[0, 139, 154], [154, 139, 320], [0, 102, 112], [185, 65, 320],
	[126, 102, 236], [103, 65, 158], [0, 65, 69]]
const PATROLS = [[222, 282, 139], [46, 90, 102], [210, 245, 65]]
const VAULT = Vector2(26, 65)
const SECOND = Vector2(295, 139)
const EXIT = Vector2(32, 102)
const SPLITS = ["1st", "2nd", "3rd", "Safe A", "Safe B", "Exit"]
const CUES = ["burglar_grab", "burglar_grab", "burglar_grab", "burglar_open", "burglar_open", "burglar_exit"]


static func valid():
	return (SPAWN.y == DECKS[0][1] and EXIT.y == DECKS[2][1] and VAULT.y == DECKS[6][1]
		and SECOND.y == DECKS[1][1] and PATROLS.size() == 3)
