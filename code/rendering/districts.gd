extends RefCounted

# Architecture is anchored to the same rounded edges as the simulation.
# Dark silhouettes and narrow bright caps distinguish the playable surfaces.
const Maps = preload("res://assets/maps/arenas.gd")
const INK = Color("09091e")
const STEEL = Color("343357")
const DEEP = Color("16142e")
const PINK = Color("ff418c")
const CYAN = Color("45ebff")
const AMBER = Color("ffb64b")
const JADE = Color("42ffbd")
const SNOW = Color("fff3dc")


func paint(g, s):
	var district = Maps.ORIGINAL.get(s.map, s.map)
	var t = g.clock_time
	var width = roundi(s.bounds.x / 4)
	var height = roundi(s.bounds.y / 4)
	if s.map == 3:
		express(g, t)
	if s.map == 5:
		blimp(g, t)
	if s.map == 6:
		spillway(g, t)
	if s.map == 0:
		for i in 60:
			var y = posmod(i * 113 + int(t * 75), 180)
			var x = posmod(i * 47 - y / 4, 320)
			g.box(x, y, 1, 3, Color("98c3ff40"))
	# Build the facades before laying the floor caps.
	for i in s.machines.base.size():
		if s.machines.missing(i):
			continue
		var f = s.machines.drawn_floor(s, i, g.game.render_fraction())
		var x = roundi(f[0] * 0.25)
		var y = roundi(f[1] * 0.25)
		var w = roundi(f[2] * 0.25) - x
		var mid = x + w / 2
		match district:
			0:
				if i in [7, 8, 2, 3, 0, 1]:
					var left = 15 if mid < 160 else 240
					var lamp = CYAN if left == 15 else PINK
					var car_y = -100
					if s.map == 0 and s.machines.enabled:
						var car = s.machines.movers[0 if left == 15 else 1]
						car_y = s.machines.drawn_floor(s, car, g.game.render_fraction())[1] * 0.25
					hallway(g, left, y, 65, 29 if i < 2 else 35, lamp, t, car_y)
					if i >= 7:
						var ax = left + 8 if left == 15 else left + 56
						g.box(ax, y - 23, 1, 23, INK)
						g.box(ax - 4, y - 15, 9, 2, INK)
						g.box(ax - 2, y - 18, 5, 1, lamp)
						g.box(ax - 1, y - 24, 3, 2, PINK if int(t * 3) % 2 else SNOW)
						marquee(g, left + 32, y + 8, lamp, "MOTEL" if left == 15 else "VIDEO", t)
				if i == 5:
					for px in [x + 3, x + w - 6]:
						g.box(px, y - 38, 3, 38, INK)
						g.box(px + 1, y - 38, 1, 38, STEEL)
					var powered = s.scenery.powered(s, 4)
					marquee(
						g,
						mid,
						y - 19,
						PINK if powered else STEEL,
						"FUSE" if powered else "ZZZ",
						t if powered else 0.0
					)
			1:
				if i in [0, 1, 7, 8]:
					g.box(x + 3, y, w - 6, height - y, INK)
					for col in range(x + 6, x + w - 8, 12):
						g.box(col, y + 5, 9, height - y, DEEP)
						for j in range(y + 8, height, 7):
							g.box(
								col, j, 6, 2, Color("4b4287") if (j + col) % 5 else Color("ab65c3")
							)
				else:
					for px in [x + 4, x + w - 6]:
						g.box(px, -8, 2, y + 8, INK)
						g.box(px + 1, -8, 1, y + 8, Color("6056a3"))
						g.box(px - 1, y - 5, 4, 5, DEEP)
					cabin(g, x, y, w, t)
			2:
				if i in [0, 1, 2, 3]:
					var tower = x + 4
					g.box(tower, y, w - 8, 42, INK)
					g.box(tower + 2, y + 2, w - 12, 36, Color("113447"))
					for k in range(tower + 5, tower + w - 14, 6):
						g.box(k, y + 4, 3, 30, Color("092338"))
					# The first four cells supply their matching tower.
					var powered = s.scenery.powered(s, i)
					fan(g, mid, y + 21, 13, JADE if powered else STEEL, t if powered else 0.0)
					for dx in [-19, 17]:
						g.box(mid + dx, y + 18, 3, 6, INK)
						g.box(mid + dx + 1, y + 19, 1, 4, JADE if powered else PINK)
				if i in [4, 5]:
					var px = mid - 6
					g.box(px, y, 12, 65, INK)
					for j in range(7, 62, 7):
						g.box(px + 1, y + j, 10, 5, Color("25637a"))
						g.box(px + 2, y + j, 8, 1, JADE if (j + int(t * 9)) % 9 == 0 else STEEL)
			3:
				if i in [2, 3, 7, 8]:
					for px in [x + 5, x + w - 6]:
						g.box(px, 0, 2, y, INK)
						for k in range(1, y, 6):
							g.box(px - 1, k, 4, 2, STEEL)
				freight(g, x, y, w, Color("b93848") if i % 2 else Color("315080"))
			4:
				if i < 4:
					g.box(x + 3, y, w - 6, height - y, INK)
					for yy in range(y + 5, height, 9):
						for xx in range(x + 6, x + w - 8, 8):
							g.box(
								xx, yy, 5, 6, Color("493478") if (xx + yy) % 4 else Color("9f486e")
							)
					if i >= 2:
						noodle(g, x, y, w, t)
				if i == 6:
					for px in [x + 5, x + w - 6]:
						g.box(px, y, 2, 45, INK)
						g.box(px + 1, y, 1, 45, Color("804279"))
					marquee(g, mid, y + 13, AMBER, "RAMEN", t)
			5:
				if i in [0, 1, 2, 3, 4, 5, 8, 9, 10]:
					market(g, x, y, w, t, i)
				if i == 12:
					for px in range(0, width, 32):
						g.box(px, y - 14, 2, 14, INK)
						g.box(px, y - 14, 32, 1, Color("734777"))
			6:
				if i in [0, 1, 2, 3, 4, 5, 8, 9, 20, 21]:
					g.box(x + 4, y, w - 8, height - y, INK)
					for px in range(x + 7, x + w - 12, 13):
						g.box(px, y + 5, 10, height - y, Color("172742"))
						g.box(px + 2, y + 5, 2, height - y, Color("28547b"))
						for yy in range(y + 15, height, 23):
							g.box(px, yy, 10, 3, STEEL)
							g.box(px + 6, yy, 3, 1, CYAN)
					var powered = s.scenery.powered(s, i)
					fan(g, mid, y + 23, 12, CYAN if powered else STEEL, t if powered else 0.0)
				else:
					for px in [x + 4, x + w - 8]:
						g.box(px, y, 4, 15, INK)
						g.box(px + 1, y + 13, 2, 3, CYAN)
						g.box(
							px + 1, y + 16, 2, roundi(5 + 3 * sin(t * 16 + px)), Color("70e8ff80")
						)
	for i in s.machines.base.size():
		if s.machines.missing(i):
			continue
		var f = s.machines.drawn_floor(s, i, g.game.render_fraction())
		var x = roundi(f[0] * 0.25)
		var y = roundi(f[1] * 0.25)
		var w = roundi(f[2] * 0.25) - x
		match district:
			0:
				if i in [4, 5]:
					truss(g, x, y, w, AMBER)
				else:
					tile(g, x, y, w, PINK if i % 2 else CYAN)
			1:
				tile(g, x, y, w, Color("bb95ff"))
			2:
				grate(g, x, y, w, JADE, t)
			3:
				tile(g, x, y, w, AMBER)
			4:
				if i in [4, 5, 6]:
					truss(g, x, y, w, PINK)
				else:
					awning(g, x, y, w, Color("ba3663"), Color("ffbc7e"))
			5:
				if i in [6, 7, 11, 12]:
					truss(g, x, y, w, AMBER)
				else:
					awning(
						g, x, y, w, Color("bb3d44") if i % 3 else Color("187f89"), Color("ffda9d")
					)
			6:
				if i in [10, 11, 12, 13, 22, 23, 24]:
					truss(g, x, y, w, CYAN)
				else:
					grate(g, x, y, w, CYAN, t)


