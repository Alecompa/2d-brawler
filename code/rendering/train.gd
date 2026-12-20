extends RefCounted

const Spec = preload("res://assets/maps/train.gd")
const Train = preload("res://code/gameplay/train.gd")
const STEEL = Color("37476b")
const RAIL = Color("7590b7")
const RED = Color("e23850")
const BLUE = Color("1d234a")
const LIGHT = Color("ffbf64")


static func backdrop(g):
	# A cold river crossing behind the warm light of the sleeper cars.
	for y in range(0, 112, 2):
		g.box(0, y, 320, 2, Color("101334").lerp(Color("8561af"), y / 112.0))
	for i in 49:
		g.box(i * 83 % 320, i * i * 7 % 61 + 8, 1, 1, Color("99aed9"))
	for r in [26, 22, 17]:
		for y in range(-r, r + 1):
			var w = floori(sqrt(r * r - y * y))
			g.box(160 - w, 53 + y, w * 2 + 1, 1, Color("b0f3ff") if r == 17 else Color("85dfff23"))
	for i in 35:
		var x = posmod(i * 10, 350) - 16
		var y = 63 + (i * 23 % 31)
		g.box(x, y, 12, 49, Color("363465"))
		g.box(x + 3, y - 4, 6, 5, Color("363465"))
		for j in 4:
			g.box(x + (j % 2) * 4 + 2, y + 3 + j * 4, 2, 2, Color("8876a4"))
	g.box(0, 101, 320, 11, Color("504584"))


static func motion(g, t):
	for i in 14:
		var x = posmod(i * 137 - int(t * 9), 390) - 70
		var y = 31 + (i * 13) % 46
		g.box(x, y, 48, 1, Color("7f8bd072"))
		g.box(x + 24, y - 2, 34, 2, Color("7f8bd072"))
	for i in 19:
		g.box(posmod(i * 37 - int(t * 33), 352) - 26, 102 + i % 9, 20, 1, Color("8178ad"))


static func carriage(g, x, w, num):
	g.plate(x, 112, w, 47, g.INK, Color("483056"))
	g.box(x + 2, 114, w - 4, 4, RED)
	g.box(x + 2, 115, w - 4, 1, Color("ff9167"))
	g.box(x + 2, 118, w - 4, 2, Color("972849"))
	g.box(x + 2, 142, w - 4, 6, Color("942947"))
	g.box(x + 2, 144, w - 4, 1, Color("e58a66"))
	for dx in [4, w - 18]:
		g.plate(x + dx, 121, 14, 28, BLUE, STEEL)
		g.box(x + dx + 3, 124, 8, 11, BLUE)
		g.box(x + dx + 4, 125, 6, 8, Color("557896"))
		g.box(x + dx + 2, 138, 2, 1, RAIL)
		g.box(x + dx + 1, 146, 12, 2, BLUE)
	# Lamp-lit booths and occasional ears above a seat back.
	var count = 5 if w > 100 else 3
	var left = x + w / 2 - count * 8 + 1
	for j in count:
		var px = left + j * 16
		g.plate(px, 122, 14, 14, g.INK, Color("c07056"))
		g.box(px + 1, 123, 12, 7, Color("df905f"))
		g.box(px + 3, 123, 8, 1, Color("ffd580"))
		g.box(px + 1, 129, 2, 6, BLUE)
		g.box(px + 10, 130, 3, 5, BLUE)
		if (j + num) % 3 == 1:
			g.stamp(["#...#", "#####", "#####", ".###.", "#####"], px + 4, 129, {"#": BLUE})
		g.box(px + 1, 125, 12, 1, Color("935054"))
	g.label("MX 0" + str(num), x + w / 2, 137, Color("eaad84"), 1, true)
	for dx in [7, w - 30]:
		g.plate(x + dx, 154, 23, 10, g.INK, STEEL)
		for offset in [1, 13]:
			g.plate(x + dx + offset, 155, 9, 10, g.INK, BLUE)
			g.box(x + dx + offset + 3, 159, 3, 2, RAIL)


static func stage(g, s):
	var t = g.clock_time
	motion(g, t)
	g.box(0, 112, 320, 68, g.INK)
	for i in 18:
		g.box(posmod(i * 19 - int(t * 185), 342) - 12, 166, 9, 9, BLUE)
	g.box(0, 165, 320, 1, RAIL)
	g.box(0, 166, 320, 2, STEEL)
	g.box(0, 173, 320, 1, STEEL)
	for i in [0, 4, 1]:
		var f = s.floors[i]
		carriage(g, f[0] / 4, (f[2] - f[0]) / 4, [1, 3, 0, 0, 2][i])
	for y in [112, 149]:
		g.box(0, y, 320, 2, g.INK)
		g.box(0, y, 320, 1, g.MILK)
		g.box(0, y + 1, 320, 1, RAIL)
	for i in [2, 3]:
		var x = s.floors[i][0] / 4
		for pole in [x + 5, x + 51]:
			g.box(pole, 78, 4, 34, BLUE)
			g.box(pole + 1, 78, 1, 34, STEEL)
			for k in 9:
				g.box(pole + (k if pole == x + 5 else -k), 89 - k, 4, 2, BLUE)
		g.box(x, 75, 60, 7, g.INK)
		g.box(x, 75, 60, 1, g.MILK)
		g.box(x, 76, 60, 2, RAIL)
		for j in 10:
			g.box(x + 1 + j * 6, 79, 4, 2, STEEL)
		for dx in [0, 55]:
			g.box(x + dx, 76, 5, 4, LIGHT)
	if s.machines.enabled:
		for x in [0, 311]:
			g.box(x, 42, 9, 70, g.INK)
			for j in 8:
				for k in 6:
					g.box(x + 1, 49 + j * 8 + k, 7, 1, LIGHT if (j * 8 + k) % 12 < 6 else STEEL)
			g.box(x, 41, 9, 6, g.INK)
			g.box(x + 2, 42, 5, 3, RED)


static func paint(g, s):
	var dt = (1.3 if s.party.glitch == 5 else 1.0) / 120.0
	var t = maxf(0, s.machines.time - (1.0 - g.game.render_fraction()) * dt)
	var phase = Train.phase(t)
	var d = Train.direction(t)
	if phase >= Spec.WARNING and phase < Spec.START:
		var steps = 1 + floori((phase - Spec.WARNING) * 3 / (Spec.START - Spec.WARNING))
		var x = 4 if d > 0 else 315
		g.box(x - 3, 42, 7, 4, g.GOLD)
		g.plate(0 if d > 0 else 290, 92, 30, 12, g.INK, BLUE)
		for i in 3:
			for k in 4:
				g.box(x + d * (i * 8 + k), 94 + k, 2, 7 - 2 * k, g.GOLD if i < steps else RAIL)
	elif phase >= Spec.START and phase < Spec.END:
		var x = roundi(Train.center(t) / 4.0)
		for dx in [-7, 6]:
			g.box(x + dx, 82, 2, 10, g.INK)
			g.box(x + dx, 82, 1, 9, RAIL)
		g.plate(x - 10, 91, 20, 14, g.INK, RED)
		for i in range(-8, 8, 4):
			for k in 3:
				g.box(x + i + k, 94 - k, 2, 1, g.GOLD)
				g.box(x + i + k, 103 - k, 2, 1, g.GOLD)
		g.label("LOW", x, 96, g.MILK, 1, true)
