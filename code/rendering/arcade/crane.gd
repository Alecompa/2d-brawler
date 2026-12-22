extends RefCounted

const STEEL = Color("37305a")
const IRON = Color("756486")
const LIGHT = Color("c1b6ca")
const RUST = Color("ad3d44")
const PAINT = Color("ff8937")
const RED = Color("ff415d")
const SHADE = Color("4a1f46")


static func stripes(g, x, y, w, h, color):
	g.box(x, y, w, h, g.INK)
	for i in w:
		for j in h:
			if (i + j) % 8 < 4:
				g.box(x + i, y + j, 1, 1, color)


static func bolt(g, x, y):
	g.box(x - 2, y - 2, 4, 4, g.INK)
	g.box(x - 1, y - 1, 2, 2, LIGHT)
	g.box(x, y, 1, 1, IRON)


static func magnet(g, x, y, open, hot, damaged):
	# A split horseshoe swings out to reveal the latch behind the faceplate.
	for side in [-1, 1]:
		var dx = x + side * (26 if open else 20)
		g.plate(dx - 6, y + 3, 13, 22, g.INK, RUST)
		g.box(dx - 4, y + 4, 8, 15, RED)
		g.box(dx - 4, y + 5, 2, 12, Color("ff9691"))
		g.plate(dx - 7, y + 18, 15, 9, g.INK, LIGHT)
		g.box(dx - 5, y + 23, 11, 3, IRON)
		g.box(dx - 5, y + 25, 11, 1, g.MILK)
		g.plate(dx - 7, y - 7, 15, 16, g.INK, STEEL)
		bolt(g, dx, y + 1)
	# Riveted cat ears and a hard hat with a rotating beacon.
	for side in [-1, 1]:
		var ex = x + side * 15
		for j in 10:
			g.box(ex - j / 2, y - 24 + j, j + 2, 1, g.INK)
			if j > 2:
				g.box(ex - j / 2 + 1, y - 24 + j, j, 1, PAINT)
	g.plate(x - 21, y - 16, 43, 30, g.INK, RUST)
	g.plate(x - 20, y - 16, 41, 25, g.INK, PAINT)
	g.box(x - 17, y - 15, 35, 3, g.GOLD)
	g.plate(x - 7, y - 20, 15, 6, g.INK, STEEL)
	g.plate(x - 4, y - 24, 9, 6, g.INK, RED if hot else IRON)
	g.box(x - 2, y - 23, 3, 2, g.MILK)
	g.plate(x - 23, y - 12, 47, 5, g.INK, g.GOLD)
	g.plate(x - 16, y - 7, 33, 14, g.INK, STEEL)
	g.box(x - 14, y - 6, 29, 11, g.INK)
	if open:
		for i in 12:
			var width = 11 - i
			for side in [-1, 1]:
				g.box(x - width, y + side*i, 1 + width*2, 1, g.MINT if i < 10 else g.MILK)
		g.plate(x - 6, y - 6, 13, 13, g.INK, Color("008e99"))
		g.box(x - 4, y - 1, 9, 3, g.MILK)
		g.box(x - 1, y - 4, 3, 9, g.MILK)
	else:
		for side in [-1, 1]:
			var ex = x + 8*side
			var c = RED if hot or damaged else g.GOLD
			for i in 8:
				g.box(ex + i - 4, y - 2 - (side * (i - 4)) / 2, 1, 4, c)
		g.box(x - 1, y + 2, 3, 2, RED)
		stripes(g, x - 12, y + 9, 25, 4, g.GOLD)
	if damaged:
		g.stamp(["x...","xx..",".xx.",".x..","xxx.","..xx"], x - 17, y - 15, {"x":g.INK})


static func warning(g, b, x, floor_y):
	var w = b.HALF / 4
	var color = RED if b.age % 24 < 12 else g.GOLD
	g.box(x - w, 38, w * 2, floor_y - 38, Color(RED, 0.21))
	for side in [-1, 1]:
		for y in range(40, floor_y, 7):
			g.box(x + side*w - 1, y, 3, 5, g.INK)
			g.box(x + side*w, y, 1, 5, color)
		for j in 4:
			g.box(x + side * (w + 5 + j), floor_y - 18 + j, 2, 8 - 2*j, g.INK)
			g.box(x + side * (w + 5 + j), floor_y - 17 + j, 1, 6 - 2*j, g.MILK)
	stripes(g, x - w, floor_y - 6, w*2, 7, color)
	for j in 3:
		var y = floor_y - 49 + (j*13 + b.age / 4) % 39
		for i in 7:
			g.box(x - 7 + i, y + i, 3, 3, color)
			g.box(x + 5 - i, y + i, 3, 3, color)
	g.plate(x - w, floor_y + 2, w * 2, 5, g.INK)
	g.box(x - w + 1, floor_y + 3, roundi((w * 2 - 2) * b.fraction()), 3, RED)


