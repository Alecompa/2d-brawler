extends RefCounted

const Sprint = preload("res://tests/fixtures/sprint.gd")
const S = Sprint.S
const RJ = Sprint.RJ
const AIR = [[RJ,56],[0,32],[S.JUMP,17],[S.FIRE,1],[0,115]]
const LEVEL = [[RJ,56],[0,236],[S.FIRE,1],[0,115]]
const REPLY = [
	[S.RIGHT,62],[RJ,37],[S.RIGHT | S.DASH,1],[S.RIGHT,39],[0,23],[S.FIRE,1],
	[0,165],[S.JUMP,28],[S.FIRE,1],[0,48]
]
const CLIMB = [
	[S.RIGHT,35],[RJ,72],[0,78],[S.FIRE,1],[0,90],[RJ,23],[S.JUMP,50],[0,65],[S.FIRE,1],[0,52]
]

# One second per step. Jump before a twin sweep reaches either side.
const DANCE = [
	[S.RIGHT,81],[0,39], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.LEFT,90],[0,5], [0,5],[S.LEFT,86],[0,29],
	[0,98],[S.JUMP,22], [S.JUMP,25],[S.RIGHT,89],[0,6],
	[0,5],[S.RIGHT,93],[0,22], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.LEFT,93],[0,2], [0,5],[S.LEFT,87],[0,28],
	[0,5],[S.RIGHT,88],[0,27], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.RIGHT,88],[0,7], [0,5],[S.LEFT,98],[0,17],
	[0,18],[S.LEFT,88],[0,14], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.RIGHT,98], [0,20],[S.RIGHT,96],[0,1],
	[0,98],[S.JUMP,22], [S.JUMP,25],[0,95]
]

static var CASES = [
	[["five", AIR, 206, "Clear"], ["perch5", LEVEL, 393, "Clear"], ["early5", [[S.FIRE,1],[0,55]], 50, "Missed ring"]],
	[["encore", DANCE, 2400, "Clear"], ["falsebeat", [[S.UP,150]], 146, "Off beat"]],
	[["reply", REPLY, 388, "Clear"], ["double", CLIMB, 458, "Clear"], ["shield", [[S.RIGHT,35],[RJ,72],[0,110]], 204, "Hit!"]]
]
