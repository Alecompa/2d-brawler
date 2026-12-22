extends RefCounted

const S = preload("res://code/gameplay/match.gd")
const R = S.RIGHT
const L = S.LEFT
const J = S.JUMP
const RJ = R | J
const LJ = L | J
const LD = L | S.DASH
const DROP = J | S.DOWN
const G = S.GRAB
const H = S.FIRE

# Lift the first key in midair, circle up to the roof, then cross the market
# three times. The last jump is short so the runner lands below the awning.
const LOCKS = [
	[RJ,23],[RJ | G,1],[RJ,48],[R,15],[R | DROP,3],[R,143],[R | G,1],[R,23],
	[L,27],[LJ,65],[L,12],[RJ,47],[RJ | G,1],[RJ,17],[L,19],[LJ,35],[LD,1],
	[L,61],[LJ,69],[0,32],[R | DROP,4],[R,55],[R | DROP,4],[R,223],
	[L,63],[LJ,65],[L,30],[LJ,20],[L,118]
]
const BUST = [[RJ,23],[RJ | G,1],[0,4],[H,1]]

# Drop beneath the third shot. Jump back up to shoot the new high guard
# before dropping down through both remaining lanes and dodging the last shot.
const VOLLEY = [
	[H,1],[R,15],[RJ,72],[0,70],[H,1],[LJ,25],[0,68],[H,1],[DROP,4],
	[0,45],[RJ,1],[J,71],[0,15],[R | H,1],[DROP,4],[0,86],[H,1],
	[DROP,4],[0,52],[H,1],[J,117]
]
const ZAP = [[S.DOWN,220]]

const CASES = [
	[["locks", LOCKS, 1207, "Clear"], ["bust", BUST, 29, "Alarm!"]],
	[["volley", VOLLEY, 621, "Clear"], ["zap", ZAP, 202, "Hit!"]]
]
