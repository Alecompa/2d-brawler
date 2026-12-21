extends RefCounted

const Plans = preload("res://assets/maps/districts.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const Rules = preload("res://code/gameplay/districts.gd")
const AMBER = Color("ffc24a")
const IRON = Color("4a3043")
const ICE = Color("a6fbff")
const ARC = Color("a7ff75")
const LAKE = Color("33edd5")


static func disc(g, x, y, r, color):
	for j in range(-r, r + 1):
		var w = floori(sqrt(r * r - j * j))
		g.box(x - w, y + j, 2 * w + 1, 1, color)


static func gradient(g, a, b):
	for y in range(0, 180, 3):
		g.box(0, y, 320, 3, Color(a).lerp(Color(b), y / 180.0))


static func city(g, y, c, lamp):
	for i in 26:
		var x = i * 13 - 6
		var h = posmod(i * i * 17 + 13, 43)
		g.box(x, y - h, 16, 200 - y + h, c)
		g.box(x + 4, y - h - 4, 9, 6, c)
		g.box(x + 6, y - h - 11, 1, 9, c)
		for j in 8:
			if (i + j) % 3:
				g.box(x + 2, y - h + 4 + j * 5, 3, 1, lamp)
				g.box(x + 9, y - h + 4 + j * 5, 3, 1, lamp)


static func backdrop(g, id):
	match id:
		Maps.SKYHOOK:
			gradient(g, "6c3272", "ffbc67")
			disc(g, 240, 83, 35, Color("f78f6c"))
			disc(g, 240, 83, 29, Color("ffdb88"))
			for j in 12:
				g.box(j * 97 % 320, 58 + j * 9, 65, 2, Color("fcbea353"))
			city(g, 136, Color("9f5169"), Color("ff9f87"))
			city(g, 170, Color("533059"), Color("de7273"))
			# Counterweight and triangular lattice.
			for j in 16:
				g.box(19, j * 12, 16, 2, IRON)
				for k in 12:
					g.box(21 + k, j * 12 + k, 2, 1, IRON)
					g.box(32 - k, j * 12 + k, 2, 1, Color("813d46"))
			for x in [18, 33]:
				g.box(x, 0, 3, 180, IRON)
				g.box(x, 0, 1, 180, AMBER)
			for i in 25:
				var x = i * 12
				g.box(x, 28, 12, 10, IRON)
				for k in 6:
					g.box(x + k, 29 + k, 2, 2, AMBER)
					g.box(x + k + 6, 34 - k, 2, 2, AMBER)
			g.box(0, 27, 300, 2, AMBER)
			g.box(0, 36, 300, 2, AMBER)
			g.plate(39, 38, 21, 17, IRON, Color("ea8635"))
			g.box(42, 40, 15, 8, Color("342341"))
			g.box(44, 40, 4, 8, Color("ba6176"))
			g.box(52, 40, 2, 8, Color("ba6176"))
			g.box(4, 38, 12, 20, IRON)
			g.box(295, 23, 3, 4, g.PINK)
		Maps.HARBOUR:
			polar_port(g)
		Maps.STORM:
			gradient(g, "201849", "973395")
			for i in 18:
				disc(g, i * 20, 54 + posmod(i * 31, 34), 25, Color("412665"))
				disc(g, i * 20, 43 + posmod(i * 29, 34), 25, Color("302159"))
			city(g, 147, Color("542b77"), Color("92578f"))
			city(g, 176, Color("221e4a"), Color("9163a9"))
			for x in [36, 284]:
				for j in 9:
					g.box(x - 9, 46 + j * 14, 18, 2, g.NAVY)
					for k in 14:
						g.box(x - 7 + k, 46 + j * 14 + k, 2, 1, Color("533e84"))
				for dx in [-9, 7]:
					g.box(x + dx, 46, 2, 134, g.NAVY)
				for j in 4:
					g.box(x - 13 + j, 62 + j * 24, 26 - j * 2, 3, Color("6b6094"))
			for x in [149, 158, 167]:
				g.box(x, 78, 4, 102, Color("252345"))
				g.box(x, 78, 1, 102, Color("5b488b"))
			# Fork tips flank the crown so neither the loot nor cats hide both.
			for side in [-1, 1]:
				var tine = 160 + side * 36
				g.box(tine - 2, 39, 5, 23, g.NAVY)
				g.box(tine, 40, 1, 21, Color("9b78c2"))
				g.plate(tine - 3, 35, 7, 7, g.NAVY, ARC)
				for k in 4:
					g.box(tine - 4, 44 + k * 4, 9, 2, Color("7959ab"))
				for k in 36:
					g.box(tine - side * k, 61 + k / 3, 2, 4, g.NAVY)
					g.box(tine - side * k, 61 + k / 3, 2, 1, Color("a594d6"))
			g.box(157, 60, 7, 51, g.NAVY)
			g.box(159, 60, 2, 49, Color("8c7fbf"))
		Maps.FLOOD:
			gradient(g, "193459", "f9867e")
			disc(g, 206, 61, 20, Color("ffd2a5"))
			city(g, 114, Color("604568"), Color("d77765"))
			# Canal houses mirrored around a floodgate.
			for x in [-12, 42, 96, 182, 236, 290]:
				var y = 52 + posmod(x * 11, 44)
				var wall = Color("4f3153") if x % 4 else Color("7c3d53")
				g.box(x, y, 42, 171 - y, wall)
				for j in 7:
					g.box(x + j * 3, y - j * 3, 42 - j * 6, 3, wall)
					g.box(x + j * 3, y - j * 3, 3, 3, Color("cf7764"))
				for j in 4:
					for k in 3:
						var wx = x + 5 + k * 11
						var wy = y + 6 + j * 21
						g.box(wx, wy, 7, 13, Color("332e53"))
						if (x + j + k) % 3:
							g.box(wx + 1, wy + 1, 5, 7, Color("e89265"))
							g.box(wx, wy + 4, 7, 1, wall)
			g.box(135, 82, 50, 98, g.NAVY)
			for j in 12:
				g.box(139, 86 + 8 * j, 42, 5, Color("394062"))
			g.box(0, 162, 320, 18, Color("174765"))


# Layered fjord behind the polar port. The skyline steps down to the
# icebreaker's wheelhouse to keep the middle sightline open.
static func polar_port(g):
	gradient(g, "100e3e", "923c94")
	for i in 83:
		g.box((i * 121 + 17) % 320, i * i * 7 % 83, 1, 1, Color("98ceff9b"))
	for x in range(0, 320, 2):
		var y = roundi(37 + 6 * sin(x * 0.045) + 4 * cos(x * 0.09))
		var h = roundi(8 + 4 * sin(x * 0.21))
		g.box(x, y - h, 2, h, Color("38e7e112"))
		g.box(x, y, 2, h, Color("3cdef42f"))
		g.box(x, y, 2, 1, Color("6cfff887"))
	for r in [31, 26, 22]:
		disc(g, 106, 49, r, Color("f155b51c"))
	for j in range(-19, 20):
		if j in [1, 6, 10, 13, 15, 17]:
			continue
		var w = floori(sqrt(19 * 19 - j * j))
		g.box(106 - w, 49 + j, 2 * w + 1, 1, Color("ffceba").lerp(Color("f15aaf"), (j + 19) / 38.0))
	for x in 320:
		var y = 93 - roundi(23 * absf(sin(0.06 * x)) + 8 * sin(0.12 * x))
		g.box(x, y, 1, 120 - y, Color("49356f"))
		if y < 74:
			g.box(x, y, 1, 1 + x % 4, Color("a592cc"))
	city(g, 112, Color("372c66"), Color("9668b6"))
	for tower in [[-6, 55, 22], [15, 32, 24], [35, 57, 34], [65, 77, 29],
				[214, 64, 32], [237, 40, 25], [258, 56, 27], [280, 28, 19], [299, 68, 28]]:
		var x = tower[0]
		var y = tower[1]
		var w = tower[2]
		var neon = Color("38c2de") if x % 2 else Color("f553ae")
		g.box(x + 5, y - 6, w - 11, 9, Color("191d49"))
		g.box(x + 8, y - 14, 1, 10, Color("171637"))
		g.box(x + 8, y - 14, 1, 2, neon)
		g.box(x, y, w, 120 - y, Color("18183b"))
		g.box(x + w - 6, y, 6, 120 - y, Color("25285a"))
		g.box(x, y, w - 6, 1, neon)
		for j in range(y + 4, 111, 5):
			for k in range(x + 2, x + w - 8, 4):
				var lamp = Color(neon, 0.62) if (k * j + x) % 7 < 2 else Color("373471")
				g.box(k, j, 2, 2, lamp)
		g.box(x + w - 4, y + 3, 1, w, neon)
		g.box(x + w - 4, y + w + 6, 1, 4, neon)
	for ad in [[11, 47, "ICE", Color("35e7ef")], [268, 38, "CAT", Color("ff5fbd")]]:
		var x = ad[0]
		var y = ad[1]
		g.box(x - 2, y - 2, 14, 35, Color(ad[3], 0.20))
		g.plate(x, y, 10, 31, ad[3], g.INK)
		for j in 3:
			g.label(ad[2][j], x + 5, y + 4 + j * 9, ad[3], 1, true)
	g.box(0, 116, 320, 64, Color("101737"))
	g.box(0, 116, 320, 2, Color("4c4a99"))
	for j in 132:
		g.box(j * 91 % 320, 119 + j * 7 % 45, 9 + j % 8, 1, Color("25245a"))
	icebreaker(g)


static func icebreaker(g):
	var purple = Color("42326c")
	var hull = Color("171731")
	var stripe = Color("eb338f")
	var glow = Color("44dcf9")
	# Antenna array, twin stacks, freight and a glazed bridge.
	g.box(176, 31, 2, 42, hull)
	g.box(171, 40, 12, 2, hull)
	g.box(174, 33, 6, 2, stripe)
	g.box(174, 47, 8, 1, glow)
	g.box(175, 29, 4, 3, stripe)
	for x in [114, 125]:
		g.box(x, 53, 8, 36, hull)
		g.box(x - 1, 51, 10, 5, purple)
		g.box(x - 1, 52, 10, 2, glow)
		g.box(x, 60, 8, 4, stripe)
		g.box(x, 65, 8, 1, stripe)
	g.plate(137, 65, 57, 24, hull, purple)
	g.plate(152, 55, 43, 13, hull, Color("2a1f4b"))
	g.plate(144, 60, 59, 15, hull, Color("282052"))
	for j in 8:
		g.box(147 + j * 7, 63, 5, 6, Color("2188ac"))
		g.box(147 + j * 7, 63, 5, 2, glow)
	g.box(143, 59, 60, 2, Color("adccea"))
	g.box(143, 74, 57, 1, stripe)
	for j in 11:
		g.box(140 + j * 4, 79, 2, 2, Color("ff975f"))
	for i in 3:
		var x = 70 + 22 * i
		g.plate(x, 76, 22, 12, hull, purple)
		g.box(x + 1, 76, 20, 1, Color("93b6ef"))
		for j in 5:
			g.box(x + 2 + j * 4, 78, 2, 7, Color("29234c"))
	# Sloping prow with ice-cutting teeth.
	for j in 36:
		var l = 61 + j / 2
		var r = 261 - j
		g.box(l, 84 + j, r - l, 1, hull if j < 23 else Color("692157"))
		g.box(r - 26, 84 + j, 24, 1, purple)
		g.box(r - 6, 84 + j, 3, 1, glow if j < 22 else stripe)
		if j > 18:
			g.box(r, 84 + j, j % 6, 1, Color("8ba3da"))
	g.box(61, 84, 200, 2, Color("acbfe5"))
	g.box(63, 87, 190, 2, stripe)
	g.box(64, 90, 188, 1, Color("8c3171"))
	for j in 15:
		g.box(82 + j * 9, 94, 5, 3, Color("fa9b68") if j % 4 else glow)
	g.label("NX-07", 94, 109, glow)
	g.box(119, 111, 88, 2, stripe)
	g.box(119, 114, 63, 1, stripe)
	g.box(71, 119, 166, 2, Color("5e76a9"))
	for j in 19:
		g.box(223 + (j * 11 % 36), 107 + j % 13, 4, 2, Color("728cd1"))


static func skyhook(g, s):
	var m = s.machines
	var f = m.drawn_floor(s, Plans.GIRDER, g.game.render_fraction())
	var x = roundi((f[0] + f[2]) / 8.0)
	g.plate(x - 9, 33, 18, 8, IRON, AMBER)
	for dx in [-6, 5]:
		g.box(x + dx, 35, 3, 3, IRON)
		g.box(x + dx, 41, 1, 36, IRON)
	g.plate(x - 4, 76, 9, 7, IRON, AMBER)
	for i in 16:
		g.box(x - i, 82 + i, 1, 2, IRON)
		g.box(x + i, 82 + i, 1, 2, IRON)
	if m.enabled:
		for j in range(91, 230, 6):
			g.box(j - 1, 79, 4, 3, IRON)
			g.box(j, 80, 2, 1, AMBER)
		var dock = 229 if fposmod(m.time, 6.0) < 3.0 else 91
		g.plate(dock - 4, 83, 9, 7, IRON, g.NAVY)
		for k in 3:
			g.box(dock - k, 87 - k, k * 2 + 1, 1, g.GOLD)
	for x0 in [8, 24, 288, 304]:
		g.box(x0, 100, 4, 62, IRON)
		g.box(x0, 100, 1, 62, AMBER)


static func harbour(g, s):
	for x in [118, 129]:
		for i in 6:
			var age = fposmod(g.clock_time * 7 + i, 6)
			g.box(x - age * 2, 50 - age * 2, age + 1, 2, Color(ICE, (6 - age) * 0.08))
	for x in [16, 106, 192, 254, 273]:
		for j in 17:
			var dx = sin(g.clock_time * 3 + j * 2 + x)
			var c = Color("38e7e1") if x in [16, 254] else Color("f155b5")
			g.box(x + dx * 6, 121 + j * 3, 10 + dx * 8, 1, Color(c, 0.45 - j * 0.02))
	g.box(175, 29, 4, 3, g.MILK if fposmod(g.clock_time, 1.4) < 0.14 else g.PINK)
	for j in 59:
		var y = posmod(j * 47 + int(g.clock_time * (9 + j % 8)), 180)
		g.box(posmod(j * 79 + y / 4, 320), y, 1, 1, Color("d2f3ffac"))
	for i in Plans.FLOES:
		var f = s.floors[i]
		var x = f[0] / 4
		var timer = s.machines.timers.get(i, 0)
		if timer > 0:
			for j in range(x, f[2] / 4, 5):
				g.box(j, 135, 2, 1, ICE if timer < 1 else Color("5984be"))
			continue
		var w = (f[2] - f[0]) / 4
		for j in 9:
			g.box(x + j, 135 + j, w - j * 2, 1, Color("4085ac") if j > 4 else ICE)
		for j in range(x + 4, x + w - 3, 8):
			g.box(j, 139, 2, 2 + j % 8, Color("76dbe4"))
		g.box(x, 135, w, 1, g.MILK)
		if timer < 0:
			for j in roundi(1 + 8 * (1.0 + timer / Plans.CRACK_TIME)):
				for k in 7:
					var crack = x + w / 2 + (j + 1) / 2 * 4 * (1 if j % 2 else -1)
					g.box(crack + abs(k - 3), 135 + k, 2, 1, g.INK)
			g.box(x, 134, w, 1, g.PINK if timer > -0.3 else g.GOLD)


static func storm(g, s):
	for i in 68:
		var y = posmod(i * 83 + int(g.clock_time * 106), 182)
		g.box(posmod(i * 79 - y / 4, 320), y, 1, 3, Color("bca6ee66"))
	if not s.machines.enabled:
		return
	var t = fposmod(s.machines.time, Plans.CYCLE)
	if t < Plans.WARNING or t >= Plans.DISCHARGE + 0.18:
		return
	var hot = t >= Plans.DISCHARGE
	var span = roundi(81 * smoothstep(Plans.WARNING, Plans.DISCHARGE, t))
	for side in [-1, 1]:
		for i in span:
			var x = 160 + i * side
			g.box(x, 112, 1, 3, g.MILK if hot else ARC)
			if hot:
				g.box(x, 108 + (i * 17 % 5), 1, 3, ARC)
		g.box(158 + side * span, 108, 4, 5, g.GOLD)
	for side in [-1, 1]:
		for j in range(17, 36):
			var x = 160 + side * (36 + roundi(sin(j * 0.6 + floor(t * 19)) * 3))
			g.box(x, j, 3, 1, g.MILK if hot else Color("9de69acf"))
	for j in range(60, 112):
		var x = 160 + roundi(sin(j * 0.51 + floor(t * 18)) * 3)
		g.box(x - 2, j, 5, 1, ARC if hot else Color("6cf68c77"))
		g.box(x, j, 2, 1, g.MILK)


static func flood(g, s):
	var line = roundi(Rules.tide(s.machines.time) / 4.0)
	for x in [133, 182]:
		g.box(x, 102, 5, 66, g.INK)
		for y in range(103, 167, 4):
			g.box(x + 1, y, 3 if y % 8 == 7 else 1, 1, g.MILK)
		g.box(x, line - 2, 5, 3, g.GOLD)
	g.box(0, line, 320, 180 - line, Color("084f77d4"))
	for i in 47:
		var y = line + i * 19 % (180 - line)
		g.box(posmod(i * 117 + int(g.clock_time * 13), 320), y, 11, 1, Color("5696ad"))
	for x in range(0, 320, 4):
		var dy = roundi(sin(x * 0.15 + g.clock_time * 4))
		g.box(x, line + dy, 4, 2, LAKE)
	for i in Plans.GRATES:
		var f = s.floors[i]
		var y = f[1] / 4
		if line > y and line < y + 24 and fposmod(s.machines.time, 8.0) < 3.0:
			g.box(f[0] / 4, y - 2, (f[2] - f[0]) / 4, 1, g.GOLD)


static func stage(g, s):
	var m = s.machines
	var tint = [AMBER, ICE, ARC, LAKE][s.map - Maps.SKYHOOK]
	match s.map:
		Maps.SKYHOOK:
			skyhook(g, s)
		Maps.HARBOUR:
			harbour(g, s)
		Maps.FLOOD:
			flood(g, s)
	for i in s.floors.size():
		if m.missing(i) or (s.map == Maps.HARBOUR and i in Plans.FLOES):
			continue
		var f = m.drawn_floor(s, i, g.game.render_fraction())
		var x = roundi(f[0] / 4.0)
		var y = roundi(f[1] / 4.0)
		var w = roundi(f[2] / 4.0) - x
		g.box(x, y, w, 8, g.INK)
		g.box(x, y, w, 1, g.MILK)
		g.box(x, y + 1, w, 2, g.GOLD if i == 4 else tint)
		match s.map:
			Maps.SKYHOOK:
				for j in range(1, w - 5, 8):
					for k in 4:
						g.box(x + j + k, y + 3 + k, 2, 1, AMBER if i == 5 else Color("a75649"))
				g.box(x, y + 7, w, 1, AMBER)
			Maps.HARBOUR:
				for j in range(2, w - 8, 10):
					g.box(x + j, y + 4, 8, 3, Color("506e93"))
					g.box(x + j, y + 3, 2, 2 + j % 4, ICE)
			Maps.STORM:
				if i != Plans.METAL:
					g.box(x, y + 1, w, 2, Color("fd96db") if i != 4 else g.GOLD)
				for j in range(1, w - 4, 6):
					g.box(x + j, y + 4, 4, 2, Color("59896c") if i == Plans.METAL else g.VIOLET)
			Maps.FLOOD:
				for j in range(2, w - 3, 5):
					g.box(x + j, y + 3, 2, 4, Color("46798f") if i in Plans.GRATES else Color("aa525b"))
	if s.map == Maps.STORM:
		storm(g, s)


# Tint the submerged part of the world after drawing actors. Keep the
# breath display above the cat, clear of the name above its ears.
static func foreground(g, s):
	if not s.machines.enabled:
		return
	var line = roundi(Rules.tide(s.machines.time) / 4.0)
	g.box(0, line, 320, 180 - line, Color("08bada30"))
	for p in s.players:
		if not p.alive or p.submerged <= 0:
			continue
		var point = g.game.screen_pos(p)
		var x = clampi(point.x - 11, 0, 298)
		var y = roundi(point.y - g.tag_height(p, g.game.collection.looks[p.id]) - 16)
		var air = clampf(1.0 - p.submerged / Plans.BREATH, 0, 1)
		var tint = LAKE if air > 0.5 else g.GOLD if air > 0.25 else g.PINK
		for i in 3:
			var rise = fposmod(12 * p.submerged + i * 5, 15)
			var bubble = point.y - 6 - rise
			if bubble > line + 2:
				g.box(point.x + 7 + sin(rise), bubble, 2, 2, Color(ICE, 0.76))
		g.plate(x, y, 22, 6, g.INK, g.NAVY)
		g.box(x + 2, y + 2, ceili(18 * air), 2, tint)
		if air < 0.5:
			g.plate(x + 3, y - 7, 16, 8, g.INK, g.INK)
			g.label("AIR", x + 11, y - 5, tint, 1, true)
