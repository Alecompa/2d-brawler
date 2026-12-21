extends RefCounted

const Sprint = preload("res://tests/fixtures/sprint.gd")
const S = Sprint.S
const RJ = Sprint.RJ
const LJ = Sprint.LJ
const RDASH = S.RIGHT | S.DASH
const LDASH = S.LEFT | S.DASH
const R = S.RIGHT
const L = S.LEFT

# Wait on the first rising lift, jump to the island, then climb back without dashing.
const LIFT = [
	[RJ,70], [0,75], [R,12], [RJ,9], [R,48], [RJ,37], [R,96],
	[L,24], [LJ,56], [L,21], [LJ,18], [L,68], [LJ,16], [L,80]
]
# Clear both shafts, land at the switch and dash back along the high ledges.
const SKIP = [
	[R,23], [RJ,35], [RDASH,1], [R,57], [RJ,37], [RDASH,1], [R,70],
	[LJ,41], [LDASH,1], [L,49], [LJ,18], [LDASH,1], [L,52], [LJ,12], [L,80]
]
const BURN = [[R,80]]
const BELT = [[LJ,41], [L,12], [R,164], [RJ,46], [R,31], [RJ,65], [R,59]]
const GAP = [
	[LJ,41], [L,12], [R,72], [RJ,46], [RDASH,1], [R,63], [RJ,18], [RDASH,1], [R,77]
]
const DROP = [
	[LJ,41], [L,12], [R,40], [S.FIRE,1], [0,94], [R,41],
	[RJ,46], [RDASH,1], [R,63], [RJ,18], [RDASH,1], [R,77]
]
const EXPIRE = [[LJ,41], [L,12], [R,40], [S.THROW,1], [0,990]]
const CASES = [
	["lift", LIFT, 615, "Clear"], ["skip", SKIP, 442, "Clear"], ["burn", BURN, 68, "Lava!"],
	["belt", BELT, 336, "Clear"], ["gap", GAP, 294, "Clear"], ["drop", DROP, 387, "Clear"],
	["expire", EXPIRE, 1080, "Fuse out"]
]
