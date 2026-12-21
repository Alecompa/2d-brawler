extends RefCounted

const Brain = preload("res://code/gameplay/bot.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const DT = 1.0 / 120


# Sample maps while keeping each scenario long enough for a full hazard cycle.
static func sampled():
	return OS.get_environment("FUSE_SAMPLE") == "1"


static func stages(count):
	if not sampled():
		return range(count)
	return [0, Maps.LARGE, Maps.TRAIN, Maps.FLOOD, Maps.FREIGHT]


static func bots(count, first_seed, level = -1):
	var brains = []
	for i in count:
		var brain = Brain.new(first_seed + i)
		if level >= 0:
			brain.level = level
		brains.append(brain)
	return brains


static func step(sim, brains):
	var inputs = []
	for p in sim.players:
		inputs.append(brains[p.id].controls(sim, p, DT))
	sim.tick(inputs, DT)