func tile(g, x, y, w, c):
	g.box(x, y, w, 6, INK)
	g.box(x, y, w, 1, SNOW)
	g.box(x, y + 1, w, 1, c)
	g.box(x + 2, y + 3, w - 4, 2, STEEL)
	for i in range(x + 5, x + w - 4, 9):
		g.box(i, y + 3, 2, 2, INK)
		g.box(i + 2, y + 3, 1, 1, c)


func truss(g, x, y, w, c):
	g.box(x, y, w, 3, INK)
	g.box(x, y, w, 1, SNOW)
	g.box(x, y + 1, w, 1, c)
	g.box(x + 2, y + 7, w - 4, 2, INK)
	for i in range(2, w - 2):
		var top = abs(i % 10 - 5)
		g.box(x + i, y + 2 + top, 1, 2, INK)
		g.box(x + i, y + 2 + top, 1, 1, STEEL)
	for k in [x + 2, x + w - 6]:
		g.box(k, y + 2, 4, 6, INK)
		g.box(k + 1, y + 3, 2, 3, c)


func awning(g, x, y, w, a, b):
	g.box(x, y, w, 6, INK)
	for j in range(1, w - 1, 5):
		var c = a if (j / 5) % 2 else b
		var size = mini(5, w - 1 - j)
		g.box(x + j, y + 1, size, 4, c)
		g.box(x + j, y + 4, size, 1, c.darkened(0.35))
		g.box(x + j + 1, y + 5, size - 2, 2, c.darkened(0.35))
	g.box(x, y, w, 1, SNOW)


