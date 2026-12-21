extends RefCounted

const Maps = preload("res://assets/maps/arenas.gd")
const Combat = preload("res://code/gameplay/combat.gd")
const REVISION = 1
const BOW = 1
const LENGTH = 8
const LINES = [["freight", "market"], ["orbit", "storm", "harbour"], ["canyon", "concert", "petal"]]
# Opponent slots in seat order, each with a skin and standard bot difficulty.
const STOPS = {
	"yard": {
		arena = 3, opponents = [[5, 0]], goal = "Beat the guard",
		tip = "Grab a gun or chase the box",
		reward = -1, exits = ["freight", "market"]
	},
	"freight": {
		arena = Maps.FREIGHT, opponents = [[2, 0], [3, 1]], goal = "Outlast 2 rivals",
		tip = "Throw a crate to open it",
		hazard = "2 rivals", reward = Combat.BAT, exits = ["train"]
	},
	"market": {
		arena = Maps.MEDIUM, opponents = [[6, 1]], goal = "Beat the pursuer",
		tip = "Jump when the stall shakes",
		hazard = "1 pursuer", reward = BOW, exits = ["train"]
	},
	"train": {
		arena = Maps.TRAIN, opponents = [[4, 1]], goal = "Beat Zip twice",
		tip = "Low sign? Down + jump",
		reward = -1, exits = ["orbit", "storm"]
	},
	"orbit": {
		arena = Maps.ORBIT, opponents = [[1, 1]], goal = "Beat the pilot",
		tip = "Float over the center gap", hazard = "Low gravity",
		reward = 0, exits = ["crane"]
	},
	"storm": {
		arena = Maps.STORM, opponents = [[7, 2]], goal = "Beat the spark",
		tip = "Leave the flashing bridge", hazard = "Live bridge",
		reward = 3, exits = ["crane"]
	},
	"harbour": {
		arena = Maps.HARBOUR, opponents = [[2, 1]], goal = "Beat the skater",
		tip = "Leap off the cracked ice", hazard = "Thin ice",
		reward = 4, exits = ["crane"]
	},
	"petal": {
		arena = Maps.SHRINE, opponents = [[6, 1]], goal = "Beat the ronin",
		tip = "Fire at the red seal", hazard = "Split bridge",
		reward = 6, exits = ["rematch"]
	},
	"crane": {
		arena = Maps.SKYHOOK, opponents = [], goal = "Break 2 latches",
		tip = "Two locks on the freight lift",
		reward = -1, exits = ["canyon", "concert"]
	},
	"canyon": {
		arena = Maps.LARGE, opponents = [[3, 2]], goal = "Beat the climber",
		tip = "Ride the lifts across", hazard = "Twin lifts",
		reward = 0, exits = ["rematch"]
	},
	"concert": {
		arena = Maps.CONCERT, opponents = [[5, 1]], goal = "Beat the DJ",
		tip = "Dodge the gas jets", hazard = "Stage jets",
		reward = 3, exits = ["rematch"]
	},
	"rematch": {
		arena = 1, opponents = [[4, 2]], goal = "Zip / One round",
		tip = "Beat Zip to the roof",
		reward = 0, exits = ["roof"]
	},
	"roof": {
		arena = 0, opponents = [], goal = "Free the sunrise",
		tip = "Break the three seals",
		reward = -1, exits = []
	}
}


# The ticket owns its fork and cast. Combat rolls never advance this stream.
static func generate(seed_value, mixed = true):
	var rng = RandomNumberGenerator.new()
	rng.seed = hash([REVISION, seed_value, "route"])
	var stops = STOPS.duplicate(true)
	var crew = [2, 3, 5, 6]
	stops.yard.opponents[0][0] = crew.pop_at(rng.randi() % crew.size())
	if rng.randi() % 2 == 0:
		stops.yard.exits.reverse()
	for id in stops.yard.exits:
		for opponent in stops[id].opponents:
			opponent[0] = crew.pop_at(rng.randi() % crew.size())
	if rng.randi() % 2:
		stops.train.exits.reverse()
	if rng.randi() % 2:
		stops.crane.exits.reverse()
	# Older checkpoints keep their two original offers until the next fresh run.
	if mixed:
		var power = seed_value % 3
		var city = (seed_value / 3) % 3
		if power != 2:
			stops.train.exits[stops.train.exits.find(LINES[1][power])] = "harbour"
		if city != 0:
			stops.crane.exits[stops.crane.exits.find(LINES[2][city-1])] = "petal"
	return stops
