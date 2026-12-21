extends "res://code/rendering/pixels.gd"

const Maps = preload("res://assets/maps/arenas.gd")
var locations = preload("res://code/rendering/locations.gd").new()
const Skies = preload("res://assets/art/skylines.gd")

var index = 0
var shift = Vector2.ZERO
var traffic = Node2D.new()


func _ready():
	add_child(traffic)
	traffic.draw.connect(draw_traffic)


func scroll(delta):
	var next = delta.round()
	if next != shift:
		shift = next
		queue_redraw()
	traffic.queue_redraw()


func layer_offset(depth):
	return (-shift * Vector2(depth, depth * 0.48)).round()


func draw_traffic():
	if index >= Maps.TRAIN and index < Maps.TRAINING:
		return
	var clock_time = get_parent().clock_time
	if Maps.POOLS.has(index):
		locations.motion(self, index, clock_time)
		return
	traffic.draw_set_transform(layer_offset(0.13))
	if index == 1:
		for i in 54:
			var y = posmod(i * 83 + int(clock_time * (8 + i % 11)), 186)
			var x = posmod(i * 23 + y / 3 + roundi(sin(y * 0.1) * 3), 360) - 20
			stripe(x, y, 1 + i % 2, 1, Color("b4d7ff88"))
		return
	if index == 4:
		for i in 14:
			var base = i * 31
			var x = posmod(base + roundi(4 * sin(clock_time + i)), 360) - 20
			var y = 145 - posmod(i * 43 + int(clock_time * (3 + i % 3)), 134)
			stripe(x, y, 3, 4, Color("ff7b5ca1"))
			stripe(x + 1, y + 1, 1, 2, Color("ffd688"))
		return
	# Distant traffic stays below the contrast of weapons and fighters.
	for i in 3:
		var x = round(fmod(clock_time * (14 + i * 4) + i * 122, 360)) - 20
		var y = 39 + i * 15
		var glow = Color(MINT if i == 1 else PINK, 0.53)
		stripe(x - 8, y, 11, 1, Color(glow, 0.22))
		stripe(x, y - 1, 7, 2, NAVY)
		stripe(x + 2, y - 2, 3, 1, glow)
		stripe(x + 6, y - 1, 2, 1, glow)
		stripe(x - 1, y, 2, 1, glow)


func stripe(x, y, w, h, c):
	traffic.draw_rect(Rect2(round(x), round(y), w, h), c)


func _draw():
	var rng = RandomNumberGenerator.new()
	var original = Maps.ORIGINAL.get(index, index)
	rng.seed = 582 + original
	if index == Maps.DARK:
		# The planet itself moves with the machinery clock on the stage.
		locations.sky(self, "060619", "25154a", "102b54", 107)
		for j in 186:
			var x = rng.randi_range(0, 319)
			var y = rng.randi_range(16, 179)
			if j % 19 == 0:
				box(x - 1, y, 3, 1, VIOLET)
				box(x, y - 2, 1, 5, VIOLET)
			box(x, y, 1, 1, DIM if j % 3 else VIOLET)
		return
	if original >= Maps.SHRINE and original < Maps.TRAINING:
		locations.paint(self, original, rng)
		return
	var theme = 7 if index == Maps.TRAINING else original
	var t = Skies.THEMES[theme].map(func(s): return Color(s))
	var sun = Skies.SUN_X[theme]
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
	draw_set_transform(layer_offset(0.045))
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
	if index in [1, 4]:
		draw_set_transform(layer_offset(0.08))
		# A stepped snow line separates the skyline from the upper peaks.
		for peak in [Vector2i(44, 34), Vector2i(276, 42), Vector2i(152, 54)]:
			for dx in range(-88, 89, 2):
				var top = peak.y + roundi(abs(dx) * 0.68 + sin(dx * 0.27) * 1.6)
				var tint = Color("373578") if dx < 0 else Color("221f58")
				box(peak.x + dx, top, 2, 160 - top, tint)
				if abs(dx) < 23:
					box(
						peak.x + dx,
						top,
						2,
						14 - abs(dx) / 2 + sin(dx) * 3,
						Color("777aca") if dx < 0 else Color("524ba2")
					)
	for layer in 3:
		draw_set_transform(layer_offset([0.09, 0.18, 0.30][layer]))
		var x = -7
		var c = [t[1].darkened(0.25), Color("25134e"), Color("100e31")][layer]
		# Extend both sides without consuming RNG from the original skyline.
		for side in [-1, 1]:
			for n in 7:
				var edge_x = 320 + n * 16 if side > 0 else -23 - n * 16
				var edge_y = 65 + layer * 16 + (n * 19 + layer * 13) % 29
				box(edge_x, edge_y, 16, 220 - edge_y, c)
				box(edge_x, edge_y, 12, 1, Color(t[4], 0.45))
				for row in 10:
					box(edge_x + 4 + (row % 3) * 3, edge_y + 4 + row * 5, 3, 1, Color(t[5], 0.4))
		while x < 320:
			var w = rng.randi_range(9, 19) + layer * 4
			var y = rng.randi_range(85, 115) + layer * 19 - int(abs(x - 160) * 0.22)
			var neon = t[4 + rng.randi_range(0, 1)]
			box(x, y, w, 230 - y, c)
			box(x + 2, y - 3, w - 6, 3, c)
			box(x + 3, y - 6, 2, 4, c)
			if rng.randf() < 0.48:
				box(x + 5, y - 18, 1, 18, c)
				box(x + 5, y - 18, 1, 1, neon)
				box(x + 4, y - 13, 3, 9, c)
			box(x, y, 2, 230 - y, Color(neon, 0.2))
			box(x + 1, y, w - 2, 1, Color(neon, 0.38))
			for j in range(y + 4, 162, 4):
				for k in range(x + 3, x + w - 2, 4):
					if rng.randf() < 0.43:
						box(k, j, 2, 1, Color(neon, rng.randf_range(0.2, 0.64)))
			if layer > 0:
				box(x + w - 4, y + 2, 2, 19, Color(neon, 0.32))
				box(x + w - 3, y + 2, 1, 14, Color(neon, 0.66))
			x += w - 1
	if original not in [0, Maps.TRAINING]:
		draw_set_transform(Vector2.ZERO)
		return
	for side in 2:
		var near = layer_offset(0.46).clamp(Vector2(-38, -19), Vector2(38, 19))
		draw_set_transform(Vector2(320 * side, 0) + near, 0, Vector2(1 - 2 * side, 1))
		box(-40, 48, 40, 160, INK)
		for k in range(-36, 0, 8):
			box(k, 51, 4, 2, t[4 + side])
			for j in 12:
				box(k, 58 + j * 9, 4, 3, NAVY)
		var lit = t[4 + side]
		box(0, 48, 14, 156, INK)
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
