extends RefCounted

const S = preload("res://code/gameplay/match.gd")
const RJ = S.RIGHT | S.JUMP
const LJ = S.LEFT | S.JUMP
const RD = S.RIGHT | S.DOWN
# Input masks and durations in simulation ticks. No position edits.
const DROP = RD | S.JUMP
const SAFE_TICKS = 556
const WALL_TICKS = 436
const RECOVER_TICKS = 675
# Drop to the right balcony, double back for gate four, then climb to five.
const SAFE = [
	[RJ,65], [S.RIGHT,12], [RJ,55], [S.RIGHT,96], [DROP,22],
	[S.LEFT,16], [LJ,55], [S.LEFT,40], [RJ,55], [S.RIGHT,95], [LJ,45]
]
const WALL = [
	[RJ,65], [S.RIGHT,6], [RJ,38], [S.RIGHT | S.DASH,1], [S.RIGHT,60],
	[RD,12], [S.RIGHT,17], [DROP,15], [S.LEFT | S.DOWN,12],
	[LJ,9], [S.LEFT | S.DASH,1], [S.LEFT,52], [RJ,34], [S.RIGHT | S.DASH,1],
	[S.RIGHT,39], [RD,12], [S.RIGHT,33], [LJ,29]
]
const RECOVER = [
	[S.RIGHT,68], [RJ,30], [LJ,46], [0,26], [S.RIGHT,20], [RJ,60], [S.RIGHT,97],
	[DROP,22], [S.LEFT,16], [LJ,55], [S.LEFT,40], [RJ,55], [S.RIGHT,95], [LJ,45]
]
const FALL = [[S.DOWN | S.JUMP,30], [0,5], [S.DOWN | S.JUMP,40]]


static func inputs(route):
	var masks = []
	for pair in route:
		for i in pair[1]:
			masks.append(pair[0])
	return masks
