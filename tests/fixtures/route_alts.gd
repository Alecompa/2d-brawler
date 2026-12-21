extends RefCounted

const F = preload("res://tests/fixtures/routes.gd")
const R = F.R
const L = F.L
const RJ = F.RJ
const LJ = F.LJ
const RDASH = F.RDASH
const LDASH = F.LDASH

# Split from the original route at gate four. Dash back to the low left
# corner, cross the right balcony, then jump back along the roofs.
static var ZIGZAG = F.Sprint.WALL.slice(0, 12) + [
	[L,32],[LJ,9],[LDASH,1],[L,70],[R,22],[RJ,40],[RDASH,1],[R,60],
	[RJ,35],[RDASH,1],[R,70],[LJ,44],[L,29],[LJ,11],[LDASH,1],[L,48],
	[LJ,14],[LDASH,1],[L,55]
]
# Turn at the lower switch, take the upper route to switch two, and
# shorten the jump heading back to land on the narrow left ledge.
static var CALDERA = F.SKIP.slice(0, 7) + [
	[LJ,41],[LDASH,1],[L,44],[LJ,17],[LDASH,1],[L,56],[LJ,15],[LDASH,1],
	[L,30],[R,24],[RJ,8],[RDASH,1],[R,45],[RJ,12],[RDASH,1],[R,47],
	[RJ,14],[RDASH,1],[R,58]
]
# Ride the conveyor to the scanner, then climb against its direction.
const SCAN = [
	[LJ,41],[L,12],[R,169],[RJ,47],[RDASH,1],[R,38],[LJ,40],[LDASH,1],
	[L,56],[LJ,29],[L,57],[LJ,12],[LDASH,1],[L,35]
]
static var CASES = [
	[["zigzag", ZIGZAG, 829, "Clear"], ["tumble", F.Sprint.FALL, 56, "Fell off"]],
	[["caldera", CALDERA, 624, "Clear"], ["melt", F.BURN, 68, "Lava!"]],
	[["scan", SCAN, 513, "Clear"], ["overtime", F.EXPIRE, 1080, "Fuse out"]]
]
