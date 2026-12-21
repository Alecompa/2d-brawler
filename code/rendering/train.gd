extends RefCounted

const Spec = preload("res://assets/maps/train.gd")
const Train = preload("res://code/gameplay/train.gd")
const STEEL = Color("37476b")
const RAIL = Color("7590b7")
const RED = Color("e23850")
const BLUE = Color("1d234a")
const LIGHT = Color("ffbf64")
const CREAM = Color("ffdb9d")
const CHERRY = Color("b62445")
const WINE = Color("731f42")
const TIRE = Color("111329")
const CAB_GLASS = Color("4187a4")
const TRACK_SPEED = 185.0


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


static func track(g, t):
	# A riveted bridge deck moves with the ties. Wheel contact and the
	# knockout plane coincide with the bright upper edge of the rail.
	var rail = Spec.RAIL / 4 - 72
	g.box(0, rail + 2, 480, 32, g.INK)
	var travel = floori(t * TRACK_SPEED)
	for i in 32:
		var x = posmod(i * 16 - travel, 512) - 16
		g.box(x, rail + 3, 10, 5, STEEL)
		g.box(x, rail + 4, 9, 3, BLUE)
		g.box(x + 2, rail + 3, 2, 1, RAIL)
		if i % 4 == 0:
			g.box(x, rail + 10, 4, 23, BLUE)
			g.box(x + 1, rail + 11, 1, 2, STEEL)
			for k in 10:
				g.box(x + k * 2, rail + 21 - k, 5, 2, BLUE)
	g.box(0, rail, 480, 1, Color("b8c2e9"))
	g.box(0, rail + 1, 480, 2, STEEL)
	g.box(0, rail + 8, 480, 1, STEEL)
	g.box(0, rail + 9, 480, 2, BLUE)
	for x in [9, 28, 47, 433, 452, 471]:
		for j in 4:
			g.box(x + j, rail - 7 + j, 2, 1, RED)
			g.box(x + 7 - j, rail - 7 + j, 2, 1, RED)


static func bogie(g, x, angle):
	# The rim turns behind a fixed axle box and suspension frame.
	for axle in [x - 8, x + 8]:
		g.plate(axle - 5, 154, 11, 11, g.INK, RAIL)
		g.plate(axle - 4, 155, 9, 9, TIRE, BLUE)
		var pin = Vector2.from_angle(angle) * 3.5
		g.box(axle + pin.x, 159 + pin.y, 1, 1, RAIL)
		g.box(axle - pin.x, 159 - pin.y, 1, 1, STEEL)
	g.box(x - 14, 153, 29, 4, TIRE)
	g.box(x - 13, 154, 27, 1, STEEL)
	g.box(x - 10, 157, 21, 3, g.INK)
	for dx in [-8, 8]:
		g.plate(x + dx - 2, 156, 5, 5, g.INK, STEEL)
		g.box(x + dx - 1, 157, 2, 1, RAIL)
	for j in 3:
		g.box(x - 3, 155 + j * 2, 7, 1, STEEL)


static func underframe(g, x, w, t):
	g.box(x, 150, w, 4, g.INK)
	g.box(x + 2, 152, w - 4, 1, WINE)
	g.plate(x + 34, 153, w - 68, 8, g.INK, BLUE)
	for dx in range(37, w - 35, 7):
		g.box(x + dx, 155, 2, 4, STEEL)
	var angle = t * TRACK_SPEED / 5.5
	bogie(g, x + 18, angle)
	bogie(g, x + w - 18, angle)


static func coupling(g, x):
	# Flexible black gangway above the knuckle coupling and air hose.
	g.box(x - 5, 118, 10, 29, g.INK)
	for dx in [-3, -1, 1, 3]:
		g.box(x + dx, 120, 1, 24, BLUE)
	g.box(x - 7, 151, 14, 2, TIRE)
	g.box(x - 2, 150, 4, 4, STEEL)
	for j in 4:
		g.box(x - 5 + j, 153 + j, 1, 2, g.INK)
		g.box(x + 4 - j, 153 + j, 1, 2, g.INK)
	g.box(x - 2, 157, 4, 1, g.INK)


static func door(g, x):
	g.plate(x, 118, 13, 31, WINE, BLUE)
	g.box(x + 1, 120, 11, 26, CHERRY)
	g.plate(x + 2, 121, 9, 13, TIRE, STEEL)
	g.box(x + 3, 123, 7, 7, CAB_GLASS)
	g.box(x + 3, 123, 7, 1, Color("97d4dd"))
	g.box(x + 9, 136, 2, 1, CREAM)
	g.box(x + 1, 146, 11, 2, STEEL)
	g.box(x + 2, 146, 9, 1, RAIL)


