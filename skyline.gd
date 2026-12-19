extends "res://pixels.gd"

var index = 0
const THEMES = [
	["120b36", "5f208a", "f02a92", "ff976e", "ff379c", "29cdff"],
	["080e34", "163b92", "8257fc", "ff84e1", "ad5aff", "31e6fa"],
	["051636", "005782", "08c7b7", "dcffab", "39ecc4", "c564f7"],
	["200833", "831561", "fc5149", "ffdb70", "ff4b56", "ffa35a"],
	["100636", "44298b", "9452fd", "82ffff", "745dff", "ff46b9"]
]


func _draw():
	var rng = RandomNumberGenerator.new()
	rng.seed = 582 + index
	var t = THEMES[index].map(func(s): return Color(s))
	var sun = [160, 95, 208, 140, 230][index]
	for y in range(0, 180, 2):
		var a = clampf((y - 14) / 58.0, 0, 2)
		box(0, y, 320, 2, t[0].lerp(t[1], a) if a < 1 else t[1].lerp(t[2], a - 1))
	for i in 104:
		var x = rng.randi_range(0, 319)
		var y = rng.randi_range(16, 90)
		box(x, y, 1, 1, Color(MILK, 0.58))
		if i % 15 == 0:
			box(x - 1, y, 3, 1, Color(MILK, 0.44))
			box(x, y - 1, 1, 3, Color(MILK, 0.44))
	for radius in [58, 49, 44, 40]:
		draw_circle(Vector2(sun, 91), radius, Color(t[2], 0.12))
	for y in range(-36, 37):
		if y > -4 and y % 6 <= int((y + 5) / 13.0):
			continue
		var half = round(sqrt(1332 - y * y))
		box(sun - half, 91 + y, 2 * half, 1, t[3].lerp(t[2], (y + 36) / 72.0))
	for i in 27:
		var x = rng.randi_range(-20, 300)
		var y = rng.randi_range(48, 111)
		box(x, y, rng.randi_range(8, 50), 1, Color(t[4], 0.37))
		box(x + 8, y - 1, rng.randi_range(3, 18), 1, Color(t[4], 0.22))
	for layer in 3:
		var x = -7
		var c = [t[1].darkened(0.25), Color("25134e"), Color("100e31")][layer]
		while x < 320:
			var w = rng.randi_range(9, 19) + layer * 4
			var y = rng.randi_range(85, 115) + layer * 19 - int(abs(x - 160) * 0.22)
			var neon = t[4 + rng.randi_range(0, 1)]
			box(x, y, w, 180 - y, c)
			box(x + 2, y - 3, w - 6, 3, c)
			box(x + 3, y - 6, 2, 4, c)
			if rng.randf() < 0.48:
				box(x + 5, y - 18, 1, 18, c)
				box(x + 5, y - 18, 1, 1, neon)
				box(x + 4, y - 13, 3, 9, c)
			box(x, y, 2, 180 - y, Color(neon, 0.2))
			box(x + 1, y, w - 2, 1, Color(neon, 0.38))
			for j in range(y + 4, 162, 4):
				for k in range(x + 3, x + w - 2, 4):
					if rng.randf() < 0.43:
						box(k, j, 2, 1, Color(neon, rng.randf_range(0.2, 0.64)))
			if layer > 0:
				box(x + w - 4, y + 2, 2, 19, Color(neon, 0.32))
				box(x + w - 3, y + 2, 1, 14, Color(neon, 0.66))
			x += w - 1
	for side in 2:
		draw_set_transform(Vector2(320 * side, 0), 0, Vector2(1 - 2 * side, 1))
		var lit = t[4 + side]
		box(0, 48, 14, 132, INK)
		box(0, 44, 8, 4, INK)
		box(6, 28, 1, 18, INK)
		box(6, 27, 1, 1, lit)
		box(0, 50, 12, 2, lit)
		for i in 9:
			box(2, 56 + i * 9, 7, 3, NAVY)
		for x in 91:
			var sag = round(13 * sin(x * PI / 90))
			box(x, 32 + x * 0.55 + sag, 1, 1, INK)
			box(x, 36 + x * 0.55 + sag * 1.2, 1, 1, INK)
			if x % 14 == 2:
				box(x, 32 + x * 0.55 + sag, 1, 5 + sag * 0.2, INK)
		box(10, 54, 14, 4, INK)
		box(10, 78, 14, 4, INK)
		plate(13, 50, 13, 36, lit, NAVY)
		for i in 3:
			stamp(
				[
					["1111111", "..1.1..", "1111111", "..1.1..", ".11111.", ".1...1.", ".11111."],
					["...1...", "1111111", ".....1.", "..111..", ".1.1.1.", "1..1..1", "...1..."],
					[".....1.", "1...1..", ".1.1...", "..1....", ".1.1...", "1...1..", "......."]
				][i],
				16,
				54 + i * 10,
				{"1": lit}
			)
	draw_set_transform(Vector2.ZERO)
