extends RefCounted

const Score = preload("res://code/gameplay/concert.gd")
const HOT = Color("fb4da9")
const ICE = Color("5ce8ff")
const RIM = Color("534488")
const PIT = Color("100c29")
const DJ = [
	"..pp...........cc..",
	"..pfp.........cfc..",
	"..pffpppppccccffc..",
	"..pfffffffffffffc..",
	".ppfffffffffffffcc.",
	"pp.#############.cc",
	"pp.#ppppp#ccccc#.cc",
	"pp.#wpppp#wcccc#.cc",
	"pp..#####f#####..cc",
	".ppfffwff#ffwfffcc.",
	"...pfffwwwwwfffc...",
	"....ppfffffffcc....",
	"......ppppccc......"
]
const FIRE = Color("ff672a")
const PAW = [".o.o.o.", "owowowo", "owoowwo", ".wwwww.", ".wwwww.", "..www.."]


# The DJ raises both paws in four steps, then drops them onto the decks.
static func dj(g, time):
	var beat = Score.tick(time)
	var now = Score.phase(time)
	var warning = now >= Score.CUE and now < Score.FIRE
	var firing = now >= Score.FIRE and now < Score.END
	var step = (now - Score.CUE) / Score.BEAT if warning else 0
	var bob = int(beat % Score.BEAT < 15)
	var x = 141 + (1 if (beat / Score.BEAT) % 2 else -1)
	if warning or firing:
		g.plate(126, 16, 68, 43, FIRE, Color("461530"))
	g.plate(140, 42, 40, 16, RIM, g.NAVY)
	g.stamp(DJ, x, 20 + bob, {
		"p": FIRE if warning else HOT, "c": g.GOLD if warning else ICE,
		"#": g.INK, "w": g.MILK, "f": Color("9465bf")
	}, 2)
	g.box(128, 48, 64, 9, g.INK)
	for side in 2:
		var cx = 139 + side * 42
		var tint = HOT if side == 0 else ICE
		g.plate(cx - 10, 49, 21, 7, tint, RIM)
		g.box(cx - 3, 51, 7, 2, g.MILK)
		g.box(cx - 8 + (beat / 4) % 15, 54, 2, 1, g.INK)
		var hx = cx - 3 + roundi(sin(time * 9 + side) * 4)
		var hy = 46 + bob
		if warning:
			hx = 129 + side * 55
			hy = 37 - step * 6
		elif firing:
			hy = 48
		var length = maxi(4, 48 - hy)
		for dy in length:
			var px = lerpf(hx, cx - 3, float(dy) / length)
			g.box(px, hy + dy, 7, 1, tint)
			g.box(px + 1, hy + dy, 5, 1, g.NAVY)
		g.stamp(PAW, hx, hy, {"o": tint, "w": g.GOLD if warning else g.MILK})
	for i in 4:
		g.box(153 + i * 4, 50, 2, 5, g.GOLD if warning and i <= step else RIM)


# Rabbit, cat and bear silhouettes keep the dance floor and tags clear.
static func foreground(g, s):
	var beat = Score.tick(s.machines.time)
	for i in 25:
		var x = 13 * i - 2
		var y = 167 + (i * 13) % 4 - 2 * int((beat + 7 * i) % Score.BEAT < 20)
		var c = [HOT, ICE, g.GOLD, g.MINT][i % 4]
		var shadow = g.INK if i % 2 else PIT
		var sway = 1 if (beat / 30 + i) % 2 else -1
		for j in 8:
			g.box(x + 11 + sway * (j / 3), y + 3 - j, 2, 1, c if j > 1 else RIM)
		for dx in [0, 7]:
			match i % 3:
				0:
					g.box(x + dx, y - 5, 3, 7, RIM)
					g.box(x + dx + 1, y - 4, 1, 5, c)
				1:
					g.box(x + dx, y - 2, 3, 5, RIM)
					g.box(x + dx + int(dx == 0), y - 1, 2, 3, shadow)
				2:
					g.plate(x + dx - 1, y - 2, 5, 5, RIM, shadow)
		g.plate(x - 1, y, 12, 9, RIM, shadow)
		g.box(x, y + 6, 10, 9, shadow)
		g.box(x, y + 7, 10, 1, Color(c, 0.6))
		g.box(x + 2, y + 3, 2, 1, c)
		g.box(x + 6, y + 3, 2, 1, c)


static func pyro(g, time):
	var now = Score.phase(time)
	var warning = now >= Score.CUE and now < Score.FIRE
	for jet in Score.JETS:
		var x = int(jet.position.x / 4)
		var y = int(jet.position.y / 4)
		var w = int(jet.size.x / 4)
		var h = int(jet.size.y / 4)
		g.box(x, y + h, w, 5, g.INK)
		for j in 4:
			var lit = warning and now >= Score.CUE + j * Score.BEAT
			g.box(x + j * 5, y + h, 4, 3, g.GOLD if lit else RIM)
		if warning:
			g.box(x, y, w, h, Color("ff6c222f"))
			for dx in [0, w - 1]:
				for k in range(0, h, 5):
					g.box(x + dx, y + k, 1, 3, FIRE)
			var py = y - 3 - int(now % Score.BEAT < 15)
			g.plate(x + 5, py, 10, 12, FIRE, g.INK)
			g.label("!", x + 10, py + 3, g.GOLD, 1, true)
			for k in 3:
				var sy = y + h - 1 - ((now / 3 + k * 5) % 14)
				g.box(x + 4 + 5 * k, sy, 2, 2, g.GOLD)
		elif now >= Score.FIRE and now < Score.END:
			g.box(x, y, w, h, Color("ff4e244d"))
			for k in 10:
				var rise = h - ((now / 2 + 3 * k) % 7)
				for layer in 3:
					var height = rise - layer * 6
					g.box(x + 2 * k, y + h - height, 2, height, [FIRE, g.GOLD, g.MILK][layer])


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
	# LED wall behind the DJ booth.
	g.plate(126, 16, 68, 43, RIM, PIT)
	for y in range(18, 58, 2):
		g.box(128, y, 64, 1, Color("261740"))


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
	dj(g, m.time)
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
	pyro(g, m.time)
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