static func booth(g, x, n):
	g.plate(x, 121, 13, 14, g.INK, Color("bc5f45"))
	g.box(x + 1, 122, 11, 7, Color("e49858"))
	g.box(x + 2, 122, 9, 1, CREAM)
	g.box(x + 1, 125, 11, 1, Color("ac5150"))
	# Pulled blinds alternate with occupied booths.
	if n % 4 == 0:
		g.box(x + 1, 122, 11, 8, Color("825161"))
		g.box(x + 1, 129, 11, 1, LIGHT)
	else:
		g.box(x + 1, 129, 2, 5, BLUE)
		g.box(x + 10, 129, 2, 5, BLUE)
		if n % 3 == 1:
			g.stamp(["#...#", "#####", "#####", ".###.", "#####"], x + 4, 129, {"#": BLUE})


static func coach(g, x, w, number):
	g.plate(x, 113, w, 38, g.INK, WINE)
	g.box(x + 1, 115, w - 2, 3, CHERRY)
	g.box(x + 2, 115, w - 4, 1, Color("ff8661"))
	g.box(x + 1, 118, w - 2, 20, Color("54304a"))
	g.box(x + 2, 119, w - 4, 1, CREAM)
	g.box(x + 1, 136, w - 2, 2, LIGHT)
	g.box(x + 1, 138, w - 2, 7, CHERRY)
	g.box(x + 2, 145, w - 4, 1, RED)
	door(g, x + 4)
	door(g, x + w - 17)
	for i in 5:
		booth(g, x + w / 2 - 36 + i * 15, number * 5 + i)
	g.label("MX 0" + str(number), x + w / 2, 139, CREAM, 1, true)


static func tail(g):
	g.box(56, 152, 8, 3, TIRE)
	g.box(56, 152, 2, 3, STEEL)
	for y in [122, 137]:
		g.box(60, y - 1, 5, 6, g.INK)
		g.box(61, y, 3, 4, RED)
		g.box(61, y + 1, 2, 2, CREAM)
		g.box(53, y - 2, 9, 8, Color("ff42512c"))


static func engine(g):
	# A single diesel body. The windscreen rakes forward into the nose
	# beyond the two playable edges, with no passenger windows beneath it.
	g.plate(306, 113, 112, 38, g.INK, WINE)
	g.box(307, 115, 109, 29, CHERRY)
	g.box(309, 115, 107, 1, Color("ff8661"))
	g.box(307, 118, 109, 17, BLUE)
	g.box(307, 136, 110, 2, CREAM)
	g.box(307, 145, 110, 1, RED)
	door(g, 310)
	# Cooling grilles, cream coachline and a winged badge.
	for i in 3:
		var x = 326 + 15 * i
		g.plate(x, 120, 14, 14, TIRE, BLUE)
		for y in range(122, 133, 2):
			g.box(x + 2, y, 10, 1, STEEL)
	g.label("MX", 348, 139, CREAM, 1, true)
	for j in 3:
		g.box(331 + j * 2, 139 + j * 2, 11 - j * 2, 1, LIGHT)
		g.box(354, 139 + j * 2, 11 - j * 2, 1, LIGHT)
	g.box(373, 118, 2, 28, WINE)
	# Side cab and driver's silhouette.
	g.plate(378, 119, 21, 15, g.INK, CAB_GLASS)
	g.box(380, 120, 17, 2, Color("91dce8"))
	g.box(389, 120, 1, 13, BLUE)
	g.stamp(["#...#", "#####", "#####", ".###.", "#####", "#####"], 391, 127, {"#": BLUE})
	for j in 18:
		var dx = j / 2
		g.box(415 + dx, 114 + j, 3, 1, g.INK)
		g.box(401 + dx, 114 + j, 14, 1, CHERRY)
		if j >= 4:
			g.box(400 + dx, 114 + j, 12, 1, TIRE)
			g.box(402 + dx, 114 + j, 9, 1, CAB_GLASS if j > 6 else Color("96e8f4"))
			g.box(407 + dx, 114 + j, 2, 1, Color("83c3d6"))
	for j in 14:
		var width = 25 - maxi(0, j - 8)
		g.box(404, 132 + j, width, 1, g.INK)
		g.box(404, 132 + j, width - 2, 1, CREAM if j in [4, 5] else CHERRY)
	g.box(417, 146, 5, 8, TIRE)
	g.box(418, 150, 7, 2, STEEL)
	for j in 9:
		g.box(429 + j * 6, 134 - j, 6, 6 + 2 * j, Color(LIGHT, 0.26 - j * 0.026))
	g.plate(421, 133, 8, 8, TIRE, LIGHT)
	g.box(424, 135, 5, 4, g.MILK)


