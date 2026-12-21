extends RefCounted

const ID = "cat_burglar"
const TITLE = "Cat Burglar"
const OBJECTIVE = "Grab from all three guards. Escape without a KO."
const ARENA = 4
const REVISION = 1
const SEED = 9051
const HZ = 120
const LIMIT = 30 * HZ
const MEDALS = ["Gold", "Silver", "Bronze"]
const TARGETS = [486, 840, 1440]
const SPAWN = Vector2(22, 139)
const DECKS = [[0, 139, 110], [112, 103, 207], [212, 69, 320], [0, 67, 87], [157, 145, 320], [113, 67, 151]]
const PATROLS = [[69, 96, 139], [137, 180, 103], [242, 298, 69]]
const EXIT = Vector2(27, 67)
const SPLITS = ["1st", "2nd", "3rd", "Exit"]
const CUES = ["burglar_grab", "burglar_grab", "burglar_open", "burglar_exit"]


static func valid():
	return SPAWN.y == DECKS[0][1] and EXIT.y == DECKS[3][1] and PATROLS.size() == 3
