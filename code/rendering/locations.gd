extends RefCounted

const Maps = preload("res://assets/maps/arenas.gd")


# Static layers are rebuilt only on a stage or whole-pixel parallax change.
# Each map owns its palette. No draw call consumes simulation randomness.
func paint(g, id, rng):
	match id:
		Maps.SHRINE:
			shrine(g, rng)
		Maps.CALDERA:
			caldera(g, rng)
		Maps.ORBIT:
			orbit(g, rng)
	g.draw_set_transform(Vector2.ZERO)


func sky(g, a, b, c, h):
	for y in range(0, 180, 2):
		var color = Color(a).lerp(Color(b), minf(1, y / float(h)))
		if y > h:
			color = Color(b).lerp(Color(c), (y - h) / (180.0 - h))
		g.box(0, y, 320, 2, color)


func oval(g, x, y, w, h, color):
	for i in range(-h, h + 1):
		var half = roundi(w * sqrt(1.0 - pow(i / (h + 0.25), 2)))
		g.box(x - half, y + i, half * 2 + 1, 1, color)


func ridge(g, base, amplitude, c):
	for x in range(-32, 352, 2):
		var y = (
			base + amplitude * (sin(x * 0.058 + base) + 0.4 * sin(x * 0.106) + 0.16 * cos(x * 0.38))
		)
		g.box(x, y, 2, 220 - y, c)


func shrine(g, rng):
	sky(g, "431b65", "ff8380", "371a4c", 96)
	g.draw_set_transform(g.layer_offset(0.06))
	for r in [38, 32, 28]:
		oval(g, 202, 56, r, r, Color("ffbb802a"))
	oval(g, 202, 56, 24, 24, Color("ffbd84"))
	for i in 36:
		var x = rng.randi_range(-25, 316)
		var y = rng.randi_range(23, 100)
		g.box(x, y, rng.randi_range(14, 48), 1, Color("ffb89970"))
		g.box(x + 8, y - 2, rng.randi_range(5, 22), 2, Color("ffb89955"))
	# Snow cap with broken ridges on the sunlit slope.
	g.draw_set_transform(g.layer_offset(0.105))
	for x in range(32, 272):
		var d = x - 145
		var y = (
			47 + maxf(0, abs(d) - 9) * 0.82 - pow(d * 0.05, 2) + 2 * sin(x * 0.13) + sin(x * 0.31)
		)
		g.box(x, y, 1, 160 - y, Color("5a336b") if d < sin(y * 0.35) * 6 else Color("8c416c"))
		if abs(d) < 38:
			g.box(
				x,
				y,
				1,
				17 - abs(d) * 0.55 + sin(x * 0.75) * 4,
				Color("c36a91") if d < 0 else Color("ffaf99")
			)
	ridge(g, 105, 9, Color("532657"))
	g.draw_set_transform(g.layer_offset(0.19))
	ridge(g, 122, 10, Color("361943"))
	# The torii's eaves curve upward in stepped tile courses.
	var timber = Color("7a204a")
	var shadow = Color("2a163a")
	for x in [98, 222]:
		g.box(x - 5, 56, 11, 101, shadow)
		g.box(x - 4, 56, 7, 93, timber)
		g.box(x + 2, 57, 1, 87, Color("ce4664"))
		g.box(x - 7, 134, 15, 28, shadow)
		g.box(x - 7, 56, 15, 5, shadow)
	g.box(78, 69, 164, 5, shadow)
	g.box(78, 69, 164, 2, timber)
	for x in range(-91, 92):
		var y = 51 - roundi(8 * pow(abs(x) / 91.0, 4))
		g.box(160 + x, y, 1, 7, shadow)
		g.box(160 + x, y, 1, 1, Color("eb6680"))
		g.box(160 + x, y + 6, 1, 4, timber)
	g.plate(153, 54, 15, 17, shadow, timber)
	g.stamp(["c.c.c", "ccccc", "..c..", "ccccc", "c.c.c", "ccccc"], 158, 60, {"c": Color("ffc26d")})
	for x in range(103, 218):
		var sag = roundi(12 * sin((x - 103) * PI / 114))
		g.box(x, 75 + sag, 1, 1, shadow)
		if x % 19 == 8:
			g.box(x, 76 + sag, 2, 5, Color("dc909e"))
			g.box(x - 2, 80 + sag, 3, 3, Color("dc909e"))
	# Branches and blossom clusters frame both sides.
	for side in 2:
		var dir = 1 - 2 * side
		g.draw_set_transform(Vector2(320 * side, 0) + g.layer_offset(0.31), 0, Vector2(dir, 1))
		for x in range(-24, 74):
			var y = 87 - x * 0.66 + 3 * sin(x * 0.18)
			g.box(x, y, 1, 15 - x * 0.2, shadow)
			if x < 35:
				g.box(x, 36 + x * 1.1, 1, 7, shadow)
		for i in 59:
			var x = rng.randi_range(-26, 77)
			var y = rng.randi_range(5, 55) - maxi(0, x - 33) * 0.35
			var w = rng.randi_range(5, 13)
			var c = [Color("651944"), Color("aa265c"), Color("e14377")][i % 3]
			g.box(x - w, y, w * 2, 7, c)
			g.box(x - w + 3, y - 3, w * 2 - 6, 13, c)
			for k in 5:
				g.box(x + rng.randi_range(-w, w), y + rng.randi_range(-3, 9), 2, 2, Color("ff88a0"))
		for x in [23, 59]:
			var y = 80 if x == 23 else 59
			g.box(x, 43, 1, y - 43, shadow)
			g.plate(x - 4, y, 9, 13, shadow, Color("ef5363"))
			g.box(x - 2, y + 2, 5, 8, Color("ffad70"))
			g.box(x, y + 13, 1, 4, Color("ff6663"))


