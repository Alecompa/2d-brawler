extends RefCounted

# Skyhook's private works deck. All lengths are simulation units. The outer
# depots sit beyond the extreme edges of the magnet's locked footprint.
const DECK = 616
const LEFT_DEPOT = 72
const RIGHT_DEPOT = 1208
const HALF = 108
const REST = 248
const SLAM = 536
const LOW = 508
const HIGH = 376
const REACH = 268
const HIT = 44
var phase = "track"
var age = 0
var duration = 108
var x = 640.0
var y = float(REST)
var broken = 0
var second = false
var counter = ""
var last_hit = Vector2.ZERO
var struck = false
var hard = false


func setup(s, gun):
	s.floors = [[0, DECK, 1280]]
	s.machines.rebuild(s)
	s.scenery.props.clear()
	s.loot.clear()
	s.stations.clear()
	var p = s.players[0]
	p.pos = Vector2(360, DECK)
	p.last_pos = p.pos
	p.home = p.pos
	p.gun = gun
	p.ammo = s.LOAD[gun]
	for depot in [LEFT_DEPOT, RIGHT_DEPOT]:
		s.loot.append({pos = Vector2(depot, DECK - 16), gun = 0, ammo = s.LOAD[0],
			wait = 0.0, fixed = true, gold = false})
	s.fixed_count = s.loot.size()


func change(next, frames):
	phase = next
	age = 0
	duration = frames


func fraction():
	return minf(1, float(age) / duration)


func target(p):
	return clampf(p.pos.x, 268, 1012)


func latch():
	return Vector2(x, y - 28)


func platform(s):
	# The arm is a pair of one-way ledges with a clear lane for upward shots.
	s.machines.previous.clear()
	if phase != "open":
		if s.floors.size() > 1:
			s.floors.resize(1)
			s.machines.rebuild(s)
		return
	if s.floors.size() == 1:
		s.floors.append([x - REACH, LOW, x - 68])
		s.floors.append([x + 68, LOW, x + REACH])
		s.machines.rebuild(s)
	for i in [1, 2]:
		s.machines.previous[i] = s.floors[i].duplicate()
		s.floors[i][1] = y


func before_tick(s):
	age += 1
	var t = fraction()
	match phase:
		"track":
			x = move_toward(x, target(s.players[0]), 8.0)
		"drop":
			y = lerpf(REST, SLAM, t * t)
		"impact":
			y = roundf(lerpf(SLAM, LOW, smoothstep(0.35, 1.0, t)))
		"open":
			y = roundf(lerpf(LOW, HIGH, smoothstep(0.33, 0.75, t)))
		"retract", "broken":
			y = lerpf(last_hit.y + 28, REST, smoothstep(0.2, 1.0, t))
	platform(s)


func lock_on(s):
	x = target(s.players[0])
	change("warn", 102 if second else 135 if broken else 162)
	s.emit("crane_alarm", Vector2(x, y))


func after_tick(s):
	var p = s.players[0]
	# The continuous deck is solid. Down + jump only drops through the arms.
	if p.pos.y >= DECK:
		p.pos.y = DECK
		p.v.y = 0
		p.ground = true
		p.spent = false
	if not p.alive:
		return
	if struck:
		struck = false
		second = false
		broken += 1
		last_hit = latch()
		s.emit("crane_snap", last_hit)
		if broken == 2:
			change("down", 150)
			s.done = true
			s.winner = 0
		else:
			change("broken", 114)
		platform(s)
		return
	if age < duration:
		return
	match phase:
		"track":
			lock_on(s)
		"warn":
			change("drop", 21)
		"drop":
			change("impact", 24)
			s.emit("crane_slam", Vector2(x, DECK))
			if absf(p.pos.x - x) <= HALF:
				s.kill(p)
				s.cause = "Caught under the claw"
				return
		"impact":
			if (broken or hard) and not second:
				second = true
				last_hit = latch()
				change("retract", 54)
			else:
				change("open", 300 if hard else 360)
				platform(s)
				s.emit("crane_open", latch())
		"open":
			last_hit = latch()
			second = false
			change("retract", 72)
			platform(s)
		"retract", "broken":
			if second:
				lock_on(s)
			else:
				change("track", 78)


func intercept(s, shot):
	if phase != "open" or struck or shot.thrown or shot.owner != 0:
		return false
	var center = latch()
	var nearest = Geometry2D.get_closest_point_to_segment(center, shot.last_pos, shot.pos)
	if nearest.distance_squared_to(center) > HIT * HIT:
		return false
	struck = true
	var p = s.players[0]
	counter = "Arm ride" if p.ground and p.pos.y == y else "Up shot" if shot.v.y < 0 else "Air shot"
	return true
