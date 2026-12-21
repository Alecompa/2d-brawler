extends RefCounted

const NewDistricts = preload("res://code/rendering/new_districts.gd")
const Variants = preload("res://code/rendering/variants.gd")
var city = preload("res://code/rendering/districts.gd").new()
const Train = preload("res://code/rendering/train.gd")
const Freight = preload("res://code/rendering/freight.gd")
const Concert = preload("res://code/rendering/concert.gd")
const Maps = preload("res://assets/maps/arenas.gd")


# Static layers are rebuilt only on a stage or whole-pixel parallax change.
# Each map owns its palette. No draw call consumes simulation randomness.
func paint(g, id, rng):
	match id:
		Maps.FREIGHT:
			Freight.backdrop(g)
		Maps.SKYHOOK, Maps.HARBOUR, Maps.STORM, Maps.FLOOD:
			NewDistricts.backdrop(g, id)
		Maps.TRAIN:
			Train.backdrop(g)
		Maps.CONCERT:
			Concert.backdrop(g)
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
	var shadow = Color("2a163a")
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


func stage(g, s):
	if s.map == Maps.FREIGHT:
		Freight.stage(g, s)
		return
	if s.map == Maps.TRAIN:
		Train.stage(g, s)
		return
	if s.map == Maps.CONCERT:
		Concert.stage(g, s)
		return
	if s.map >= Maps.SKYHOOK and s.map <= Maps.FLOOD:
		NewDistricts.stage(g, s)
		return
	var original = Maps.ORIGINAL.get(s.map, s.map)
	var t = g.clock_time
	if Maps.ORIGINAL.has(s.map):
		Variants.atmosphere(g, s)
	if s.map == Maps.RAIN:
		city.paint(g, s)
		Variants.detail(g, s)
		return
	if original == Maps.SHRINE:
		torii(g, s, t)
	elif original == Maps.CALDERA:
		furnace(g, s, t)
	else:
		station(g, s, t)
	for i in s.floors.size():
		if s.machines.missing(i):
			continue
		var f = s.machines.drawn_floor(s, i, g.game.render_fraction())
		var x = roundi(f[0] * 0.25)
		var y = roundi(f[1] * 0.25)
		var w = roundi(f[2] * 0.25) - x
		if original == Maps.SHRINE and i in [2, 3, 4, 7]:
			if i == 4:
				g.box(x, y, w, 7, g.INK)
				g.box(x, y, w, 1, g.MILK)
				g.box(x, y + 1, w, 1, Color("ff9086"))
				g.box(x + 4, y + 7, w - 8, 3, Color("cf2d45"))
				for k in range(x + 3, x + w - 2, 5):
					g.box(k, y + 3, 4, 2, Color("583858"))
					g.box(k, y + 3, 1, 1, Color("dc7b80"))
				for edge in [x, x + w - 5]:
					g.box(edge, y + 2, 5, 5, g.GOLD)
				# Sweep up the tips beyond the ends of the flat running surface.
				for side in [-1, 1]:
					var end_x = x - 1 if side < 0 else x + w
					for j in 10:
						var rise = int(j * j / 14)
						var px = end_x + j * side
						g.box(px, y - rise, 1, 7 - j / 3, g.INK)
						g.box(px, y + 1 - rise, 1, 1, Color("ff7965"))
						g.box(px, y + 5 - rise - j / 3, 1, 1, g.GOLD)
					var tip = end_x + side * 9
					g.box(tip - 1, y - 8, 3, 5, g.GOLD)
					g.box(tip, y - 9, 1, 3, g.MILK)
			else:
				g.box(x, y, w, 7, g.INK)
				g.box(x, y, w, 1, g.MILK)
				g.box(x, y + 1, w, 4, Color("c32b40"))
				g.box(x, y + 1, w, 1, Color("ff7956"))
		else:
			platform(g, original, x, y, w)
	if Maps.ORIGINAL.has(s.map):
		Variants.detail(g, s)