static func sign_time(g, s):
	var dt = (1.3 if s.party.glitch == 5 else 1.0) / 120.0
	return maxf(0, s.machines.time - (1.0 - g.game.render_fraction()) * dt)


static func cantilever(g, x, d):
	# A wayside bracket passes behind the cars and in front of the river.
	# Its two short hangers descend to the panel drawn in the machinery pass.
	var post = x - d * 21
	g.box(post - 3, 80, 7, 85, TIRE)
	g.box(post - 2, 81, 2, 84, STEEL)
	g.box(post + 2, 81, 1, 84, STEEL)
	for j in 10:
		g.box(post + d * j - 1, 93 - j, 3, 2, BLUE)
	g.box(x - 23 if d == 1 else x - 11, 81, 35, 4, TIRE)
	g.box(x - 23 if d == 1 else x - 11, 81, 35, 1, RAIL)
	for dx in [-7, 6]:
		g.box(x + dx, 84, 2, 8, TIRE)
		g.box(x + dx, 85, 1, 6, RAIL)


static func catwalk(g, x):
	for pole in [x + 5, x + 51]:
		g.box(pole, 78, 4, 34, BLUE)
		g.box(pole + 1, 78, 1, 34, STEEL)
		for k in 9:
			g.box(pole + (k if pole == x + 5 else -k), 89 - k, 4, 2, BLUE)
		g.box(pole - 2, 109, 8, 3, TIRE)
	g.box(x, 75, 60, 9, g.INK)
	g.box(x, 75, 60, 1, g.MILK)
	g.box(x, 76, 60, 2, RAIL)
	for j in 10:
		g.box(x + 1 + j * 6, 79, 4, 3, STEEL)
	for dx in [0, 55]:
		g.box(x + dx, 76, 5, 4, LIGHT)


static func stage(g, s):
	var t = g.clock_time
	motion(g, t)
	g.draw_set_transform(Vector2(0, 72))
	track(g, t)
	if s.machines.enabled:
		var at = sign_time(g, s)
		if Train.phase(at) >= Spec.START and Train.phase(at) < Spec.END:
			cantilever(g, roundi(Train.center(at) / 4.0), Train.direction(at))
	# Both flexible joints sit below the continuous roof and running board.
	for x in [178, 302]:
		coupling(g, x)
	for car in [[62, 112], [182, 116], [306, 112]]:
		underframe(g, car[0], car[1], t)
	coach(g, 62, 112, 1)
	coach(g, 182, 116, 2)
	tail(g)
	engine(g)
	for y in [112, 149]:
		g.box(62, y, 356, 2, g.INK)
		g.box(62, y, 356, 1, g.MILK)
		g.box(62, y + 1, 356, 1, RAIL)
		for x in [62, 407]:
			g.box(x, y + 1, 11, 2, RED)
	for i in [2, 3]:
		catwalk(g, s.floors[i][0] / 4)
	g.draw_set_transform(Vector2.ZERO)


static func paint(g, s):
	var t = sign_time(g, s)
	var phase = Train.phase(t)
	var d = Train.direction(t)
	g.draw_set_transform(Vector2(0, 72))
	if phase >= Spec.WARNING and phase < Spec.START:
		var steps = 1 + floori((phase - Spec.WARNING) * 3 / (Spec.START - Spec.WARNING))
		for i in [2, 3]:
			var mid = roundi((s.floors[i][0] + s.floors[i][2]) / 8.0)
			g.plate(mid - 15, 76, 30, 11, g.INK, BLUE)
			for j in 3:
				for k in 4:
					g.box(mid + d * (j * 8 + k - 10), 78 + k, 2, 7 - 2 * k,
						g.GOLD if j < steps else RAIL)
	elif phase >= Spec.START and phase < Spec.END:
		var x = roundi(Train.center(t) / 4.0)
		g.plate(x - 10, 91, 20, 14, g.INK, RED)
		for i in range(-8, 8, 4):
			for k in 3:
				g.box(x + i + k, 94 - k, 2, 1, g.GOLD)
				g.box(x + i + k, 103 - k, 2, 1, g.GOLD)
		g.box(x - 9, 95, 18, 6, WINE)
		g.label("LOW", x, 95, g.MILK, 1, true)
	g.draw_set_transform(Vector2.ZERO)
