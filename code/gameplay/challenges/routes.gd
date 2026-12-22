extends RefCounted

const Sprint = preload("res://assets/challenges/sunset_sprint.gd")
const Lava = preload("res://assets/challenges/floor_is_lava.gd")
const Delivery = preload("res://assets/challenges/delivery_cat.gd")
const Precision = preload("res://code/gameplay/challenges/precision.gd")
const Rivals = preload("res://code/gameplay/challenges/rivals.gd")
const SprintAlt = preload("res://assets/challenges/sunset_sprint_2.gd")
const LavaAlt = preload("res://assets/challenges/floor_is_lava_2.gd")
const DeliveryAlt = preload("res://assets/challenges/delivery_cat_2.gd")
const SprintFinal = preload("res://assets/challenges/sunset_sprint_3.gd")
const LavaFinal = preload("res://assets/challenges/floor_is_lava_3.gd")
const DeliveryFinal = preload("res://assets/challenges/delivery_cat_3.gd")
const ROOMS = [Sprint, Lava, Delivery] + Precision.ROOMS + Rivals.ROOMS
const ALTS = [SprintAlt, LavaAlt, DeliveryAlt] + Precision.ALTS + Rivals.ALTS
const FINALS = [SprintFinal, LavaFinal, DeliveryFinal] + Precision.FINALS + Rivals.FINALS
const EXTRA_CUES = ["lava_burn", "courier_drop", "courier_tick", "courier_out"]
var carrying = false
var parcel = Vector2.ZERO
var last_parcel = Vector2.ZERO
var recover_at = 0
var drops = 0
var cue = ""


static func kind(room):
	var i = ALTS.find(room)
	if i < 0:
		i = FINALS.find(room)
	return ROOMS[i] if i >= 0 else room


static func level(room):
	return 2 if room in ALTS else 3 if room in FINALS else 1


static func valid(room):
	if not room.valid() or room.SPLITS.size() != room.CUES.size():
		return false
	if kind(room) in [Sprint, Lava, Delivery] and room.CUES.size() != room.sensors().size():
		return false
	if kind(room) != Sprint:
		for f in room.DECKS:
			if f[0] < 0 or f[0] >= f[2] or f[2] > 320 or f[1] < 0 or f[1] > 160:
				return false
	var last = 0
	var targets = room.TARGETS.duplicate()
	if kind(room) == Precision.Ballet:
		targets.reverse()
	for target in targets:
		if target <= last or target > room.LIMIT:
			return false
		last = target
	return true


func reset(s, room):
	carrying = false
	parcel = room.PACKAGE * 4 if kind(room) == Delivery else Vector2.ZERO
	last_parcel = parcel
	recover_at = 0
	drops = 0
	cue = ""
	if kind(room) == Sprint:
		return
	s.floors = room.DECKS.map(func(f): return [f[0] * 4.0, f[1] * 4.0, f[2] * 4.0])
	if kind(room) == Lava:
		for i in room.LIFTS:
			s.machines.movers.append(i)
	s.machines.base = s.floors.duplicate(true)
	s.machines.rebuild(s)


func advance(s, run, mask):
	cue = ""
	var p = s.players[0]
	var room = run.room
	if kind(room) == Lava:
		# Normal carry and drawn_floor interpolate the same two simulation samples.
		for i in room.LIFTS:
			s.machines.previous[i] = s.floors[i].duplicate()
			s.floors[i][1] = snappedf(room.height(i, run.ticks) * 4, 1.0 / 256)
	elif kind(room) == Delivery:
		var belt = s.floors[room.BELT]
		var dx = room.BELT_SPEED * 4 / room.HZ
		if p.ground and s.machines.on_floor(p.pos, belt):
			p.pos.x = minf(s.bounds.x - 16, p.pos.x + dx)
		last_parcel = parcel
		if carrying and (mask & ~p.prev) & (s.THROW | s.FIRE):
			carrying = false
			parcel = p.pos
			last_parcel = parcel
			recover_at = run.ticks + room.RECOVERY
			drops += 1
			cue = "courier_drop"
		if not carrying and run.passed:
			if s.machines.on_floor(parcel, belt):
				parcel.x = minf(s.bounds.x - 24, parcel.x + dx)
			parcel.y = minf(parcel.y + 5, s.land_y(parcel, parcel + Vector2(0, 5)))
		if room.LIMIT - run.ticks in [360, 240, 120, 60] and not cue:
			cue = "courier_tick"


func can_progress(run, p):
	if kind(run.room) != Delivery or not run.passed or carrying:
		return true
	if run.ticks >= recover_at and absf(p.pos.x - parcel.x) <= 56 and absf(p.pos.y - parcel.y) <= 64:
		carrying = true
		cue = "courier_box"
		return true
	return false
