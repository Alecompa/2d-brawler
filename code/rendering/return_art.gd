extends RefCounted

const Combat = preload("res://code/gameplay/combat.gd")
const Sprites = preload("res://assets/art/sprites.gd")


static func held(g, p, pos):
	var d = p.face
	# Point the rim toward the guarded side even when aiming up.
	var anchor = pos + Vector2((9 if p.slide > 0 else 8) * d, -3 if p.slide > 0 else -6)
	g.draw_set_transform(anchor, 0, Vector2(d, 1))
	if p.gun == Combat.LID:
		g.stamp(Sprites.RIM, -2, -6, g.palette(g.PALETTE[1]))
	elif p.aim.y < 0:
		g.stamp(Sprites.BLADE_TURN, -5, -10, g.palette(g.GOLD))
	else:
		g.draw_set_transform(anchor + Vector2(d, -4), 0, Vector2(d, -1))
		g.stamp(Sprites.BOOMERANG, -6, -6, g.palette(g.GOLD))
		g.draw_set_transform(anchor, 0, Vector2(d, 1))
	g.stamp([".##.", "#wc#", ".##."], -5, 0 if p.slide > 0 else -1, g.palette(g.COLORS[p.id]))
	g.draw_set_transform(Vector2.ZERO)


static func blade(g, shot, point):
	var reversing = shot.get("banks", 0) != 0
	var color = g.PINK if reversing else g.GOLD
	var paused = shot.v.is_zero_approx()
	var frame = int(g.clock_time * 24)
	var d = shot.v.normalized()
	if paused:
		# Contracting sparks pin the turn to one spot before the launch.
		for i in 4:
			var ray = Vector2.RIGHT.rotated(g.clock_time * 9 + i * PI / 2)
			var mark = point + (ray * (9 + frame % 3)).round()
			g.box(mark.x - 1, mark.y, 3, 1, g.GOLD)
			g.box(mark.x, mark.y - 1, 1, 3, g.MILK)
	else:
		# The second leg has a forked wake and a two-chevron warning.
		var r = d.orthogonal()
		for side in [-1, 1]:
			var edge = point + (r * side * 3).round()
			var end = edge - (d * (13 if side == -1 else 10)).round()
			g.draw_line(edge, end, Color(color, 0.65))
			var spark = end - (d * (2 + frame % 3)).round()
			g.box(spark.x, spark.y, 2, 1, g.MILK)
			if reversing:
				for distance in [7, 12]:
					var tip = point - (d * distance).round()
					g.draw_line(
						tip,
						tip + ((r * side - d) * 3).round(),
						g.PINK if distance == 12 else g.MILK
					)
	var quarter = frame / 2 % 4
	var angle = quarter * PI / 2
	g.draw_set_transform(
		point + [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN][quarter],
		angle,
		Vector2.ONE
	)
	var pixels = Sprites.BOOMERANG if frame % 2 == 0 else Sprites.BLADE_TURN
	g.stamp(pixels, -8, -4 if frame % 2 == 0 else -6, g.palette(color))
	g.draw_set_transform(Vector2.ZERO)


static func disc(g, shot, point):
	var frame = int(g.clock_time * 18) % 4
	var d = shot.v.normalized()
	for side in [-1, 1]:
		var edge = point + (d.orthogonal() * side * 2).round()
		g.draw_line(edge - (d * 14).round(), edge, g.PALETTE[1])
	g.draw_set_transform(point, 0, Vector2(1, 1 if frame < 2 else -1))
	g.stamp(
		Sprites.LID if frame % 2 == 0 else Sprites.LID_EDGE,
		-6,
		-5 if frame % 2 == 0 else -3,
		g.palette(g.PALETTE[1])
	)
	g.draw_set_transform(Vector2.ZERO)


static func contact(g, p, ring, t):
	var d = ring.outgoing.normalized()
	var r = d.orthogonal()
	if ring.kind == "return":
		for side in [-1, 1]:
			for i in 5:
				var a = d.rotated((0.55 + i * 0.49) * side)
				var mark = p + (a * roundi(7 + 7 * t)).round()
				g.box(mark.x, mark.y, 2 if t < 0.44 else 1, 1, g.GOLD if i % 2 else g.MILK)
		return
	# Hold the bright edge of a blocked hit on the side facing the shot.
	for i in range(-2, 3):
		var ray = d.rotated(i * 0.52)
		var a = p + (ray * roundi(2 + t * 13)).round()
		var b = p + (ray * roundi(6 + t * 9)).round()
		g.draw_line(a, b, g.MILK if i % 2 == 0 else g.PALETTE[1])
		g.box(b.x - 1, b.y - 1, 2, 2, g.PALETTE[1])
	if t < 0.5:
		g.draw_line(p + r * 6, p - r * 6, g.MILK)
		g.draw_line(p - d * 3, p + d * 3, g.MILK)
