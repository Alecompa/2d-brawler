extends RefCounted

const V = preload("res://assets/maps/variants.gd")
# Keep an exact impact tick from slipping a frame through clock roundoff.
const EPSILON = 0.000001


# Alternate the first strike on each pass. The machinery snapshot already
# carries the clock and the two repair timers.
static func phase(time):
	return fposmod(time + EPSILON, V.ORBIT_PERIOD)


static func deadline(time, side):
	var first = floori((time + EPSILON) / V.ORBIT_PERIOD) % 2
	return V.IMPACTS[side ^ first]


static func target(side):
	var f = V.DARK[V.LANES[side]]
	return Vector2((f[0] + f[2]) * 0.5, f[1])


# A rock leaves the background through the gap between the upper decks.
# Perspective pushes the last part of the track out towards the bridge.
static func position(side, remaining):
	var u = clampf(1.0 - remaining / V.FLIGHT, 0, 1)
	var end = target(side) - Vector2(0, V.ROCK_RADIUS)
	var start_x = 680 if side == 0 else 600
	return Vector2(lerpf(start_x, end.x, u * u * u), lerpf(266, end.y, u))


static func radius(remaining):
	var u = clampf(1.0 - remaining / V.FLIGHT, 0, 1)
	return lerpf(7, V.ROCK_RADIUS, u * u)


static func advance(s, dt, predict):
	var m = s.machines
	for side in 2:
		var remaining = deadline(m.time, side) - phase(m.time)
		if remaining <= -dt or remaining > V.FLIGHT or m.missing(V.LANES[side]):
			continue
		var ledge = V.LANES[side]
		var f = s.floors[ledge]
		var rock = position(side, remaining)
		var r = radius(remaining)
		if not predict:
			for p in s.players:
				if not p.alive:
					continue
				# Riders go down with the deck at impact. A jumping cat can
				# still collide with the incoming rock above the bridge.
				if p.ground and p.pos.y == f[1] and p.pos.x >= f[0] and p.pos.x <= f[2]:
					if remaining <= 0:
						s.kill(p)
					continue
				var body = s.hurtbox(p)
				if rock.distance_squared_to(rock.clamp(body.position, body.end)) < r * r:
					s.kill(p)
		if remaining <= 0:
			m.collapse(s, ledge)


static func evade(s, p):
	var m = s.machines
	if not m.enabled or not p.ground:
		return 0
	for side in 2:
		var remaining = deadline(m.time, side) - phase(m.time)
		if remaining > 0 and remaining <= V.WARNING and m.on_floor(p.pos, s.floors[V.LANES[side]]):
			return s.LEFT if side == 0 else s.RIGHT
	return 0
