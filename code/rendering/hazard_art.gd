extends RefCounted

const SOAP = Color("82ecff")
const PEARL = Color("fc99ff")


static func bead(g, pos, s):
	for i in 3:
		var dot = pos - (s.v.normalized() * (7 + i * 4)).round()
		g.box(dot.x, dot.y + roundi(sin(i + g.clock_time * 15) * 2), 2, 2, PEARL if i % 2 else SOAP)
	g.stamp(
		["..ccc..", ".cww.c.", "cw...sc", "c....sc", "c...ssc", ".csssc.", "..ccc.."],
		pos.x - 3,
		pos.y - 3,
		g.palette(SOAP)
	)


static func shell(g, pos, p):
	var t = g.clock_time
	var center = pos + Vector2(roundi(sin(t * 12) * (1 + p.wiggles)), 0)
	# Symmetric pixel runs with a shifting pink rim and two specular glints.
	var radius = 12 - p.wiggles
	for y in range(-radius, radius + 1):
		var x = roundi(sqrt(radius * radius - y * y))
		var inside = roundi(sqrt(maxi(0, (radius - 1) * (radius - 1) - y * y)))
		var edge = maxi(1, x - inside)
		if abs(y) == radius:
			continue
		g.box(center.x - x, center.y + y, x * 2 + 1, 1, Color(SOAP, 0.14))
		g.box(center.x - x, center.y + y, edge, 1, SOAP if y < 5 else PEARL)
		g.box(center.x + x - edge + 1, center.y + y, edge, 1, PEARL if y > 0 else g.MILK)
	for side in [-1, 1]:
		g.box(center.x - 4, center.y + side * radius, 9, 1, PEARL if side == 1 else SOAP)
	g.stamp(
		["..www", ".ww..", "ww...", "w...."],
		center.x - radius + 3,
		center.y - radius + 2,
		g.palette(SOAP)
	)
	g.box(center.x + radius - 3, center.y + 2, 1, 3, g.MILK)
	for i in 3:
		g.box(center.x + i * 4 - 5, center.y - radius - 5, 4, 4, g.INK)
		g.box(center.x + i * 4 - 4, center.y - radius - 4, 2, 2, g.GOLD if i < p.wiggles else SOAP)


static func fish(g, sim, s, pos):
	var tick = int(g.clock_time * 16)
	if s.banks == 0:
		g.weapon(pos, s.gun, s.v.normalized())
		g.box(pos.x - 3, pos.y - 6, 2, 2, g.GOLD)
		return
	var plates = sim.Combat.Hazards.circuit(sim, s)
	var ratio = clampf(s.life * 1000 / sim.combat.values["Shock ms"], 0, 1)
	var color = g.GOLD if ratio > 0.34 else g.PINK
	for f in plates:
		var x = roundi(f[0] * 0.25)
		var y = roundi(f[1] * 0.25)
		var right = roundi(f[2] * 0.25)
		g.box(x, y, right - x, 2, color)
		for j in range(x, right - 5, 6):
			var h = 1 + ((j * 7 + tick * 13) % 5)
			g.draw_line(Vector2(j, y), Vector2(j + 3, y - h), g.MILK, 1)
			g.draw_line(Vector2(j + 3, y - h), Vector2(j + 6, y), color, 1)
		if f != plates[0]:
			var end = Vector2((x + right) / 2, y)
			for k in range(1, 18):
				var dot = pos.lerp(end, fmod((k + tick * 0.4) / 18, 1)).round()
				g.box(dot.x, dot.y, 2, 1, color)
	g.weapon(pos - Vector2(0, 6 + tick % 2), s.gun)
	g.box(pos.x - 10, pos.y - 15, 21, 4, g.INK)
	g.box(pos.x - 9, pos.y - 14, roundi(19 * ratio), 2, color)