func torii(g, s, t):
	# Footings, decorative joints and ropes track the walkable lintel.
	var roof = s.floors[4]
	var top = roundi(roof[1] * 0.25)
	var foot = roundi(s.floors[6][1] * 0.25)
	var tie = roundi(s.floors[7][1] * 0.25)
	var left = roundi(roof[0] * 0.25) + 25
	var right = roundi(roof[2] * 0.25) - 25
	for x in [left, right]:
		g.box(x - 6, top, 13, foot - top, g.INK)
		g.box(x - 5, top, 10, foot - top, Color("8c1f3a"))
		g.box(x - 1, top, 5, foot - top, Color("cc334c"))
		g.box(x + 3, top, 1, foot - top, Color("ff715b"))
		for y in [top + 9, tie - 3, tie + 6, foot - 18]:
			g.box(x - 8, y, 17, 4, g.INK)
			g.box(x - 6, y + 1, 13, 1, Color("f49b4d"))
		g.box(x - 8, foot - 14, 17, 14, g.INK)
		for k in 3:
			g.box(x - 6, foot - 13 + k * 4, 13, 3, Color("513252"))
	if not s.machines.enabled:
		g.plate(152, top + 9, 17, tie - top - 10, g.INK, Color("a42545"))
		g.stamp(
			["c.c.c", "ccccc", "..c..", "ccccc", "c.c.c", "ccccc"], 156, top + 13, {"c": g.GOLD}, 2
		)
	for x in range(left + 6, right - 5):
		var y = tie + 8 + roundi(12 * sin((x - left - 6) * PI / (right - left - 12)))
		g.box(x, y, 1, 2, Color("4a2133"))
		g.box(x, y, 1, 1, Color("df875e"))
		if x % 16 == 0:
			var swing = roundi(sin(t * 2 + x * 0.03) * 2)
			g.box(x, y + 1, 2, 4, Color("ffdfaa"))
			g.box(x + swing, y + 4, 3, 3, Color("ffb698"))
	for i in range(0, 320, 8):
		var y = foot - 2 - posmod(i * 3, 9)
		g.box(i, y, 6, 1, Color("f3869455"))
	for i in 3:
		var x = posmod(roundi(t * (12 + 4 * i) + i * 132), 350) - 15
		var y = foot - 4 - i * 5 + roundi(sin(x * 0.07) * 2)
		g.stamp(
			["..r...wwr..", ".rrr.wwrrr.", "..rrrrrwrrr", ".rrr.wrrr..", "..r...r...."],
			x,
			y,
			{"r": Color("dc4955"), "w": Color("ffe5b6")}
		)


func furnace(g, s, t):
	for x in [45, 275]:
		g.box(x - 8, 110, 16, 43, g.INK)
		for y in range(115, 146, 5):
			g.box(x - 6, y, 12, 3, Color("983132"))
			g.box(x - 3, y, 6, 3, Color("ff882d") if (y + int(t * 11)) % 7 < 3 else Color("be4426"))
	if s.map == Maps.ERUPTION:
		return
	for side in 2:
		var x = s.machines.Spec.VENTS[side] / 4
		var powered = s.scenery.powered(s, 2 + side)
		var h = roundi(3 + pow(maxf(0, sin(t * 2.4 + x)), 4) * 25)
		if powered and s.machines.enabled:
			var phase = s.machines.vent_phase(side)
			h = 30 + roundi(sin(phase * 28) * 3) if phase >= 2.55 else 2
			if phase >= 2.0 and phase < 2.55:
				g.label("!", x, 131, g.GOLD if int(phase * 12) % 2 else g.MILK, 2, true)
			g.box(x - 11, 151, 23, 1, Color("ff9144"))
		if not powered:
			h = 0
			for i in 4:
				var smoke = posmod(i * 5 + int(t * 13), 20)
				g.box(
					x + sin(i + smoke * 0.3) * 2,
					145 - smoke,
					3,
					3,
					Color(g.DIM, 0.5 - smoke * 0.02)
				)
		for k in 7:
			var height = roundi(h * (1 - abs(k - 3) * 0.16))
			g.box(x + k - 3, 148 - height, 1, height, Color("ff6632") if abs(k - 3) > 1 else g.GOLD)
		g.box(x - 5, 147, 11, 4, g.INK)
		g.box(x - 4, 147, 9, 1, Color("ffad3d"))
	for x in [105, 215]:
		g.box(x - 4, 135, 9, 33, g.INK)
		g.box(x - 1, 135, 3, 33, Color("693035"))


func station(g, s, t):
	for side in 2:
		var powered = s.scenery.powered(s, 2 + side)
		var x = 23 if side == 0 else 283
		g.box(x + 4, 65, 6, 66, g.INK)
		g.box(x + 6, 65, 1, 66, Color("6b8eb4"))
		g.box(x - 9, 94, 32, 3, g.INK)
		for k in [-8, 11]:
			g.box(x + k, 74, 12, 44, g.INK)
			for y in range(76, 116, 5):
				for dx in [1, 6]:
					g.box(x + k + dx, y, 4, 4, Color("3a5499") if powered else g.NAVY)
					g.box(
						x + k + dx,
						y,
						4,
						1,
						(
							(Color("a4ddff") if (int(t * 20) + y) % 40 < 4 else Color("6485c9"))
							if powered
							else Color("353250")
						)
					)
	var x = posmod(roundi(t * 15), 400) - 40
	var y = 39 + roundi(5 * sin(t * 0.9))
	g.box(x - 13, y - 1, 27, 2, g.DIM)
	for dx in [-13, 5]:
		g.box(x + dx, y - 3, 9, 7, g.INK)
		for k in 3:
			g.box(x + dx + 3 * k, y - 2, 2, 5, Color("6d86e7"))
	g.plate(x - 4, y - 4, 9, 10, g.INK, g.DIM)
	g.box(x, y - 8, 1, 5, g.MILK)
	g.box(x - 1, y - 9, 3, 2, g.PINK if int(t * 3) % 2 else g.GOLD)