func caldera(g, rng):
	sky(g, "200f36", "e43c38", "ff982d", 116)
	g.draw_set_transform(g.layer_offset(0.07))
	for i in 44:
		var x = rng.randi_range(-40, 320)
		var y = rng.randi_range(25, 92)
		g.box(x, y, rng.randi_range(22, 80), 2, Color("4e173d55"))
	ridge(g, 102, 17, Color("8a253e"))
	# Plume, broken crater rim, branching lava channels.
	for i in 18:
		oval(
			g, 156 + rng.randi_range(-i * 2, i * 2), 49 - i * 3, 11 + i, 8 + i / 2, Color("441435")
		)
	for x in range(-16, 336):
		var d = abs(x - 160)
		var y = 49 + maxi(0, d - 21) * 0.63 + sin(x * 0.4) * 1.5 + sin(x * 0.12) * 2
		g.box(x, y, 1, 190 - y, Color("4a1533"))
		g.box(x, y, 1, 3, Color("be2738"))
		if d < 22:
			g.box(x, y - 2, 1, 5, Color("ff9f3c"))
	for strand in 7:
		var x = 142 + strand * 6
		for y in range(50, 149):
			x += rng.randi_range(-1, 1) + (strand - 3) * 0.28
			g.box(x - 2, y, 6, 1, Color("aa2035"))
			g.box(x, y, 2, 1, Color("f84b26"))
	g.draw_set_transform(g.layer_offset(0.17))
	ridge(g, 121, 15, Color("2d1029"))
	g.box(-20, 138, 360, 60, Color("ff5424"))
	for i in 100:
		g.box(
			rng.randi_range(-24, 318),
			rng.randi_range(138, 170),
			rng.randi_range(3, 27),
			2,
			Color("ffad32") if i % 2 else Color("b62433")
		)
	for side in 2:
		g.draw_set_transform(
			Vector2(320 * side, 0) + g.layer_offset(0.32), 0, Vector2(1 - 2 * side, 1)
		)
		for x in range(-24, 98, 6):
			var y = 82 + x * 0.76 + rng.randi_range(-14, 15)
			g.box(x, y, 6, 190 - y, Color("170d25"))
			g.box(x, y, 6, 2, Color("8b213d"))
			g.box(x + 5, y, 1, 18, Color("561532"))
		for x in range(-26, 119, 5):
			var h = rng.randi_range(27, 54) - x * 0.3
			g.box(x, -20, 5, h + 20, Color("190d27"))
			g.box(x + 1, h, 3, 6, Color("190d27"))
		for x in [22, 85]:
			for i in 15 if x == 22 else 6:
				g.plate(x, 12 + i * 7, 6, 9, Color("250d23"), Color("631832"))
				g.box(x + 2, 18 + i * 7, 2, 5, Color("210f28"))


