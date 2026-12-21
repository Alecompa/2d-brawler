extends RefCounted

const Room = preload("res://assets/challenges/sunset_sprint.gd")
# Collision uses simulation units. Players store their feet, sensors use centres.
const BODY = Vector2(16, 24)
var sensors = Room.sensors().map(func(rect): return Rect2(rect.position * 4, rect.size * 4))
var ticks = 0
var passed = 0
var verdict = ""
var blocked = 0
var crossings = []


static func time_text(value):
	@warning_ignore("integer_division")
	var hundredths = (value * 100 + Room.HZ - 1) / Room.HZ
	@warning_ignore("integer_division")
	return "%d.%02d" % [hundredths / 100, hundredths % 100]


static func medal(value):
	for i in Room.TARGETS.size():
		if value <= Room.TARGETS[i]:
			return Room.MEDALS[i]
	return "Clear"


func reset(sim, held):
	ticks = 0
	passed = 0
	verdict = ""
	blocked = held
	crossings.clear()
	sim.practice = true
	sim.combat.preview = true
	sim.party.rules["Arena toys"] = false
	sim.party.rules.Overcharge = false
	sim.start(1, Room.SEED, Room.ARENA)
	sim.loot.clear()
	sim.stations.clear()
	sim.fixed_count = 0
	sim.scenery.props.clear()
	sim.scenery.power_cells.clear()
	var p = sim.players[0]
	p.pos = Room.SPAWN * 4
	p.last_pos = p.pos
	p.home = p.pos
	p.buffer = -1.0


# Clip the swept body against both axes. Return the first contact fraction.
static func contact(a, b, rect):
	var enter = 0.0
	var leave = 1.0
	for axis in 2:
		var low = rect.position[axis] - BODY[axis]
		var high = rect.end[axis] + BODY[axis]
		var d = b[axis] - a[axis]
		if d == 0:
			if a[axis] < low or a[axis] > high:
				return INF
			continue
		var t0 = (low - a[axis]) / d
		var t1 = (high - a[axis]) / d
		enter = maxf(enter, minf(t0, t1))
		leave = minf(leave, maxf(t0, t1))
	return enter if enter <= leave else INF


func resolve(p, bottom):
	if verdict != "":
		return
	if p.pos.y > bottom:
		verdict = "Fell off"
	elif not p.alive:
		verdict = "Knocked out"
	else:
		var offset = Vector2(0, BODY.y)
		var previous = 0.0
		# Only the next sensor can count. An earlier contact with a later
		# sensor is a miss. Equal fractions credit both in route order.
		while passed < sensors.size():
			var t = contact(p.last_pos - offset, p.pos - offset, sensors[passed])
			if t == INF or t < previous:
				break
			previous = t
			crossings.append(ticks)
			passed += 1
		if passed == sensors.size():
			verdict = "Clear"
		elif ticks >= Room.LIMIT:
			verdict = "Time up"


func step(sim, mask):
	if verdict != "":
		return
	blocked &= mask
	mask &= ~blocked
	if ticks == 0 and mask == 0:
		return
	ticks += 1
	sim.tick([mask], 1.0 / Room.HZ)
	resolve(sim.players[0], sim.bounds.y)