static func sparks(g, x, y, age, down):
	var t = age / 120.0
	for i in (38 if down else 20):
		var v = Vector2.RIGHT.rotated(i * 2.4) * (57 + i * 19 % 84)
		var pos = (Vector2(x, y) + v*t + Vector2(0, 100*t*t)).round()
		g.box(pos.x, pos.y, 3, 2, [PAINT, g.MINT, g.MILK, g.GOLD][i % 4])


static func paint(g, s):
	var b = s.crane
	var x = roundi(b.x / 4)
	var y = roundi((b.y - 28) / 4)
	var floor_y = b.DECK / 4
	var open = b.phase == "open"
	var hot = b.phase in ["warn", "drop"]
	var down = b.phase == "down"
	var effects = g.game.bindings.impacts
	g.box(0, 18, 320, 162, Color("22143340"))
	g.box(0, floor_y, 320, 28, g.INK)
	g.box(0, floor_y, 320, 2, LIGHT)
	for j in range(0, 320, 16):
		g.box(j + 1, floor_y + 2, 14, 6, STEEL)
		g.box(j + 2, floor_y + 3, 5, 1, IRON)
	for dx in [b.LEFT_DEPOT / 4, b.RIGHT_DEPOT / 4]:
		g.box(dx - 11, floor_y + 3, 22, 2, g.GOLD)
		g.box(dx - 13, floor_y, 26, 2, g.MINT)
	# Crane rail, travelling pulley and twin chain runs.
	g.box(0, 20, 320, 9, g.INK)
	stripes(g, 0, 21, 320, 4, PAINT)
	g.box(0, 27, 320, 1, IRON)
	g.plate(x - 24, 19, 49, 12, g.INK, STEEL)
	for dx in [-18, -9, 9, 18]:
		bolt(g, x + dx, 25)
	if hot:
		warning(g, b, x, floor_y)
		if b.second:
			for d in [-1,1]:
				for j in 2:
					for k in 6:
						g.box(x+d*17+k-3,105+j*9+mini(k,5-k),2,3,g.GOLD)
	if down:
		y += roundi((127 - y) * smoothstep(0.05, 0.38, b.fraction()))
	for dx in [-11, 11]:
		var end = 39 if down else y - 11
		g.box(x + dx - 2, 30, 5, end - 30, g.INK)
		for j in range(end - 4, 30, -5):
			g.box(x + dx - 1, j, 3, 3, IRON)
			g.box(x + dx, j, 2, 1, LIGHT)
	if open:
		for i in [1, 2]:
			var f = s.machines.drawn_floor(s, i, g.game.render_fraction())
			var left = roundi(f[0] / 4)
			var top = roundi(f[1] / 4)
			var width = roundi((f[2] - f[0]) / 4)
			g.plate(left, top, width, 9, g.INK, STEEL)
			g.box(left, top, width, 2, g.MINT)
			stripes(g, left + 2, top + 3, width - 4, 4, PAINT)
	if b.phase == "impact" and b.age < 23 and effects:
		y += (b.age % 4) - 2
		for side in [-1, 1]:
			for k in 6:
				g.box(x + side * (28 + 4*k + b.age), floor_y - 3 - k % 3, 4, 2, g.GOLD)
	magnet(g, x, y, open, hot, b.broken > 0)
	if down:
		for dx in [-8, 8]:
			g.box(x + dx - 5, y - 5, 11, 10, g.INK)
			g.stamp(["xx...xx", ".xx.xx.", "..xxx..", ".xx.xx.", "xx...xx"],
				x + dx - 3, y - 3, {"x": RED})
	for side in [-1, 1]:
		var live = not down and (side == 1 or not b.broken)
		var pin = x + side * (26 if open else 20)
		g.plate(pin - 4, y - 4, 9, 10, g.INK, g.GOLD if live else SHADE)
		g.box(pin - 2, y, 5, 2, g.INK if live else RED)
		if live:
			g.box(pin - 2, y - 2, 5, 1, g.MILK)
		elif effects and b.age < 46 and b.phase == ("broken" if side < 0 else "down"):
			var t = b.age / 46.0
			var px = pin + side * roundi(53 * t)
			var py = roundi(b.last_hit.y / 4 - 36*t + 46*t*t)
			g.plate(px - 4, py - 4, 9, 9, g.INK, g.GOLD)
			bolt(g, px, py)
	if open:
		g.plate(x - 19, y - 30, 39, 5, g.MINT, g.INK)
		g.box(x - 17, y - 28, roundi(35 * (1 - b.fraction())), 1, g.MINT)
		for side in [-1, 1]:
			for k in 5:
				g.box(x + side * (4 - k), y + 21 - k, 2, 2, g.MINT)
	if effects and b.phase in ["broken", "down"]:
		sparks(g, x, b.last_hit.y / 4, b.age, down)
