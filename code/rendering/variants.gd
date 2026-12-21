extends RefCounted

const Eruption = preload("res://code/rendering/eruption.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const V = preload("res://assets/maps/variants.gd")
const Rules = preload("res://code/gameplay/variants.gd")
const ICE = Color("c9faff")
const LAVA = Color("ff5321")
const BLUE = Color("469df5")


static func atmosphere(g, s):
	var t = g.clock_time
	match s.map:
		Maps.RAIN:
			g.box(0, 0, 320, 180, Color("08265699"))
			for j in 122:
				var y = posmod(61 * j + int(t * (105 + 7 * (j % 7))), 188)
				var x = posmod(43 * j - y / 3, 322)
				for k in 2:
					g.box(x - k, y + 3 * k, 1, 3, Color("a6f2ff63"))
		Maps.SNOW:
			g.box(0, 0, 320, 180, Color("419bdd73"))
			for j in 130:
				var x = posmod(j * 47 + int(6 * sin(t + j) - 6 * t), 322)
				var y = posmod(j * 67 + int(t * (12 + j % 19)), 185)
				g.box(x, y, 1 + j % 2, 1 + j % 2, Color("efffffbd"))
		Maps.ERUPTION:
			g.box(0, 0, 320, 180, Color("9b12113d"))
			var high = Rules.rise(s.machines.time)
			for j in 56:
				var y = posmod(29 * j + int(t * (25 + j % 34)), 160)
				var x = 160 + roundi((1 + y * 0.02) * (j - 28) + 4 * sin(t + j))
				g.box(x, 161 - y, 1, 2 + high * 3, g.GOLD if j % 3 else LAVA)
		Maps.DARK:
			g.box(0, 0, 320, 180, Color("03031bc9"))
			for j in 90:
				var x = posmod(37 * j, 320)
				var y = posmod(19 * j, 175)
				g.box(x, y, 1, 1, Color(ICE, 0.5 + 0.4 * sin(t + j)))


static func detail(g, s):
	match s.map:
		Maps.RAIN:
			drains(g, s)
		Maps.SNOW:
			snow(g, s)
		Maps.ERUPTION:
			Eruption.paint(g, s)
		Maps.DARK:
			outage(g, s)


static func drains(g, s):
	if not s.machines.enabled:
		return
	var t = s.machines.time
	for i in V.FALLS.size():
		var jet = V.FALLS[i]
		var side = 1 if i == 0 else -1
		var lip = roundi((jet.position.x if i == 0 else jet.end.x) / 4.0)
		var y = roundi(jet.position.y / 4.0)
		var bottom = roundi(jet.end.y / 4.0)
		var w = roundi(jet.size.x / 4.0)
		var x = roundi(jet.position.x / 4.0)
		# Water curls off the lip in staggered strands, then breaks into spray.
		g.box(lip - (10 if side > 0 else 0), y - 1, 10, 2, ICE)
		for j in w:
			var u = j / float(w)
			var px = lip + side * j - int(side < 0)
			var top = y + roundi(7 * u * u)
			var deep = Color("196bc9bd") if j % 4 < 2 else Color("35bcdab5")
			g.box(px, top, 1, bottom - top, deep)
			g.box(px, top - 1, 1, 2, ICE)
			var dy = posmod(roundi(t * (64 + j % 5 * 6)) + j * 13, bottom - top)
			g.box(px, top + dy, 1, mini(6, bottom - top - dy), Color("89f9ffe6"))
			if j % 5 == 0:
				g.box(px, top + 1, 1, bottom - top - 1, Color("49e2ff99"))
		for j in 9:
			var px = x - 2 + 2 * j
			var h = roundi(2 + sin(t * 15 + i + j * 4))
			g.box(px, bottom - h, 5, h, Color("9bf3ff"))
			g.box(px, bottom - h, 3, 1, g.MILK)
		for j in 12:
			var age = fposmod(t * 2.7 + j * 0.37, 1.0)
			var dx = (5 + age * (6 + j % 5)) * (1 if j % 2 else -1)
			var dy = (13 + j % 6) * age * (1 - age)
			g.box(x + w * 0.5 + dx, bottom - dy - 1, 1, 1, ICE)


static func snow(g, s):
	var m = s.machines
	for i in s.floors.size():
		var f = m.drawn_floor(s, i, g.game.render_fraction())
		var x = roundi(f[0] / 4.0)
		var y = roundi(f[1] / 4.0)
		var w = roundi((f[2] - f[0]) / 4.0)
		if m.missing(i):
			for j in range(0, w, 5):
				var fall = roundi(pow(4 - m.timers[i], 2) * 160)
				if fall < 44:
					g.box(x + j, y + fall + j % 7, 4, 3, ICE)
				if m.timers[i] < 1:
					g.box(x + j, y, 2, 1, g.MINT)
			continue
		g.box(x, y, w, 3, ICE)
		g.box(x, y + 3, w, 1, BLUE)
		for j in range(2, w - 3, 7):
			g.box(x + j, y + 3, 2, 2 + j % 5, ICE)
		if i == V.BRIDGE and m.timers.has(i):
			for j in range(3, w - 4, 11):
				for k in 5:
					g.box(x + j + k / 2, y + k, 2, 1, g.INK)
			g.box(x, y + 6, w * (-m.timers[i] / 0.9), 2, g.GOLD)


static func outage(g, s):
	var m = s.machines
	var t = Rules.phase(m.time)
	var target = V.LANES[int(Rules.reverse(m.time))]
	for j in 80:
		var a = j * TAU / 80
		var side = 9 if cos(a) < 0 else 10
		var c = BLUE if not m.missing(side) else Color("313559")
		if side == target and t > 1.5 and t < V.OUTAGE:
			c = g.GOLD if j % 2 else g.PINK
		g.box(159 + 37 * cos(a), 99 + 24 * sin(a), 2, 2, c)
	for i in V.LANES:
		var x = s.floors[i][0] / 4
		if m.missing(i):
			for j in range(0, 95, 6):
				g.box(x + j, 131, 3, 1, Color("7a678a") if m.timers[i] > 1 else g.MINT)
		elif i == target and t > 1.5 and t < V.OUTAGE:
			g.box(x, 131, 95, 2, g.PINK)
			g.box(x, 133, 95 * (V.OUTAGE - t) / 1.5, 2, g.GOLD)
			for j in [14, 47, 80]:
				g.label("!", x + j, 121, g.GOLD, 2, true)