func grate(g, x, y, w, c, t):
	g.box(x, y, w, 7, INK)
	g.box(x, y, w, 1, SNOW)
	g.box(x, y + 1, w, 1, c)
	for j in range(2, w - 3, 5):
		for k in 3:
			g.box(
				x + j + 2 - k, y + 3 + k, 2, 1, Color("d8943d") if j < 10 or j > w - 12 else STEEL
			)
	g.box(x + 1 + int(t * 22) % (w - 9), y + 6, 7, 1, c)


func hallway(g, x, y, w, h, c, t, car_y):
	g.box(x, y, w, h + 1, INK)
	g.box(x + 2, y + 6, w - 4, h - 6, DEEP)
	g.box(x + 3, y + 8, w - 6, h - 11, Color("26244a"))
	for j in range(x + 5, x + w - 14, 14):
		g.box(j, y + 10, 12, h - 16, INK)
		g.box(j + 1, y + 11, 10, h - 18, Color("273761"))
		g.box(j + 1, y + 12, 10, 4, Color(c, 0.12))
		g.box(j + 6, y + 11, 1, h - 18, INK)
		g.box(j + 1, y + 17, 10, 1, INK)
		g.box(j + 2, y + 11, 1, h - 19, Color(c, 0.19))
	g.box(x + 2, y + h - 4, w - 4, 2, INK)
	# An open elevator at the street end of each passage.
	var lift = x + 7 if x < 160 else x + w - 24
	g.box(lift, y + h - 22, 17, 22, INK)
	g.box(lift + 2, y + h - 18, 13, 17, Color("141632"))
	var door = clampi(roundi(abs(car_y - y - h) * 0.45), 1, 6)
	for panel in [lift + 2, lift + 15 - door]:
		g.box(panel, y + h - 18, door, 17, Color("48527b"))
		g.box(panel, y + h - 17, 1, 15, Color(c, 0.35))
	g.box(lift + 6, y + h - 21, 5, 1, c)
	g.box(lift + 1, y + h - 1, 15, 1, Color(c, 0.6))
	if h > 30:
		var sign = x + 48 if x < 160 else x + 9
		g.box(sign, y + 10, 9, 6, INK)
		for j in 3:
			var dx = j if x < 160 else -j
			g.box(sign + 3 + dx, y + 11 + j, 2, 1, c)
			g.box(sign + 3 + dx, y + 15 - j, 2, 1, c)
	for k in [x + 8, x + w - 20]:
		g.box(k, y + 6, 12, 1, c)
		for dy in 5:
			g.box(k - dy, y + 7 + dy * 2, 12 + dy * 2, 2, Color(c, 0.12 - dy * 0.02))
	for k in [x + 1, x + w - 4]:
		g.box(k, y + 6, 3, h - 6, INK)
		g.box(k + 1, y + 8, 1, 6, c if int(t * 4 + k) % 19 else STEEL)
		g.box(k, y + h - 4, 3, 4, STEEL)