func orbit(g, rng):
	sky(g, "060d31", "2b2266", "076888", 100)
	for i in 210:
		var x = rng.randi_range(0, 319)
		var y = rng.randi_range(15, 159)
		g.box(x, y, 1, 1, Color("b1b8ff"))
		if i % 23 == 1:
			g.box(x - 1, y, 3, 1, g.DIM)
			g.box(x, y - 2, 1, 5, g.DIM)
	g.draw_set_transform(g.layer_offset(0.09))
	oval(g, 68, 46, 13, 13, Color("89a6dc"))
	oval(g, 65, 48, 12, 12, Color("414a92"))
	var x0 = 178
	var y0 = 86
	for r in [63, 58, 54]:
		oval(g, x0, y0, r, r, Color("6985fd19"))
	# Tilted ice rings pass behind and in front of the gas giant.
	for front in 2:
		for x in range(-131, 132):
			var reach = sqrt(1 - pow(x / 132.0, 2))
			var y = y0 - x * 0.24 + (18 if front else -18) * reach
			g.box(x0 + x, y, 1, 10 * reach, Color("686cc8"))
			g.box(x0 + x, y + 2 * reach, 1, 4 * reach, Color("a5c7e9"))
			g.box(x0 + x, y + 12 * reach, 1, 2 * reach, Color("b896da"))
		if front:
			break
		for y in range(-52, 53):
			var half = roundi(sqrt(2730 - y * y))
			var lit = roundi(half * (1.13 - y * 0.008) - 0.24 * (52 - half))
			lit = clampi(lit, 0, 2 * half)
			var c = [Color("4485bf"), Color("54b5cb"), Color("3773b6"), Color("3667a3")][posmod(
				floori(y * 0.18 + 0.5 * sin(y)), 4
			)]
			g.box(x0 - half, y0 + y, half * 2, 1, Color("18174a").lerp(c, 0.28))
			g.box(x0 + half - lit, y0 + y, lit, 1, c)
			g.box(x0 + half - 2, y0 + y, 2, 1, Color("82dbea"))
	g.draw_set_transform(g.layer_offset(0.27))
	for i in 33:
		var x = rng.randi_range(-28, 350)
		var y = rng.randi_range(142, 181) if i > 7 else rng.randi_range(19, 46)
		var w = rng.randi_range(4, 17)
		for j in w:
			var bevel = maxi(0, abs(2 * j - w) - w / 2)
			var left = x + bevel + int(j < w / 3)
			var width = w + 5 - 2 * bevel
			g.box(left, y + j, width, 1, Color("14132e"))
			g.box(
				left + 1,
				y + j,
				width - 3,
				1,
				Color("605b9c") if j < 2 else Color("302953") if j < w * 0.68 else Color("201d42")
			)
			g.box(left + width - 2, y + j, 2, 1, Color("484376"))
		if w >= 9:
			g.box(x + 3, y + 4, 5, 3, Color("15183a"))
			g.box(x + 4, y + 7, 3, 1, Color("524780"))
			g.box(x + w, y + w - 5, 2, 2, Color("15183a"))


func motion(g, id, t):
	g.traffic.draw_set_transform(g.layer_offset(0.23))
	for i in 32:
		var speed = 9 + i % 7
		match id:
			Maps.SHRINE:
				var x = posmod(roundi(37 * i + t * speed * 0.6 + 7 * sin(t * 1.6 + i)), 360) - 20
				var y = posmod(roundi(49 * i + t * speed), 200) - 10
				g.stripe(x, y, 2, 1, Color("ffacbf"))
				g.stripe(x + int(sin(t * 4 + i) > 0), y + 1, 1, 1, Color("ff6c91"))
			Maps.CALDERA:
				var y = 160 - posmod(roundi(i * 43 + t * speed * 2), 164)
				var x = 160 + (i % 2 * 2 - 1) * (i * 5 + 5 * sin(i + t))
				g.stripe(x, y, 1, 2 + i % 3, Color("ff6a30"))
				g.stripe(x, y + 2, 1, 1, Color("ffbc50"))
			Maps.ORBIT:
				var x = posmod(roundi(t * speed + 151 * i), 370) - 25
				var y = posmod(roundi(73 * i - t * speed * 0.33), 187)
				g.stripe(x, y, 1, 1, Color("b7cfff"))
				if i % 8 == 0:
					for k in 5:
						g.stripe(x - 3 * k, y + k, 3, 1, Color(g.MINT, 0.5 - k * 0.1))


func platform(g, id, x, y, w):
	var color = {Maps.SHRINE: Color("ff89b4"), Maps.CALDERA: Color("ffab38"), Maps.ORBIT: g.MINT}[id]
	g.box(x, y, w, 7, g.INK)
	g.box(x + 3, y + 7, w - 6, 2, g.INK)
	g.box(x, y, w, 1, g.MILK)
	g.box(x, y + 1, w, 1, color)
	match id:
		Maps.SHRINE:
			g.box(x + 2, y + 3, w - 4, 3, Color("9d2554"))
			for k in range(x + 3, x + w - 5, 6):
				g.box(k, y + 3, 4, 2, Color("ff724f"))
				g.box(k + 1, y + 5, 2, 2, Color("461437"))
			for k in [x + 5, x + w - 10]:
				g.box(k, y + 6, 5, 6, g.INK)
				g.box(k + 1, y + 7, 3, 4, g.GOLD)
		Maps.CALDERA:
			for k in range(x + 2, x + w - 5, 6):
				var h = 3 + posmod(k * 7, 5)
				g.box(k, y + 3, 6, h + 1, g.INK)
				g.box(k, y + 3, 5, h - 1, Color("6d3444"))
				g.box(k, y + 3, 4, 1, Color("bc5650"))
				if k % 4 == 0:
					g.box(k + 3, y + h + 2, 2, 2, Color("ff5d21"))
		Maps.ORBIT:
			g.box(x + 2, y + 3, w - 4, 3, Color("556594"))
			for k in range(x + 5, x + w - 8, 9):
				g.box(k, y + 3, 6, 3, Color("192146"))
				g.box(k + 1, y + 4, 4, 1, color)
			for k in [x + 4, x + w - 12]:
				g.box(k, y + 8, 8, 3, g.INK)
				g.box(k + 1, y + 10, 6, 1, color)
				g.box(k + 2, y + 11, 4, 2 + roundi(sin(g.clock_time * 15)), Color(color, 0.5))
