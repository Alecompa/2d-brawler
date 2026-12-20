extends "res://assets/maps/concert.gd"


# Round to the nearest 120 Hz tick so snapshot float conversion and repeated
# additions of dt cannot put the display one beat behind the platform.
static func tick(time):
	return roundi(time * 120)


static func rising(i, time):
	return (i == MOVERS[0]) == ((tick(time) / BAR) % 2 == 0)


static func height(i, time):
	var phase = tick(time) % BAR
	var progress = smoothstep(3 * BEAT, BAR, phase)
	if not rising(i, time):
		progress = 1.0 - progress
	return Vector2(0, lerpf(MAP[7][1], MAP[8][1], progress)).y


# A descending cabinet can outrun gravity, especially in Moon Cats. Keep
# ignoring it until the rider clears its lip, preserving normal fall speed.
static func release(s, p):
	for i in MOVERS:
		var f = s.floors[i]
		if p.pos.x >= f[0] - 6 and p.pos.x <= f[2] + 6 and p.pos.y <= f[1]:
			p.drop = maxf(p.drop, 0.03)
