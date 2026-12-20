extends RefCounted

const Escapes = preload("res://code/gameplay/escapes.gd")
const VIOLET = Color("bc76ff")
const EMBER = Color("ff692f")


static func missile(g, shot, point):
	var d = shot.v.normalized()
	var ignition = shot.life > Escapes.ROCKET_LIFE - Escapes.IGNITION
	var flicker = int(g.clock_time * 32) % 3
	var tail = 6 if ignition else 11 + flicker
	for i in range(4, tail):
		var pos = (point - d * i).round()
		g.box(pos.x - 1, pos.y - 1, 3, 3, EMBER if i > 7 else g.GOLD)
		g.box(pos.x, pos.y, 1, 1, g.MILK if i < 7 else g.GOLD)
	if ignition:
		g.box(point.x - 1, point.y - 6, 2, 13, g.GOLD)
		g.box(point.x - 6, point.y - 1, 13, 2, g.MILK)
	else:
		for i in 3:
			var puff = (point - d * (tail + 3 + i * 4 + flicker)).round()
			g.box(puff.x, puff.y + (i % 2), 3 - i, 3 - i, Color(g.MILK, 0.65 - i * 0.15))
	g.draw_set_transform(point.round(), d.angle())
	g.stamp(
		["###......", "#cc#####.", "#wwwwccw#", "#ss#####.", "###......"], -4, -2, g.palette(EMBER)
	)
	g.draw_set_transform(Vector2.ZERO)


static func orb(g, shot, point, swap_ms):
	var target = (shot.target * 0.25).round()
	var blink = int(g.clock_time * 14) % 2 == 0
	var tint = g.MINT if blink and shot.life < 0.25 else VIOLET
	var radius = 7 + roundi(5 * minf(1, shot.life))
	for dx in [-1, 1]:
		for dy in [-1, 1]:
			var corner = target + Vector2(dx, dy) * radius
			g.box(corner.x - (3 if dx > 0 else 0), corner.y, 4, 1, tint)
			g.box(corner.x, corner.y - (3 if dy > 0 else 0), 1, 4, tint)
	if not shot.v.is_zero_approx():
		g.box(target.x - 2, target.y, 5, 1, g.MINT)
		g.box(target.x, target.y - 2, 1, 5, g.MINT)
		for i in 3:
			var p = (point - shot.v.normalized() * (7 + i * 4)).round()
			g.box(p.x, p.y, 3 - i, 2, VIOLET)
	g.weapon(point, shot.gun)
	g.box(point.x - 2, point.y - 1, 4, 2, g.COLORS[shot.owner])
	g.box(point.x - 1, point.y - 1, 1, 1, g.MILK)
	if shot.v.is_zero_approx():
		var length = roundi(16 * clampf(shot.life * 1000 / swap_ms, 0, 1))
		g.box(point.x - 8, point.y - 11, 16, 2, g.INK)
		g.box(point.x - 8, point.y - 11, length, 2, g.MINT)


static func portal(g, point, t):
	for i in 12:
		var ray = Vector2.RIGHT.rotated(i * TAU / 12)
		var pos = point + (ray * Vector2(12, 18) * (1 - t * 0.6)).round()
		g.box(pos.x - 1, pos.y - 1, 3, 3, g.MINT if i % 2 else VIOLET)
	if t < 0.45:
		g.box(point.x - 1, point.y - 11, 3, 22, g.MILK)
