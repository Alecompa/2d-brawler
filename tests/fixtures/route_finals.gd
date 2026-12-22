extends RefCounted

const Alt = preload("res://tests/fixtures/route_alts.gd")
const F = preload("res://tests/fixtures/routes.gd")
const R = F.R
const L = F.L
const RJ = F.RJ
const LJ = F.LJ
const RDASH = F.RDASH
const LDASH = F.LDASH
const LD = L | F.S.DOWN

# Drop through the left roof, tag nine, then launch from centre to the bell.
static var SKYLINE = Alt.ZIGZAG + [
	[F.Sprint.DROP,1],[F.Sprint.RD,24],[R,35],[RJ,24],[R,34],[RJ,30],[RDASH,1],[R,61]
]
# Start close to the edge. Drop through switch three and jump the last shaft.
static var CRATER = [[R,6]] + Alt.CALDERA.slice(1) + [
	[LD | F.S.JUMP,1],[LD,25],[L,19],[LJ,23],[LDASH,1],[L,62],[LJ,25],[LDASH,1],[L,110]
]
# Brake as soon as the west scanner beeps and dash twice across the roofs.
static var EXPRESS = Alt.SCAN.slice(0, -1) + [
	[L,15],[R,25],[RJ,13],[RDASH,1],[R,55],[RJ,12],[RDASH,1],[R,86]
]
static var CASES = [
	[["skyline", SKYLINE, 1032, "Clear"], ["plunge", F.Sprint.FALL, 56, "Fell off"]],
	[["crater", CRATER, 858, "Clear"], ["ash", F.BURN, 50, "Lava!"]],
	[["express", EXPRESS, 674, "Clear"], ["expressout", F.EXPIRE, 1080, "Fuse out"]]
]
