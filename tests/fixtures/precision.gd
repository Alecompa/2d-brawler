extends RefCounted

const Sprint = preload("res://tests/fixtures/sprint.gd")
const S = Sprint.S
const FLOOR = [[S.DOWN,209],[S.FIRE,1],[0,108]]
const AIR = [[S.DOWN,41],[S.JUMP,17],[S.FIRE,1],[0,110]]
const MISS = [[S.FIRE,1],[0,50]]
const DANCE = [
	[S.UP,104],[S.JUMP,44],[S.LEFT,72],[0,183],[S.JUMP,44],[S.RIGHT,88],[0,80],
	[S.RIGHT,70],[0,138],[S.JUMP,43],[S.LEFT,90],[0,48],[S.LEFT,90],[0,90],
	[S.JUMP,44],[S.RIGHT,90],[0,40],[S.RIGHT,92],[0,94],[S.JUMP,44],[S.LEFT,90],
	[0,52],[S.LEFT,90],[0,200]
]
const PERCH = [[S.RIGHT,37],[Sprint.RJ,68],[0,75],[S.FIRE,1],[0,70]]
const RUSH = [[S.RIGHT,62],[Sprint.RJ,37],[S.RIGHT | S.DASH,1],[S.RIGHT,35],[0,20],[S.FIRE,1],[0,48]]
const LATE = [[S.RIGHT,37],[Sprint.RJ,68],[0,95]]
const LEAP = [[S.DOWN,186],[S.JUMP,44],[S.FIRE,1],[0,110]]
static var CASES = [
	[["level", FLOOR, 312, "Clear"], ["air", AIR, 161, "Clear"], ["miss", MISS, 35, "Missed ring"]],
	[["bronze", DANCE.slice(0,11) + [[0,200]], 1106, "Clear"], ["dance", DANCE, 1920, "Clear"],
		["beat", [[S.UP,144]], 135, "Off beat"]],
	[["perch", PERCH, 240, "Clear"], ["rush", RUSH, 192, "Clear"], ["late", LATE, 198, "Hit!"],
		["leap", LEAP, 334, "Clear"]]
]
