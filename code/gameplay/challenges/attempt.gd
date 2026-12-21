extends RefCounted

const Recording = preload("res://code/gameplay/challenges/recording.gd")
const Room = Recording.Room
# Collision uses simulation units. Players store their feet, sensors use centres.
const BODY = Vector2(16, 24)
const Routes = preload("res://code/gameplay/challenges/routes.gd")
const Precision = Routes.Precision
const Rivals = preload("res://code/gameplay/challenges/rivals.gd")
var rivals
var kind
var precision
var route = Routes.new()
var room
var course
var sensors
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


func _init(definition = Room):
	room = definition
	kind = Routes.kind(room)
	course = []
	if kind not in Precision.ROOMS and kind not in Rivals.ROOMS:
		course = room.sensors().map(func(rect): return Rect2(rect.position * 4, rect.size * 4))
	sensors = course.duplicate()


static func time_text(value, definition = Room):
	@warning_ignore("integer_division")
	var hundredths = (value * 100 + (0 if Routes.kind(definition) == Precision.Ballet else Room.HZ - 1)) / Room.HZ
	@warning_ignore("integer_division")
	return "%d.%02d" % [hundredths / 100, hundredths % 100]


static func medal(value, definition = Room):
	for i in definition.TARGETS.size():
		if better(value, definition.TARGETS[i], definition) or value == definition.TARGETS[i]:
			return definition.MEDALS[i]
	return "Clear"


static func better(a, b, definition):
	return a > b if Routes.kind(definition) == Precision.Ballet else a < b


func reset(sim, held):
	recording = Recording.new()
	recording.limit = room.LIMIT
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
	var seats = 4 if kind in Rivals.ROOMS else 2 if kind == Precision.Sender else 1
	sim.start(seats, room.SEED, room.ARENA)
	route.reset(sim, room)
	sim.loot.clear()
	sim.stations.clear()
	sim.fixed_count = 0
	sim.scenery.props.clear()
	sim.scenery.power_cells.clear()
	var p = sim.players[0]
	p.pos = room.SPAWN * 4
	p.last_pos = p.pos
	p.home = p.pos
	p.buffer = -1.0
	if kind in Rivals.ROOMS:
		rivals = Rivals.new()
		rivals.setup(sim, room)
	elif kind in Precision.ROOMS:
		precision = Precision.new()
		precision.setup(sim, room)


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
	if kind == Routes.Lava and p.pos.y >= room.LAVA * 4:
		verdict = "Lava!"
	elif p.pos.y > bottom:
		verdict = "Fell off"
	elif not p.alive:
		verdict = "Knocked out"
	else:
		var offset = Vector2(0, BODY.y)
		var previous = 0.0
		# Only the next sensor can count. An earlier contact with a later
		# sensor is a miss. Equal fractions credit both in route order.
		while passed < sensors.size() and route.can_progress(self, p):
			var t = contact(p.last_pos - offset, p.pos - offset, sensors[passed])
			# A dropped box can ride the conveyor past a timing line.
			# Catch up at most one split per tick after the runner retrieves it.
			if room == Routes.Delivery and passed in [1, 2] and p.pos.x >= sensors[passed].position.x:
				t = 0.0
			if t == INF or t < previous:
				break
			previous = t
			crossings.append(ticks)
			passed += 1
			if kind == Routes.Delivery:
				route.carrying = true
				break
		if passed == sensors.size():
			verdict = "Clear"
		elif ticks >= room.LIMIT:
			verdict = "Fuse out" if kind == Routes.Delivery else "Time up"


func standard(sim):
	return (
		sim.map == room.ARENA and sim.rng.seed == room.SEED
		and sim.party.rules == rules and not sim.party.variant and not sim.party.glitch
		and sim.tune == sim.DEFAULT_TUNE and sim.combat.preview
		and sim.movement.values == movement and sim.movement.disabled.is_empty()
		and sim.combat.values == combat and sim.combat.disabled.is_empty()
		and sensors == course and passed == crossings.size()
		and ticks * Recording.STRIDE == recording.data.size()
		and sim.players[0].pos == Recording.position(recording.data, ticks, room)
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
	var last = sim.players[0].pos
	var inputs = [mask]
	if rivals:
		inputs = rivals.inputs(sim, self, mask)
	elif precision:
		inputs = precision.inputs(sim, self, mask)
	else:
		route.advance(sim, self, mask)
	sim.tick(inputs, 1.0 / room.HZ)
	sim.players[0].last_pos = last
	recording.append_tick(sim.players[0], mask)
	if rivals:
		rivals.resolve(sim, self)
	elif precision:
		precision.resolve(sim, self)
	else:
		resolve(sim.players[0], sim.bounds.y)
