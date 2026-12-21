extends RefCounted

const PULSE = Color("ff508c")
const FIELD = Color("85ff77")
const Escapes = preload("res://code/gameplay/escapes.gd")


static func passive(g, center, reach):
	# A sparse ring shows the actual automatic range without hiding nearby shots.
	for i in 12:
		var ray = Vector2.RIGHT.rotated(i * TAU / 12 + g.clock_time * 0.65)
		var dot = center + (ray * reach * 0.25).round()
		g.box(dot.x, dot.y, 1, 1, g.MINT if i % 2 else PULSE)


static func link(g, start, end, progress):
	for i in 6:
		var t = fposmod(progress * 1.7 + i / 6.0, 1.0)
		var dot = end.lerp(start, t).round()
		g.box(
			dot.x,
			dot.y + (i % 2 * 2 - 1) * roundi(3 * (1 - progress)),
			2,
			1,
			g.MILK if i % 2 else PULSE
		)
	var bar = start - Vector2(9, 18)
	g.box(bar.x - 1, bar.y - 1, 20, 4, g.INK)
	g.box(bar.x, bar.y, roundi(18 * progress), 2, g.GOLD if progress > 0.72 else PULSE)


static func charging(g, sim, p, feet):
	var ball = p.gun == sim.Combat.BALL
	var blade = p.gun == sim.Combat.BOOMERANG
	var tint = g.GOLD if blade else g.MINT if ball else FIELD
	var bar = feet - Vector2(9, 24)
	g.box(bar.x - 1, bar.y - 1, 20, 4, g.INK)
	g.box(bar.x, bar.y, roundi(p.wind * 18), 2, g.MILK if p.wind >= 1 else tint)
	var center = feet - Vector2(0, 3 if p.slide > 0 else 6)
	var clock = g.clock_time
	if blade:
		var origin = sim.Combat.Gear.center(p)
		var pin = (sim.Combat.ReturnFire.endpoint(sim, origin, p.aim, p.wind) * 0.25).round()
		for i in range(1, 10):
			var t = fposmod(i * 0.1 + clock * 0.5, 1)
			var dot = center.lerp(pin, t).round()
			g.box(dot.x, dot.y, 1, 1, g.GOLD)
		# The amber outbound line curls back into a pink arrow at the true turn.
		g.draw_set_transform(pin, p.aim.angle())
		g.stamp(["ggggg..", ".....g.", "......w", "..p..p.", ".pppp..", "..p...."],
			-6, -3, {"g": g.GOLD, "p": g.PINK, "w": g.MILK})
		g.draw_set_transform(Vector2.ZERO)
		return
	if ball:
		var target = Escapes.destination(sim, sim.Combat.Gear.center(p), p.aim, p.wind)
		var pin = (target * 0.25).round()
		for i in range(1, 9):
			var dot = center.lerp(pin, fmod(i * 0.11 + clock * 0.7, 1.0)).round()
			g.box(dot.x, dot.y, 1, 1, g.MINT)
		g.stamp(
			[
				"ccc...ccc",
				"c.......c",
				"c...w...c",
				"...www...",
				"c...w...c",
				"c.......c",
				"ccc...ccc"
			],
			pin.x - 4,
			pin.y - 3,
			g.palette(tint)
		)
		return
	var count = 0
	for shot in sim.shots:
		if shot.get("field", -1) == p.id:
			count += 1
	for i in sim.Combat.Gear.CAPACITY:
		g.box(bar.x + i * 3, bar.y + 3, 2, 2, g.MILK if i < count else g.INK)
	var core = (center + p.aim * 19).round()
	var reach = sim.Combat.Gear.field_reach(sim.combat, p.wind) * 0.25
	for i in 12:
		var t = 1 - fmod(i * 0.32 + clock * 1.7, 1.0)
		var ray = p.aim.rotated(sin(i * 3.8) * 0.37)
		var dot = (core + ray * t * (reach - 19)).round()
		g.draw_line(dot, dot + (ray * 4).round(), FIELD if i % 2 else g.MINT, 1)
	for i in 16:
		var dir = Vector2.RIGHT.rotated(i * TAU / 16 + clock * 6)
		var dot = (core + dir * (4 + 5 * p.wind)).round()
		g.box(dot.x - 1, dot.y - 1, 2, 2, FIELD if i % 4 else g.MILK)
	g.stamp(
		[".ccc.", "c###c", "c#w#c", "c###c", ".ccc."], core.x - 2, core.y - 2, g.palette(g.MINT)
	)


static func contact(g, ring, t):
	var start = (ring.p * 0.25).round()
	if ring.kind == "burst":
		for i in 13:
			var dir = ring.outgoing.rotated((i - 6) * 0.072)
			var pos = (start + dir * (14 + t * 40)).round()
			g.box(pos.x, pos.y, 2, 2, FIELD if i % 3 else g.MILK)
		return
	for i in 36:
		var ray = Vector2.RIGHT.rotated(i * TAU / 36 + t * 0.25)
		var pulse = start + (ray * ring.radius * 0.25 * (1 - t)).round()
		g.box(pulse.x, pulse.y, 2, 1, PULSE if i % 2 else g.MINT)
	if ring.end == ring.p:
		return
	var end = (ring.end * 0.25).round()
	var along = start.direction_to(end)
	var normal = along.orthogonal()
	for side in [-1, 1]:
		var last = start + along * 9
		for i in 16:
			var f = (i + 1) / 16.0
			var wave = 2 + sin(f * TAU * 3 + t * TAU) * 2
			var point = (start.lerp(end, f) + normal * side * wave * (1 - t)).round()
			g.draw_line(last, point, g.MINT if side < 0 else PULSE, 1)
			last = point
	if ring.gun >= 0:
		g.weapon(end.lerp(start, t), ring.gun)
