extends RefCounted

# The four spawns have independent routes to the fixed central booth.
const MAP = [
	[56, 480, 312], [968, 480, 1224],
	[56, 224, 312], [968, 224, 1224],
	[536, 348, 744],
	[0, 352, 216], [1064, 352, 1280],
	[328, 480, 504], [776, 260, 952],
	[0, 620, 1280]
]
const EXTRA = [4]
const PRIZES = [3, 5]
const MOVERS = [7, 8]
const BEAT = 60
const BAR = 4 * BEAT

# Two lower-stage gas jets, measured in simulation units.
const JETS = [Rect2(240, 516, 80, 104), Rect2(960, 516, 80, 104)]
const CYCLE = 4 * BAR
const CUE = 6 * BEAT
const FIRE = CUE + BAR
const END = FIRE + 36
