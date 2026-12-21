extends RefCounted

const Sprint = preload("res://assets/challenges/sunset_sprint.gd")
const Lava = preload("res://assets/challenges/floor_is_lava.gd")
const Delivery = preload("res://assets/challenges/delivery_cat.gd")
const Precision = preload("res://code/gameplay/challenges/precision.gd")
const ROOMS = [Sprint, Lava, Delivery] + Precision.ROOMS
const EXTRA_CUES = ["lava_burn", "courier_drop", "courier_tick", "courier_out"]
var carrying = false
var parcel = Vector2.ZERO
var last_parcel = Vector2.ZERO
var recover_at = 0
var drops = 0
var cue = ""


static func valid(room):
	if not room.valid() or room.SPLITS.size() != room.CUES.size():
		return false
	if room not in Precision.ROOMS and room.CUES.size() != room.sensors().size():
		return false
	if room != Sprint:
		for f in room.DECKS:
			if f[0] < 0 or f[0] >= f[2] or f[2] > 320 or f[1] < 0 or f[1] > 160:
				return false
	var last = 0
	var targets = room.TARGETS.duplicate()
	if room == Precision.Ballet:
		targets.reverse()
	for target in targets:
		if target <= last or target > room.LIMIT:
			return false
		last = target
	return true


func reset(s, room):
	carrying = false
	parcel = Delivery.PACKAGE * 4
	last_parcel = parcel
	recover_at = 0
	drops = 0
	cue = ""
	if room == Sprint:
		return
	s.floors = room.DECKS.map(func(f): return [f[0] * 4.0, f[1] * 4.0, f[2] * 4.0])
	if room == Lava:
		for i in Lava.LIFTS:
			s.machines.movers.append(i)
	s.machines.base = s.floors.duplicate(true)
	s.machines.rebuild(s)


func advance(s, run, mask):
	cue = ""
	var p = s.players[0]
	if run.room == Lava:
		# Normal carry and drawn_floor interpolate the same two simulation samples.
		for i in Lava.LIFTS:
			s.machines.previous[i] = s.floors[i].duplicate()
			s.floors[i][1] = snappedf(Lava.height(i, run.ticks) * 4, 1.0 / 256)
	elif run.room == Delivery:
		var belt = s.floors[Delivery.BELT]
		var dx = Delivery.BELT_SPEED * 4 / Delivery.HZ
		if p.ground and s.machines.on_floor(p.pos, belt):
			p.pos.x = minf(s.bounds.x - 16, p.pos.x + dx)
		last_parcel = parcel
		if carrying and (mask & ~p.prev) & (s.THROW | s.FIRE):
			carrying = false
			parcel = p.pos
			last_parcel = parcel
			recover_at = run.ticks + Delivery.RECOVERY
			drops += 1
			cue = "courier_drop"
		if not carrying and run.passed:
			if s.machines.on_floor(parcel, belt):
				parcel.x = minf(s.bounds.x - 24, parcel.x + dx)
			parcel.y = minf(parcel.y + 5, s.land_y(parcel, parcel + Vector2(0, 5)))
		if Delivery.LIMIT - run.ticks in [360, 240, 120, 60] and not cue:
			cue = "courier_tick"


func can_progress(run, p):
	if run.room != Delivery or not run.passed or carrying:
		return true
	if run.ticks >= recover_at and absf(p.pos.x - parcel.x) <= 56 and absf(p.pos.y - parcel.y) <= 64:
		carrying = true
		cue = "courier_box"
		return true
	return false
