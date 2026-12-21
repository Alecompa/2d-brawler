extends "res://assets/maps/eruption.gd"

const V = preload("res://assets/maps/variants.gd")


# Every projectile can be reconstructed from the existing machinery clock.
static func phase(time):
	return roundi(time * 120) % roundi(V.PERIOD * 120)


static func point(wave, age, side):
	var u = clampf(float(age) / wave.flight, 0, 1)
	var end = wave.impact - Vector2(0, RADIUS)
	var pos = ORIGIN.lerp(end, u)
	pos.y -= 4 * wave.arch * u * (1 - u)
	if side:
		pos.x = 1280 - pos.x
	return pos


static func pool(wave, side):
	var end = point(wave, wave.flight, side)
	return Rect2(end.x - 44, end.y + RADIUS - 12, 88, 12)


static func interact(s, p, predict):
	if predict or not s.machines.enabled:
		return
	var t = phase(s.machines.time)
	var box = s.hurtbox(p)
	for wave in WAVES:
		var age = t - wave.start
		if age < 0 or age >= wave.flight + SPLASH:
			continue
		for side in 2:
			if age >= wave.flight:
				if pool(wave, side).intersects(box):
					s.kill(p)
					return
			else:
				var pos = point(wave, age, side)
				var closest = pos.clamp(box.position, box.end)
				if closest.distance_squared_to(pos) < RADIUS * RADIUS:
					s.kill(p)
					return


static func evade(s, p):
	var t = phase(s.machines.time)
	if not s.machines.enabled or t < CUE or not p.ground:
		return 0
	var left = p.pos.x < 640
	var x = p.pos.x if left else 1280 - p.pos.x
	# Step off the inner ledge onto the safe centre of the raft. On the
	# lower shelf, run outwards to clear the second flight and its splash.
	var first = WAVES[0]
	var second = WAVES[1]
	if (
		t < first.start + first.flight + SPLASH and x >= 348 and x < 565
		and p.pos.y >= 308 and p.pos.y <= 544
	):
		return s.RIGHT if left else s.LEFT
	if t < second.start + second.flight + SPLASH and p.pos.y == 440 and x > 118:
		return s.LEFT if left else s.RIGHT
	return 0
