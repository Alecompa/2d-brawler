extends RefCounted

# The center deck survives both collapses. Refill pads and the upper sign
# stay inside it. All timings below are 120 Hz simulation ticks.
const FLOOR_Y = 616
const SIGN_Y = 468
const EDGE = 272
const HALF = 120
const CARGO = Vector2(640, SIGN_Y - 28)
const BEAM_TOP = 536
var phase = "watch"
var age = 0
var duration = 96
var target = 640
var hits = 0
var fallen = 0
var struck = false
var hard = false


func setup(s):
	deck(s)
	s.scenery.props.clear()
	s.loot.clear()
	s.stations.clear()
	var p = s.players[0]
	p.pos = Vector2(408, FLOOR_Y)
	p.last_pos = p.pos
	p.home = p.pos
	p.gun = 0
	p.ammo = s.LOAD[0]
	for x in [364, 916]:
		s.loot.append({pos = Vector2(x, FLOOR_Y - 16), gun = 0, ammo = s.LOAD[0],
			wait = 0.0, fixed = true, gold = false})
	s.fixed_count = s.loot.size()


func deck(s):
	s.floors = [[EDGE, FLOOR_Y, 1280 - EDGE], [408, SIGN_Y, 872]]
	if fallen < 1:
		s.floors.append([0, FLOOR_Y, EDGE])
	if fallen < 2:
		s.floors.append([1280 - EDGE, FLOOR_Y, 1280])
	s.machines.rebuild(s)


func change(next, ticks):
	phase = next
	age = 0
	duration = ticks


func fraction():
	return minf(1, float(age) / duration)


func sweep_x():
	# The beam advances from the eye's mirrored side until the floor is full.
	return roundi(1280 * minf(1, age / 108.0))


func before_tick(_s):
	age += 1


func open(s):
	change("open", 320 if hard else 420)
	s.emit("roof_open", CARGO)


func charge(s):
	change("charge", 252 if hits == 1 else 204)
	s.emit("roof_charge", CARGO)


func hit(s, p, reason):
	s.kill(p)
	s.cause = reason


func from_right():
	return hits == 2


func after_tick(s):
	var p = s.players[0]
	if not p.alive:
		return
	# Allow dropping through the sign. Only the missing roof can give way.
	if p.pos.y >= FLOOR_Y and p.last_pos.y <= FLOOR_Y and (
		(fallen == 0 or p.pos.x >= EDGE) and (fallen < 2 or p.pos.x <= 1280 - EDGE)
	):
		p.pos.y = FLOOR_Y
		p.v.y = 0
		p.ground = true
		p.spent = false
	if struck:
		struck = false
		hits += 1
		s.emit("roof_stamp", CARGO)
		if hits == 3:
			change("down", 150)
			s.done = true
			s.winner = 0
		else:
			change("crack", 204)
		return
	if phase == "sweep" and p.pos.y > BEAM_TOP and (
		1280 - p.pos.x if from_right() else p.pos.x
	) <= sweep_x():
		hit(s, p, "Caught in the eye beam")
		return
	if age < duration:
		return
	match phase:
		"watch":
			if hits == 1:
				charge(s)
			else:
				target = roundi(p.pos.x)
				change("lock", 168 if not hits else 135)
				s.emit("roof_lock", Vector2(target, FLOOR_Y))
		"lock":
			change("strike", 20)
		"strike":
			s.emit("roof_paw", Vector2(target, FLOOR_Y))
			change("dent", 54)
			if absf(p.pos.x - target) <= HALF:
				hit(s, p, "Caught by the press")
		"dent":
			if hits == 2 or hard:
				charge(s)
			else:
				open(s)
		"charge":
			change("sweep", 174)
			s.emit("roof_beam", CARGO)
		"sweep":
			open(s)
		"open":
			change("watch", 96)
		"crack":
			fallen += 1
			deck(s)
			change("fall", 84)
			s.emit("roof_fall", Vector2(136 if fallen == 1 else 1144, FLOOR_Y))
		"fall":
			change("watch", 54)


func intercept(_s, shot):
	if phase != "open" or struck or shot.thrown or shot.owner != 0:
		return false
	var nearest = Geometry2D.get_closest_point_to_segment(CARGO, shot.last_pos, shot.pos)
	if nearest.distance_squared_to(CARGO) > 46 * 46:
		return false
	struck = true
	return true
