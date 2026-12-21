extends RefCounted

const FUSE = 840
const RETURN_DELAY = 48
const TAG = "hot-potato/1"
var active = false
var carrier = -1
var ticks = 0
var locks = {}
var out = []
var passes = 0
var sender = -1
var receiver = -1
var contact = Vector2.ZERO
var passed_at = -1.0
var bursts = 0
var victim = -1
var departed = 0


func reset(s):
	carrier = (s.round_no - 1) % s.players.size() if active else -1
	ticks = FUSE if active else 0
	locks.clear()
	out.clear()
	passes = 0
	sender = -1
	receiver = -1
	contact = Vector2.ZERO
	passed_at = -1.0
	bursts = 0
	victim = -1
	departed = 0


# Clip relative travel against the two hurtboxes' combined half extents.
# Both bodies can move. A portal resets last_pos at its exit.
static func impact(s, a, b):
	var first = s.hurtbox(a)
	var second = s.hurtbox(b)
	var radius = (first.size + second.size) * 0.5
	var motion = (a.pos - a.last_pos) - (b.pos - b.last_pos)
	var start = first.get_center() - second.get_center() - motion
	var enter = 0.0
	var leave = 1.0
	for axis in 2:
		if motion[axis] == 0:
			if absf(start[axis]) > radius[axis]:
				return INF
			continue
		var lo = (-radius[axis] - start[axis]) / motion[axis]
		var hi = (radius[axis] - start[axis]) / motion[axis]
		enter = maxf(enter, minf(lo, hi))
		leave = minf(leave, maxf(lo, hi))
		if enter > leave:
			return INF
	return enter


static func pair(a, b):
	return mini(a, b) * 4 + maxi(a, b)


func advance(s):
	# A vacated seat becomes a bot next round. Process simultaneous losses
	# together with arena deaths before deciding whether the fuse can burn.
	for p in s.players:
		if departed & (1 << p.id):
			s.kill(p)
		if not p.alive and p.id not in out:
			out.append(p.id)
	departed = 0
	if s.players.size() - out.size() <= 1:
		carrier = -1
		ticks = 0
		return
	if not s.players[carrier].alive:
		relight(s)
		return
	ticks -= 1
	if ticks == 0:
		victim = carrier
		bursts += 1
		s.kill(s.players[carrier])
		out.append(carrier)
		relight(s)
		return

	var from = s.players[carrier]
	var earliest = INF
	var target = -1
	for p in s.players:
		if not p.alive or p.id == carrier or locks.has(pair(carrier, p.id)):
			continue
		var time = impact(s, from, p)
		# Players are stored in seat order, so an exact tie keeps the first.
		if time < earliest:
			earliest = time
			target = p.id
	# Keep separate pair locks even when a third cat takes the bomb.
	for key in locks.keys():
		locks[key] = maxi(0, locks[key] - 1)
		var a = s.players[key >> 2]
		var b = s.players[key % 4]
		if locks[key] == 0 and not s.hurtbox(a).intersects(s.hurtbox(b), true):
			locks.erase(key)
	if target < 0:
		return
	locks[pair(carrier, target)] = RETURN_DELAY
	sender = carrier
	receiver = target
	carrier = target
	passes += 1
	s.party.stats[sender][8] += 1
	passed_at = s.elapsed
	contact = from.last_pos.lerp(from.pos, earliest) - Vector2(0, s.hurtbox(from).size.y / 2)


func relight(s):
	locks.clear()
	if s.players.size() - out.size() <= 1:
		carrier = -1
		ticks = 0
		return
	for i in s.players.size():
		carrier = (carrier + 1) % s.players.size()
		if s.players[carrier].alive:
			ticks = FUSE
			return


# The same immutable sample feeds the guest HUD and saved replay frames.
func snapshot():
	if not active:
		return []
	return [carrier, ticks, locks.duplicate(), out.duplicate(), passes, sender, receiver,
		contact, passed_at, bursts, victim]


func restore(row):
	active = not row.is_empty()
	if not active:
		reset(null)
		return
	carrier = row[0]
	ticks = row[1]
	locks = row[2].duplicate()
	out = row[3].duplicate()
	passes = row[4]
	sender = row[5]
	receiver = row[6]
	contact = row[7]
	passed_at = row[8]
	bursts = row[9]
	victim = row[10]


static func valid(row, count, lobby):
	if not row is Array:
		return false
	if lobby:
		return row.is_empty()
	if count < 2 or count > 4 or row.size() != 11:
		return false
	for i in [0, 1, 4, 5, 6, 9, 10]:
		if not row[i] is int:
			return false
	for i in [0, 5, 6, 10]:
		if row[i] < -1 or row[i] >= count:
			return false
	if not row[2] is Dictionary or not row[3] is Array or not row[7] is Vector2 or not row[8] is float:
		return false
	for key in row[2]:
		if not key is int or key < 0 or key >> 2 >= key % 4 or key % 4 >= count:
			return false
		if not row[2][key] is int or row[2][key] < 0 or row[2][key] > RETURN_DELAY:
			return false
	for seat in row[3]:
		if not seat is int or seat < 0 or seat >= count or seat == row[0] or row[3].count(seat) != 1:
			return false
	if row[4] < 0 or row[9] < 0 or row[9] > row[3].size():
		return false
	if row[4] and (row[5] < 0 or row[6] < 0 or row[5] == row[6]):
		return false
	if row[9] and row[10] not in row[3]:
		return false
	if count - row[3].size() < 2:
		return row[0] == -1 and row[1] == 0
	return row[0] >= 0 and row[1] > 0 and row[1] <= FUSE
