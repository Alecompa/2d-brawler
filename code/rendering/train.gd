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
	for y in range(0, 180, 2):
		g.box(0, y, 320, 2, Color("101334").lerp(Color("8561af"), minf(1, y / 112.0)))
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
	g.box(0, 101, 320, 79, Color("504584"))


static func motion(g, t):
	for i in 22:
		var x = posmod(i * 137 - int(t * 9), 550) - 70
		var y = 45 + (i * 13) % 63
		g.box(x, y, 48, 1, Color("7f8bd072"))
		g.box(x + 24, y - 2, 34, 2, Color("7f8bd072"))
	for i in 45:
		g.box(posmod(i * 37 - int(t * 33), 512) - 26, 156 + i * 7 % 80, 20, 1, Color("8178ad"))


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


static func engine(g):
	# A sloped cab, cyan windshield, vents and a low headlight beam.
	g.box(347, 116, 69, 33, BLUE)
	for i in 3:
		g.plate(350 + i * 11, 120, 10, 17, g.INK, STEEL)
		for y in range(123, 136, 3):
			g.box(352 + i * 11, y, 6, 1, BLUE)
	g.box(347, 140, 70, 5, RED)
	g.box(347, 140, 70, 1, LIGHT)
	for j in 17:
		g.box(384 + j, 118 + j, 32 - j, 1, Color("76e6f4") if j < 3 else Color("36739a"))
		g.box(390 + j, 118 + j, 3, 1, Color("76e6f4"))
		g.box(405 + j, 118 + j, 3, 1, Color("76e6f4"))
	g.box(398, 131, 18, 4, g.INK)
	g.box(416, 115, 2, 36, g.INK)
	for j in 10:
		g.box(418 + j * 6, 137 - j, 6, 6 + 2 * j, Color(LIGHT, 0.26 - j * 0.025))
	g.box(413, 137, 5, 6, LIGHT)
	g.box(415, 138, 3, 4, g.MILK)
	g.box(415, 152, 8, 3, STEEL)
	# Tail lamps and a buffer on the very last coach.
	g.box(57, 152, 8, 3, STEEL)
	for y in [122, 137]:
		g.box(60, y - 2, 6, 8, g.INK)
		g.box(61, y, 4, 4, RED)
		g.box(62, y + 1, 2, 2, LIGHT)


static func stage(g, s):
	var t = g.clock_time
	motion(g, t)
	g.draw_set_transform(Vector2(0, 72))
	g.box(0, 165, 480, 33, g.INK)
	for i in 27:
		g.box(posmod(i * 19 - int(t * 185), 513) - 12, 166, 9, 9, BLUE)
	g.box(0, 165, 480, 1, RAIL)
	g.box(0, 166, 480, 2, STEEL)
	g.box(0, 173, 480, 1, STEEL)
	for x in [9, 28, 47, 427, 446, 465]:
		for j in 4:
			g.box(x + j, 158 + j, 2, 1, RED)
			g.box(x + 7 - j, 158 + j, 2, 1, RED)
	# The outer cars each span a spawn ledge and its roof extension.
	for pair in [[6, 0, 1], [4, 4, 2], [1, 7, 3]]:
		var left = s.floors[pair[0]][0]
		var right = s.floors[pair[1]][2]
		carriage(g, left / 4, (right - left) / 4, pair[2])
	engine(g)
	for y in [112, 149]:
		g.box(62, y, 356, 2, g.INK)
		g.box(62, y, 356, 1, g.MILK)
		g.box(62, y + 1, 356, 1, RAIL)
		for x in [62, 407]:
			g.box(x, y + 1, 11, 2, RED)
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
		for x in [54, 417]:
			g.box(x, 42, 9, 70, g.INK)
			for j in 8:
				for k in 6:
					g.box(x + 1, 49 + j * 8 + k, 7, 1, LIGHT if (j * 8 + k) % 12 < 6 else STEEL)
			g.box(x, 41, 9, 6, g.INK)
			g.box(x + 2, 42, 5, 3, RED)
	g.draw_set_transform(Vector2.ZERO)


static func paint(g, s):
	var dt = (1.3 if s.party.glitch == 5 else 1.0) / 120.0
	var t = maxf(0, s.machines.time - (1.0 - g.game.render_fraction()) * dt)
	var phase = Train.phase(t)
	var d = Train.direction(t)
	g.draw_set_transform(Vector2(0, 72))
	if phase >= Spec.WARNING and phase < Spec.START:
		var steps = 1 + floori((phase - Spec.WARNING) * 3 / (Spec.START - Spec.WARNING))
		var x = 58 if d > 0 else 421
		g.box(x - 3, 42, 7, 4, g.GOLD)
		# Repeat on the catwalk fascias so a following camera still sees the warning.
		for point in [Vector2i(x, 94), Vector2i(166 - d * 10, 78), Vector2i(314 - d * 10, 78)]:
			g.plate(point.x + d * 10 - 14, point.y - 2, 30, 12, g.INK, BLUE)
			for i in 3:
				for k in 4:
					g.box(point.x + d * (i * 8 + k), point.y + k, 2, 7 - 2 * k,
						g.GOLD if i < steps else RAIL)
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
	g.draw_set_transform(Vector2.ZERO)
