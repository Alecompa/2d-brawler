extends RefCounted

const Recording = preload("res://code/gameplay/challenges/recording.gd")
const Room = Recording.Room
# Collision uses simulation units. Players store their feet, sensors use centres.
const BODY = Vector2(16, 24)
var course = Room.sensors().map(func(rect): return Rect2(rect.position * 4, rect.size * 4))
var sensors = course.duplicate()
var recording
var practice = false
var movement
var combat
var rules = preload("res://code/gameplay/party.gd").new().rules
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
	recording = Recording.new()
	practice = false
	sensors = course.duplicate()
	ticks = 0
	passed = 0
	verdict = ""
	blocked = held
	crossings.clear()
	# sim.practice bypasses Versus scoring even on record-eligible runs.
	sim.practice = true
	sim.tune = sim.DEFAULT_TUNE.duplicate()
	sim.movement.reset()
	sim.combat.reset()
	movement = sim.movement.values.duplicate()
	combat = sim.combat.values.duplicate()
	sim.party.variant = 0
	sim.party.glitch = 0
	sim.combat.preview = true
	rules["Arena toys"] = false
	rules.Overcharge = false
	sim.party.rules = rules.duplicate()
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


func standard(sim):
	return (
		sim.map == Room.ARENA and sim.rng.seed == Room.SEED
		and sim.party.rules == rules and not sim.party.variant and not sim.party.glitch
		and sim.tune == sim.DEFAULT_TUNE and sim.combat.preview
		and sim.movement.values == movement and sim.movement.disabled.is_empty()
		and sim.combat.values == combat and sim.combat.disabled.is_empty()
		and sensors == course and passed == crossings.size()
		and ticks * Recording.STRIDE == recording.data.size()
		and sim.players[0].pos == Recording.position(recording.data, ticks)
	)


func step(sim, mask):
	if verdict != "":
		return
	blocked &= mask
	mask &= ~blocked
	if ticks == 0 and mask == 0:
		return
	practice = practice or not standard(sim)
	ticks += 1
	sim.tick([mask], 1.0 / Room.HZ)
	recording.append_tick(sim.players[0], mask)
	resolve(sim.players[0], sim.bounds.y)