func marquee(g, x, y, c, msg, t):
	var half = msg.length() * 2 + 5
	g.plate(x - half, y, half * 2, 11, c, INK)
	g.label(msg, x, y + 3, c if int(t * 9 + x) % 45 else STEEL, 1, true)
	g.box(x - half + 3 + int(t * 12) % (half * 2 - 8), y + 10, 3, 1, SNOW)


func cabin(g, x, y, w, t):
	g.plate(x + 3, y + 1, w - 6, 20, INK, Color("302056"))
	for j in range(x + 7, x + w - 12, 9):
		g.box(j, y + 7, 7, 8, INK)
		g.box(j + 1, y + 8, 5, 5, Color("5a55a0"))
		g.box(j + 1, y + 8, 5, 1, Color("e691fa"))
	g.box(x + 8, y + 17, w - 16, 1, PINK)
	kitten(g, x + 10, y + 14, t)
	g.box(x + w / 2 - 3, y + 6, 7, 11, INK)
	g.box(x + w / 2, y + 6, 1, 11, Color("635392"))
	g.box(x + 6, y + 17, 2, 2, SNOW if int(t * 3) % 2 else PINK)


func fan(g, x, y, r, c, t):
	for radius in [r, r - 2, r - 3]:
		for j in range(-radius, radius + 1):
			var d = roundi(sqrt(radius * radius - j * j))
			g.box(x - d, y + j, 2 * d + 1, 1, STEEL if radius == r - 2 else INK)
	for k in 5:
		var dir = Vector2.RIGHT.rotated(t * 2.7 + TAU * k / 5)
		for j in range(2, r - 3):
			var pt = dir.rotated(j * 0.034) * j
			g.box(x + pt.x - 1, y + pt.y - 1, 3, 3, Color("296379"))
			g.box(x + pt.x, y + pt.y, 1, 1, Color(c, 0.45))
	g.box(x - 2, y - 2, 5, 5, INK)
	g.box(x - 1, y - 1, 3, 3, c)


# Tiny commuters have no visor, tag or outline like the fighters.
func kitten(g, x, y, t):
	g.stamp(
		["c...c", "ccccc", "cecec", "ccccc"],
		x - 2,
		y - 4,
		{"c": INK, "e": AMBER if int(t * 4 + x) % 17 else INK}
	)


func express(g, t):
	g.box(0, 116, 320, 4, INK)
	for j in 6:
		var x = posmod(j * 84 + int(t * 80), 504) - 90
		g.plate(x, 91, 83, 25, INK, Color("44203f"))
		g.box(x + 1, 94, 81, 1, Color("b44253"))
		g.box(x + 2, 110, 78, 2, Color("c46246"))
		for k in range(5, 75, 12):
			g.box(x + k, 97, 10, 10, INK)
			g.box(x + k + 1, 98, 8, 7, Color("b35b58"))
			g.box(x + k + 1, 98, 8, 1, AMBER)
			if (k + j) % 5 == 0:
				kitten(g, x + k + 5, 104, t)
			else:
				g.box(x + k + 2 + (j + k) % 4, 101, 3, 5, Color("572542"))


