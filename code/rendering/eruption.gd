extends RefCounted

const Rules = preload("res://code/gameplay/eruption.gd")
const V = preload("res://assets/maps/variants.gd")
const HEAT = Color("ff5216")
const CRUST = Color("8c1821")
const CORE = Color("fff7a4")
const STONE = [
	"...###...", "..#yyy#..", ".#ywwry#.", "#ywwrrry#",
	"#ywrrrsy#", "#ryrrssr#", ".#ryssr#.", "..#rrr#..", "...###..."
]


static func paint(g, s):
	var m = s.machines
	var t = Rules.phase(m.time)
	var y = roundi(m.drawn_floor(s, V.RAFT, g.game.render_fraction())[1] / 4.0)
	var warning = t >= Rules.CUE and t < Rules.WAVES[0].start
	# A dark skin splits open into hot rising streaks under the raft.
	for x in range(102, 218, 2):
		var wave = roundi(3 * sin(x + t * 0.06))
		var top = y + 9 if y < 136 else 150 + wave - (7 if warning else 0)
		var height = 163 - top
		g.box(x, top, 2, height, CRUST)
		var rise = roundi(height * (0.72 + 0.27 * sin(x * 0.43 + t * 0.04)))
		g.box(x, 163 - rise, 2, rise, HEAT)
		var streak = (x * 19 + t / 4) % height
		g.box(x, 162 - streak, 2, mini(streak + 1, 7), g.GOLD)
		g.box(x, top, 2, 2, CORE)
	g.box(100, 163, 120, 4, g.INK)
	if not m.enabled:
		return
	if warning:
		for x in [111, 160, 209]:
			for j in range(-4, 5):
				g.box(x + j, y - 9 + abs(j), 1, 2, g.GOLD)
	if t < Rules.CUE:
		return
	for side in 2:
		fountain(g, t, side)
		for wave in Rules.WAVES:
			var age = t - wave.start
			if age >= wave.flight + Rules.SPLASH:
				continue
			var pool = Rules.pool(wave, side)
			var x = roundi(pool.get_center().x / 4)
			var floor_y = roundi(pool.end.y / 4)
			if age < wave.flight:
				target(g, x, floor_y, t, wave.flight - age)
				for k in range(1, 12):
					var ahead = wave.flight * k / 12
					if ahead <= age:
						continue
					var dot = (Rules.point(wave, ahead, side) / 4).round()
					g.box(dot.x, dot.y, 1, 2, CORE if k % 2 else HEAT)
				if age >= 0:
					rock(g, wave, age, side)
			else:
				splash(g, x, floor_y, age - wave.flight)


static func fountain(g, t, side):
	var dir = 1 - 2 * side
	var x = 160 - dir * 62
	var power = smoothstep(275, 325, t) - smoothstep(375, 465, t)
	if power <= 0:
		return
	for j in range(14):
		var u = ((t * 2 + 19 * j) % 70) / 70.0
		var dx = roundi(u * j * 1.4)
		var h = roundi((26 + j * 2) * 4 * u * (1 - u) * power)
		var size = 1 + int(j % 3 == 0)
		g.box(x - dir * dx, 138 - h, size, size + 2, CORE if j % 3 == 0 else HEAT)
	for j in 9:
		var h = roundi((13 + 19 * sin(0.39 * j) + 6 * sin(t * 0.18 + j)) * power)
		g.box(x - 4 + j, 153 - h, 1, h + 8, HEAT)
		g.box(x - 4 + j, 154 - h, 1, 4, g.GOLD)


static func target(g, x, y, t, remaining):
	g.box(x - 12, y - 3, 24, 4, g.INK)
	for j in 6:
		g.box(x - 11 + 4 * j, y - 2, 2, 2, g.GOLD if (t / 12 + j) % 2 else HEAT)
	var distance = 12 + mini(6, remaining / 20)
	for side in [-1, 1]:
		for j in range(-3, 4):
			g.box(x + side * (distance + abs(j)), y - 7 + j, 2, 1, g.GOLD)
	if remaining > 28:
		g.plate(x - 4, y - 23, 9, 10, HEAT, g.INK)
		g.label("!", x, y - 21, g.GOLD, 1, true)


static func rock(g, wave, age, side):
	for j in range(6, 0, -1):
		var tail = (Rules.point(wave, age - j * 2, side) / 4).round()
		g.box(tail.x - 3 + j / 2, tail.y - 3 + j / 2, 7 - j, 7 - j, HEAT if j > 2 else g.GOLD)
	var p = (Rules.point(wave, age, side) / 4).round()
	g.stamp(STONE, p.x - 4, p.y - 4, {"#": g.INK, "s": CRUST, "r": HEAT, "y": g.GOLD, "w": CORE})


static func splash(g, x, y, age):
	g.box(x - 11, y - 3, 22, 3, HEAT)
	g.box(x - 10, y - 3, 20, 1, CORE)
	var u = float(age) / Rules.SPLASH
	for j in range(-4, 5):
		var height = roundi(4 * u * (1 - u) * (8 + 5 * (j % 2)))
		g.box(x + 4 * j * u, y - 4 - height, 2, 3, g.GOLD if j % 2 else HEAT)
