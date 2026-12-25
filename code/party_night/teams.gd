extends RefCounted

const TAG = "teams/1"
const PAIRS = [[0, 1, 0, 1], [0, 0, 1, 1], [0, 1, 1, 0],
	[1, 0, 1, 0], [1, 1, 0, 0], [1, 0, 0, 1]]

var active = false
var sides = PAIRS[0].duplicate()
var friendly = false


func cycle(direction):
	var index = posmod(PAIRS.find(sides) + direction, PAIRS.size())
	sides = PAIRS[index].duplicate()


func remove(seat):
	# A new arrival inherits the vacant side. Remaining seats keep their emblems.
	sides.append(sides.pop_at(seat))


func allies(a, b):
	return active and a != b and a >= 0 and b >= 0 and sides[a] == sides[b]


func protected_from(source, target):
	# Self-damage and ownerless arena hazards keep their usual behaviour.
	return not friendly and allies(source, target)


func members(side):
	return [sides.find(side), sides.rfind(side)]


func add_point(s, seat, amount):
	for id in members(sides[seat]):
		s.scores[id] += amount


func resolve(s, dt = 1.0 / 120):
	if s.done:
		return
	var survivor = -1
	for p in s.players:
		if not p.alive:
			continue
		if survivor >= 0 and sides[survivor] != sides[p.id]:
			return
		survivor = p.id
	if s.burning(survivor, dt):
		return
	s.done = true
	s.winner = survivor
	if s.combat.enabled("Slow") and (survivor < 0 or not s.duel.on("Win fuse")):
		s.slow = s.combat.values["Slow ms"] * 0.001
	if survivor >= 0:
		add_point(s, survivor, 1)


func totals(s):
	# Scores are mirrored per seat for the HUD. Series totals count each side once.
	return [s.scores[sides.find(0)], s.scores[sides.find(1)]]


func champion(s):
	var points = totals(s)
	if points[0] == points[1] or (s.round_no if s.party.fixed_rounds else points.max()) < s.tune.Wins:
		return -1
	return sides.find(points.find(points.max()))


func snapshot():
	return [sides.duplicate(), friendly]


func restore(row):
	active = not row.is_empty()
	if active:
		sides = row[0].duplicate()
		friendly = row[1]


static func valid(row, devices, mode, scores):
	if not row is Array or row.size() != 2 or not row[0] is Array or not row[1] is bool:
		return false
	if row[0] not in PAIRS or not row[0].all(func(n): return n is int):
		return false
	if mode == "lobby":
		return devices.size() <= 4
	if mode not in ["ready", "play", "result", "over"] or devices.size() != 4:
		return false
	if not scores is Array or scores.size() != 4:
		return false
	for side in 2:
		if scores[row[0].find(side)] != scores[row[0].rfind(side)]:
			return false
	return true