func freight(g, x, y, w, c):
	g.plate(x + 1, y, w - 2, 17, INK, c.darkened(0.42))
	for k in range(x + 4, x + w - 4, 5):
		g.box(k, y + 5, 3, 9, c.darkened(0.2))
		g.box(k, y + 5, 1, 9, c.darkened(0.48))
	g.box(x + 5, y + 7, 12, 6, INK)
	g.label("FX", x + 7, y + 7, AMBER)


func noodle(g, x, y, w, t):
	g.box(x + 3, y + 4, w - 6, 25, Color("481935"))
	for j in range(5, w - 8, 8):
		g.box(x + j, y + 7, 7, 12, Color("bd3f54"))
		g.box(x + j + 3, y + 9, 1, 6, Color("ffc57a"))
	g.box(x + 3, y + 22, w - 6, 3, AMBER)
	for k in [x + 8, x + w - 9]:
		g.plate(k - 3, y + 9, 7, 10, INK, Color("ed583e"))
		g.box(k - 1, y + 10, 3, 7, Color("ffba6c"))
	kitten(g, x + w / 2, y + 22, t)
	for j in 12:
		var dy = posmod(j * 4 + int(t * 8), 17)
		g.box(
			x + 15 + (j % 3) * 8 + 2 * sin(t * 3 + dy),
			y + 22 - dy,
			2,
			2,
			Color(SNOW, 0.36 - dy * 0.017)
		)


func market(g, x, y, w, t, i):
	for px in [x + 4, x + w - 6]:
		g.box(px, y, 3, 29, INK)
		g.box(px + 1, y, 1, 26, Color("95414f"))
	g.box(x + 3, y + 23, w - 6, 4, INK)
	for j in range(x + 8, x + w - 10, 6):
		var c = [PINK, JADE, AMBER][(j / 6 + i) % 3]
		g.box(j, y + 20, 5, 3, c.darkened(0.45))
		g.box(j + 1, y + 19, 2, 1, c)
		if (j + i) % 4 == 0:
			g.box(j, y + 5, 1, 4, INK)
			g.plate(j - 2, y + 9, 6, 7, INK, c)
	if i % 2 == 0:
		kitten(g, x + w / 2 + roundi(sin(t + i) * 4), y + 20, t)
	g.box(x + 6, y + 26, w - 12, 1, Color("b55743"))


func blimp(g, t):
	var x = roundi(fposmod(t * 14, 640)) - 80
	for y in range(-10, 11):
		var half = roundi(sqrt(101 - y * y) * 3.2)
		g.box(x - half, 60 + y, half * 2, 1, Color("773557") if y < 0 else Color("411d47"))
	g.box(x - 9, 70, 17, 4, INK)
	g.label("SKY MART", x, 57, Color("ffb566"), 1, true)
	g.box(x - 34, 53, 6, 12, Color("b94861"))


func spillway(g, t):
	for x in [118, 466]:
		g.box(x - 6, 67, 70, 260, DEEP)
		g.box(x, 67, 58, 260, Color("135184"))
		for k in 19:
			var px = x + 3 * k
			g.box(px, 67, 2, 260, Color("236699"))
			for j in 4:
				var y = 67 + posmod(j * 68 + k * 17 + int(t * (65 + 3 * k)), 260)
				g.box(px, y, 1, 8 + k % 11, Color("4d9bcc"))
		g.box(x - 6, 65, 70, 7, INK)
		g.box(x, 72, 58, 2, Color("62afc4"))
