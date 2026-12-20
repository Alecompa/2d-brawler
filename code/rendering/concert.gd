extends RefCounted

const Score = preload("res://code/gameplay/concert.gd")
const HOT = Color("fb4da9")
const ICE = Color("5ce8ff")
const RIM = Color("534488")
const PIT = Color("100c29")
const LOGO = [
	"....p...............c....",
	"....ppp...........ccc....",
	"....p..pppppppccccc.c....",
	"....p...............c....",
	"...p.................c...",
	"...p.................c...",
	".ppp..w...w...w...w..ccc.",
	"pp.p...w.w.....w.w...c.cc",
	"pp.p....w.......w....c.cc",
	"pp.p...w.w.....w.w...c.cc",
	"pp.p..w...w...w...w..c.cc",
	".pp.p......www......c.cc.",
	".....pp.....w.....cc.....",
	".......pp.......cc.......",
	".........ppppccc........."
]


static func backdrop(g):
	for y in range(0, 180, 3):
		g.box(0, y, 320, 3, Color("10092a").lerp(Color("652473"), y / 180.0))
	# Arrays of suspended trusses, lamps and crossed stage beams.
	for side in 2:
		var tint = HOT if side == 0 else ICE
		g.draw_set_transform(Vector2(320 * side, 0), 0, Vector2(1 - side * 2, 1))
		for x in [9, 69, 117]:
			g.box(x, 0, 9, 155, PIT)
			for j in 17:
				g.box(x, j * 10, 9, 1, RIM)
				for k in 8:
					g.box(x + k, j * 10 + k + 1, 1, 1, RIM)
		for y in [19, 26]:
			g.box(0, y, 160, 2, PIT)
		for x in range(4, 125, 12):
			for k in 6:
				g.box(x + k, 21 + k, 1, 1, PIT)
				g.box(x + 11 - k, 21 + k, 1, 1, PIT)
		for x in [21, 54, 87]:
			for y in range(33, 155, 2):
				var t = y - 33
				g.box(x + t * 0.81, y, 6 + t * 0.21, 2, Color(tint, 0.09))
				g.box(x + t * 0.81, y, 1, 2, Color(tint, 0.22))
			g.plate(x - 4, 25, 12, 9, RIM, PIT)
			g.box(x - 2, 31, 8, 2, tint)
			g.box(x, 32, 4, 1, g.MILK)
		for x in [30, 95]:
			g.box(x, 105, 18, 50, PIT)
			for j in 4:
				g.plate(x + 1, 106 + j * 12, 16, 11, RIM, PIT)
				g.box(x + 6, 109 + j * 12, 6, 5, RIM)
	g.draw_set_transform(Vector2.ZERO)
	# LED screen with a two-colour headphone logo.
	g.plate(126, 16, 68, 43, RIM, PIT)
	for y in range(18, 58, 2):
		g.box(128, y, 64, 1, Color("261740"))
	g.stamp(LOGO, 135, 23, {"p": HOT, "c": ICE, "w": Color("c29bf5")}, 2)
	# Front-row silhouettes and light sticks are confined below the stage.
	for j in 38:
		var x = j * 9 - 5
		var y = 163 + (j * 17) % 7
		g.box(x, y - 4, 1, 9, PIT)
		g.box(x, y - 5, 2, 5, [ICE, HOT, g.GOLD][j % 3])
		g.box(x, y + 3, 10, 18, PIT)
		g.box(x + 1, y, 2, 4, PIT)
		g.box(x + 7, y, 2, 4, PIT)
		g.box(x + 3, y + 5, 1, 1, RIM)
		g.box(x + 6, y + 5, 1, 1, RIM)


static func deck(g, f, tint):
	var x = f[0] / 4
	var y = f[1] / 4
	var w = (f[2] - f[0]) / 4
	g.box(x, y, w, 7, g.INK)
	g.box(x, y, w, 1, g.MILK)
	g.box(x, y + 1, w, 2, tint)
	for j in range(2, w - 3, 6):
		g.box(x + j, y + 4, 4, 1, RIM)
		g.box(x + j + 1, y + 5, 3, 1, g.NAVY)


static func speaker(g, x, y, tint):
	g.plate(x, y, 44, 18, g.INK, RIM)
	g.box(x + 2, y + 2, 40, 15, PIT)
	for dx in [10, 33]:
		g.plate(x + dx - 6, y + 4, 13, 12, tint, g.INK)
		g.plate(x + dx - 4, y + 6, 9, 8, RIM, PIT)
		g.box(x + dx - 1, y + 9, 3, 2, g.MILK)
	g.box(x, y, 44, 1, g.MILK)
	g.box(x, y + 1, 44, 2, tint)


static func stage(g, s):
	var m = s.machines
	# Small, dim spectral bars frame the four large countdown strips.
	for j in 24:
		var x = 64 + 8 * j
		if x > 130 and x < 190:
			continue
		var n = 3 + roundi(2 * sin(j * 2.3 + m.time * 4.0))
		for k in n:
			g.box(x, 150 - 4 * k, 6, 3, Color(HOT if j < 12 else ICE, 0.34))
	for i in s.floors.size():
		var f = m.drawn_floor(s, i, g.game.render_fraction())
		if i in Score.MOVERS:
			var x = f[0] / 4
			if m.enabled:
				for dx in [3, 39]:
					g.box(x + dx, 65, 2, 71, PIT)
					for y in range(65, 137, 8):
						g.box(x + dx, y, 2, 2, RIM)
			speaker(g, x, roundi(f[1] * 0.25), HOT if i == 7 else ICE)
		else:
			var tint = HOT if i % 2 == 0 else ICE
			if i in [5, 6]:
				tint = RIM
			deck(g, f, g.GOLD if i == 4 else RIM if i == 9 else tint)


static func paint(g, s):
	var m = s.machines
	var pulse = (Score.tick(m.time) % Score.BAR) / Score.BEAT
	var tint = HOT if Score.rising(7, m.time) else ICE
	g.plate(135, 98, 50, 35, PIT, g.NAVY)
	for j in 4:
		var lit = pulse >= j
		var x = 139 + j * 11
		for k in range(3 + 2 * j):
			g.box(x, 127 - k * 3, 9, 2, tint if lit else RIM)
		g.box(x, 126 - (2 + 2 * j) * 3, 9, 1, g.MILK if lit else RIM)
	for i in Score.MOVERS:
		var f = m.drawn_floor(s, i, g.game.render_fraction())
		var x = f[0] / 4 + 22
		var y = roundi(f[1] * 0.25)
		var up = Score.rising(i, m.time)
		for k in 2:
			for dx in range(-3, 4):
				var dy = 6 + k * 4 + abs(dx)
				g.box(x + dx, y + (dy if up else 20 - dy), 1, 2, g.GOLD if up else g.DIM)
