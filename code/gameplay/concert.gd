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


static func phase(time):
	return tick(time) % CYCLE


static func interact(s, p, predict):
	if p.drop > 0:
		release(s, p)
	var now = phase(s.machines.time)
	if predict or now < FIRE or now >= END:
		return
	for jet in JETS:
		if jet.intersects(s.hurtbox(p)):
			s.kill(p)
			return


# Choose the closest exit on the continuous dance floor. Keep the bot
# steering through the warning, including its braking distance.
static func evade(s, p):
	var now = phase(s.machines.time)
	if not s.machines.enabled or now < CUE or now >= END or p.pos.y < JETS[0].position.y:
		return 0
	for jet in JETS:
		var dx = p.pos.x - jet.get_center().x
		if abs(dx) <= jet.size.x * 0.5 + 65:
			return s.LEFT if dx < 0 else s.RIGHT
	return 0
