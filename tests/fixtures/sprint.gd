extends RefCounted

const S = preload("res://code/gameplay/match.gd")
const RJ = S.RIGHT | S.JUMP
const LJ = S.LEFT | S.JUMP
const RD = S.RIGHT | S.DOWN
# Input masks and durations in simulation ticks. No position edits.
const SAFE = [[RJ,65], [S.RIGHT,12], [RJ,55], [S.RIGHT,148], [LJ,36]]
const WALL = [
	[RJ,65], [S.RIGHT,6], [RJ,38], [S.RIGHT | S.DASH,1], [S.RIGHT,60],
	[RD,12], [S.RIGHT,2], [RD,10], [S.RIGHT,66], [LJ,29]
]
const RECOVER = [
	[S.RIGHT,68], [RJ,30], [LJ,46], [0,26], [S.RIGHT,20], [RJ,60], [S.RIGHT,142], [LJ,29]
]
const FALL = [[S.DOWN | S.JUMP,30], [0,5], [S.DOWN | S.JUMP,40]]


static func inputs(route):
	var masks = []
	for pair in route:
		for i in pair[1]:
			masks.append(pair[0])
	return masks
