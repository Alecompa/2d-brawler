extends RefCounted

const Sprint = preload("res://tests/fixtures/sprint.gd")
const S = Sprint.S
const RJ = Sprint.RJ
const AIR = [[RJ,30],[S.JUMP,40],[0,16],[RJ,23],[S.JUMP,47],[0,10],[S.JUMP,18],[S.FIRE,1],[0,115]]
const REPLY = preload("res://tests/fixtures/precision_alts.gd").REPLY + [[0,135],[S.FIRE,1],[0,100]]

const DANCE = [
	[S.LEFT,81],[0,39], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.RIGHT,90],[0,5], [0,5],[S.RIGHT,86],[0,29],
	[0,98],[S.JUMP,22], [S.JUMP,25],[S.LEFT,89],[0,6],
	[0,5],[S.LEFT,93],[0,22], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.RIGHT,93],[0,2], [0,5],[S.RIGHT,87],[0,28],
	[0,5],[S.LEFT,88],[0,27], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.LEFT,88],[0,7], [0,5],[S.RIGHT,98],[0,17],
	[0,18],[S.RIGHT,88],[0,14], [0,98],[S.JUMP,22],
	[S.JUMP,25],[S.LEFT,98], [0,20],[S.LEFT,96],[0,1],
	[0,98],[S.JUMP,22], [S.JUMP,25],[0,95],
	[0,20],[S.RIGHT,88],[0,12], [0,18],[S.RIGHT,95],[0,7],
	[0,98],[S.JUMP,22], [S.JUMP,25],[S.LEFT,95],
	[0,20],[S.LEFT,92],[0,8], [0,20],[S.RIGHT,90],[0,10],
	[0,98],[S.JUMP,22], [S.JUMP,25],[0,95]
]

static var CASES = [
	[["seven", AIR, 289, "Clear"], ["early7", [[S.FIRE,1],[0,55]], 50, "Missed ring"]],
	[["coda", DANCE, 3360, "Clear"], ["offbeat7", [[S.UP,150]], 146, "Off beat"]],
	[["triple", REPLY, 569, "Clear"], ["shield3", [[S.RIGHT,35],[RJ,72],[0,110]], 204, "Hit!"]]
]
