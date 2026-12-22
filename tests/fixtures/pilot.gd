extends RefCounted

const Sprint = preload("res://tests/fixtures/sprint.gd")
const Routes = preload("res://tests/fixtures/routes.gd")
const Precision = preload("res://tests/fixtures/precision.gd")
const Rivals = preload("res://tests/fixtures/rivals.gd")
const RouteAlts = preload("res://tests/fixtures/route_alts.gd")
const PrecisionAlts = preload("res://tests/fixtures/precision_alts.gd")
const RouteFinals = preload("res://tests/fixtures/route_finals.gd")
const PrecisionFinals = preload("res://tests/fixtures/precision_finals.gd")
const RivalFinals = preload("res://tests/fixtures/rival_finals.gd")
const Attempt = preload("res://code/gameplay/challenges/attempt.gd")


static func levels():
	var sunset = [
		["safe", Sprint.SAFE, Sprint.SAFE_TICKS, "Clear"],
		["wall", Sprint.WALL, Sprint.WALL_TICKS, "Clear"],
		["recovery", Sprint.RECOVER, Sprint.RECOVER_TICKS, "Clear"],
		["fall", Sprint.FALL, 56, "Fell off"]
	]
	return [
		[sunset, Routes.CASES.slice(0, 3), Routes.CASES.slice(3)] + Precision.CASES + Rivals.CASES.slice(0, 2),
		RouteAlts.CASES + PrecisionAlts.CASES + Rivals.CASES.slice(2),
		RouteFinals.CASES + PrecisionFinals.CASES + RivalFinals.CASES
	]


static func gold(cases, room):
	for sample in cases:
		if sample[3] == "Clear" and Attempt.medal(sample[2], room) == "Gold":
			return sample
	return []
