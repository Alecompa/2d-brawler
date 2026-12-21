extends RefCounted

# A night sorting hall. The moving belts behind the walkways only carry mail.
const IRON = Color("201637")
const STEEL = Color("453060")
const EDGE = Color("9360a5")
const AMBER = Color("ffac3a")
const TEAL = Color("29f0c7")


static func carton(g, x, y, w, c):
	g.box(x, y, w, 10, IRON)
	g.box(x + 1, y + 1, w - 2, 8, c)
	g.box(x + 1, y + 1, w - 2, 1, c.lightened(0.12))
	g.box(x + floori(w / 2.0) - 2, y + 1, 3, 4, c.lightened(0.25))
	g.box(x + 3, y + 6, 4, 2, IRON)


static func backdrop(g):
	for y in range(0, 180, 2):
		g.box(0, y, 320, 2, Color("1c1340").lerp(Color("cb477d"), minf(1, y / 103.0)))
	g.draw_set_transform(g.layer_offset(0.08))
	for i in 22:
		var x = i * 18 - 24
		var h = 16 + (i * 13) % 39
		g.box(x, 109 - h, 16, h, Color("57285c"))
		g.box(x + 9, 104 - h, 4, 6, Color("57285c"))
		for j in range(5, h, 6):
			g.box(x + 2, 109 - h + j, 9, 2, Color("9b437d"))
	for x in range(-20, 370, 34):
		g.box(x, 0, 2, 120, Color("422151"))
	for y in [37, 69, 101]:
		g.box(-20, y, 370, 2, STEEL)
	g.draw_set_transform(g.layer_offset(0.23))
	g.box(-50, 106, 420, 80, IRON)
	for x in range(-40, 390, 32):
		g.box(x, 111, 29, 42, Color("322047"))
		for y in range(113, 150, 4):
			g.box(x + 2, y, 25, 1, STEEL)
	for side in 2:
		var d = 1 - 2 * side
		g.draw_set_transform(Vector2(320 * side, 0) + g.layer_offset(0.25), 0, Vector2(d, 1))
		for col in 3:
			var x = col * 19 - 8
			g.box(x - 2, 5, 2, 166, IRON)
			for j in 9:
				g.box(x, 16 * j + 15, 18, 16, STEEL)
				if (j + col + side) % 4:
					carton(g, x + 1, 16 * j + 20, 16, Color("844862"))
				g.box(x, 16 * j + 30, 18, 2, IRON)
	g.draw_set_transform(Vector2.ZERO)
	g.box(0, 0, 320, 20, IRON)
	for x in range(0, 320, 12):
		g.box(x, 17, 7, 2, STEEL)
	for x in [57, 97, 223, 263]:
		g.box(x, 19, 1, 9, IRON)
		g.box(x - 9, 27, 19, 3, IRON)
		g.box(x - 7, 30, 15, 1, AMBER)
		for y in range(1, 19, 2):
			g.box(x - 7 - y, 30 + y, 15 + y * 2, 2, Color(AMBER, (20 - y) * 0.006))


static func stage(g, s):
	var t = g.clock_time
	# Twin sorting claws and a neon courier seal above the high prize.
	for i in 2:
		var x = 81 + 158 * i
		var y = 44 + roundi(5 * sin(t * 1.8 + PI * i))
		g.box(x - 2, 20, 5, y - 20, IRON)
		g.box(x, 20, 1, y - 20, EDGE)
		g.stamp(
			[
				"..#########..",
				"..#yoyoyoy#..",
				"..#########..",
				".##.......##.",
				"#y#.......#y#",
				"#y#.......#y#",
				".#y#.....#y#.",
				"..##.....##.."
			],
			x - 6,
			y,
			{"#": IRON, "y": AMBER, "o": STEEL}
		)
	g.plate(128, 16, 64, 18, g.PINK, IRON)
	for d in [-1, 1]:
		for i in 3:
			g.box(160 + d * (19 + i * 3) - 5, 28 - 3 * i, 11, 1, TEAL)
	g.stamp(
		[
			"p...........p",
			"pp.........pp",
			"p.ppppppppp.p",
			"p...........p",
			"p..w.....w..p",
			"p..w.....w..p",
			"p.....p.....p",
			".p..pp.pp..p.",
			"..ppppppppp.."
		],
		154,
		20,
		{"p": g.PINK, "w": g.MILK}
	)
	for i in 10:
		var x = posmod(i * 39 + floori(t * 22), 390) - 32
		carton(g, x, 139, 16 + i % 3 * 3, Color("955368") if i % 2 else Color("556496"))
	g.box(0, 149, 320, 5, STEEL)
	for x in range(0, 320, 5):
		g.box(x, 150, 3, 2, EDGE)
	g.box(0, 156, 320, 24, IRON)
	for i in s.floors.size():
		var f = s.floors[i]
		var x = roundi(f[0] * 0.25)
		var y = roundi(f[1] * 0.25)
		var w = roundi((f[2] - f[0]) * 0.25)
		var bay = i in [4, 5]
		g.box(x, y, w, 9, g.INK)
		g.box(x + 1, y + 2, w - 2, 5, STEEL)
		g.box(x, y, w, 2, g.GOLD if bay else TEAL)
		for j in range(3, w - 5, 8):
			if bay or i == 6:
				for k in 4:
					g.box(x + j + 3 - k, y + 3 + k, 3, 1, AMBER if bay else EDGE)
			else:
				g.box(x + j, y + 4, 5, 2, IRON)
		for edge in [x, x + w - 5]:
			g.box(edge, y + 2, 5, 6, IRON)
			g.box(edge + 1, y + 3, 3, 2, g.MILK if bay and sin(t * 6) > 0 else EDGE)
