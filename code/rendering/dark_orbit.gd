extends RefCounted

const Orbit = preload("res://code/gameplay/dark_orbit.gd")
const V = preload("res://assets/maps/variants.gd")
const CLOUDS = [
	Color("3153a0"), Color("415aa8"), Color("4a74b5"), Color("3970aa"),
	Color("6158a6"), Color("395599"), Color("40468c")
]
const RIM = Color("7ed4f3")
const EMBER = Color("ff632a")
const CORE = Color("fff7a4")


static func planet(g, s):
	var time = s.machines.time if s.machines.enabled else g.clock_time
	var t = Orbit.phase(time)
	var near = smoothstep(0.0, V.IMPACTS[0], t) - smoothstep(V.IMPACTS[1], 8.5, t)
	var c = Vector2i(168 - roundi(near * 8), 75 + roundi(near * 11))
	var r = 30 + roundi(near * 47)
	var tilt = -0.29 + 0.09 * sin(time * TAU / V.ORBIT_PERIOD)
	# Faint rim light beyond the nightside, then the back of the ice belt.
	for y in range(-r - 6, r + 7):
		var half = roundi(sqrt((r + 6) * (r + 6) - y * y))
		g.box(c.x - half, c.y + y, half * 2 + 1, 1, Color("6765e629"))
	belt(g, c, r, tilt, time, false)
	# The terminator bends away from the illuminated limb. Wind bands and
	# their irregular edges drift across the day side as the globe rotates.
	for y in range(-r, r + 1):
		var half = roundi(sqrt(r * r - y * y))
		var v = float(y) / r
		var stripe = floori(16 * v + 0.65 * sin(28 * v + time * 0.55))
		var hue = CLOUDS[posmod(stripe, CLOUDS.size())]
		var shadow = roundi(half * (0.86 + v * 0.41))
		var limb = roundi(half * (1.73 - v * 0.08))
		var x = c.x - half
		g.box(x, c.y + y, 2 * half + 1, 1, hue.lerp(Color("100e36"), 0.85))
		g.box(x + shadow, c.y + y, 2 * half - shadow, 1, hue.darkened(0.3))
		g.box(x + shadow + 4, c.y + y, 2 * half - shadow - 4, 1, hue)
		g.box(x + limb, c.y + y, 2 * half - limb, 1, hue.lightened(0.13))
		g.box(c.x + half - 2, c.y + y, 3, 1, Color("63a0d4"))
		g.box(c.x + half, c.y + y, 1, 1, RIM)
		if y < 0:
			g.box(x, c.y + y, 1, 1, Color("8974c6"))
	for i in 42:
		var lat = sin(i * 19.2) * 0.83
		var half = r * sqrt(1.0 - lat * lat)
		var lon = fposmod(time * (0.23 + i % 4 * 0.05) + i * 7.3, PI)
		var x = -half * cos(lon)
		var w = (4 + i % 14) * sin(lon)
		var start = clampf(x - w * 0.5, -half, half)
		g.box(c.x + start, c.y + lat * r, minf(w, half - start), 1, Color("b3adff36"))
	belt(g, c, r, tilt, time, true)


# Project concentric tilted ellipses, leaving a gap between the broad
# inner ring and the thin outer ring. Ice fragments travel along each arc.
static func belt(g, c, r, tilt, time, front):
	var dir = 1 if front else -1
	var outer = r * 2
	var depth = 0.21 + 0.04 * cos(time * TAU / V.ORBIT_PERIOD)
	for dx in range(-outer, outer + 1):
		var far = roundi(sqrt(outer * outer - dx * dx) * depth)
		var inner = roundi(sqrt(maxf(0, pow(r * 1.37, 2) - dx * dx)) * depth)
		var rim = roundi(sqrt(maxf(0, pow(r * 1.87, 2) - dx * dx)) * depth)
		var y = c.y + roundi(tilt * dx)
		var x = c.x + dx
		g.box(x, y + mini(dir * inner, dir * rim), 1, rim - inner + 1, Color("7165ae"))
		g.box(x, y + dir * inner, 1, 1, Color("bec3eb"))
		g.box(x, y + dir * far, 1, 1, Color("c48cbc"))
		if rim - inner > 3:
			g.box(x, y + dir * roundi(lerpf(inner, rim, 0.6)), 1, 2, Color("484584"))
	for i in 66:
		var a = i * 2.4 + time * (0.69 - (i % 5) * 0.055)
		if (sin(a) > 0) != front:
			continue
		var orbit = r * (1.42 + i % 5 * 0.135)
		var dx = cos(a) * orbit
		var y = c.y + dx * tilt + sin(a) * orbit * depth
		g.box(c.x + dx, y, 1 + i % 3, 1, Color("e2d3ff"))
		if i % 8 == 1:
			g.box(c.x + dx - 1, y + 1, 3, 2, Color("443664"))


static func shower(g, s):
	var m = s.machines
	if not m.enabled:
		return
	var t = Orbit.phase(m.time)
	for side in 2:
		var id = V.LANES[side]
		var f = s.floors[id]
		var x = f[0] / 4
		var y = f[1] / 4
		var w = (f[2] - f[0]) / 4
		var left = Orbit.deadline(m.time, side) - t
		if m.missing(id):
			if left <= 0 and left > -0.68:
				burst(g, Orbit.target(side) / 4, -left)
			if m.timers[id] < 1:
				for j in range(0, w, 5):
					g.box(x + j, y, 2, 1, g.MINT)
		elif left > 0 and left <= V.WARNING:
			var progress = left / V.WARNING
			g.box(x, y, w, 3, Color("911c47"))
			g.box(x, y, w, 1, g.PINK)
			g.box(x + 0.5 * w * (1 - progress), y + 1, w * progress, 2, g.GOLD)
			for ix in [x + 5, x + w - 6]:
				for j in range(-4, 5):
					g.box(ix + j, y - 6 - abs(j) - roundi(2 * sin(left * 14)), 1, 3, CORE)
			if left <= V.FLIGHT:
				rock(g, side, left)


static func rock(g, side, left):
	var c = (Orbit.position(side, left) / 4).round()
	var r = roundi(Orbit.radius(left) / 4)
	# The white-hot edge is the collision surface. The trail is cold dust.
	for i in range(15, 0, -1):
		var age = left + i * 0.019
		if age > V.FLIGHT:
			continue
		var p = Orbit.position(side, age) / 4
		var w = maxi(1, roundi(r * (1 - i / 16.0)))
		g.box(p.x - w, p.y - w, w * 2, w * 2, Color(EMBER, 0.7 - 0.04 * i))
		g.box(p.x + sin(i * 5 + left * 24) * (w + 2), p.y - 2, 2, 2, CORE)
	for y in range(-r, r + 1):
		var half = roundi(sqrt(r * r - y * y))
		var x = c.x - half
		g.box(x - 1, c.y + y, 2 * half + 3, 1, EMBER)
		g.box(x, c.y + y, 2 * half + 1, 1, CORE)
		if abs(y) < r - 1:
			g.box(x + 1, c.y + y, half * 2 - 2, 1, Color("803b4e"))
			g.box(x + 3, c.y + y, half * 2 - 5, 1, Color("322640"))
	# Raised facets at the rim turn with the craters on the rock.
	if r >= 4:
		for i in 5:
			var dir = Vector2.from_angle(left * 5 + 2.4 * i)
			var p = c + dir * (r - 1)
			g.box(p.x - 2, p.y - 2, 4, 4, Color("9c473b"))
			g.box(p.x - 2, p.y + 2, 4, 1, CORE)
			var pit = c + dir * r * 0.48
			g.box(pit.x - 1, pit.y - 1, 3, 2, Color("150f2d"))
			g.box(pit.x - 1, pit.y + 1, 2, 1, Color("c86149"))


static func burst(g, c, age):
	if age < 0.17:
		var h = roundi(19 * (1 - age / 0.17))
		for y in range(-h, h + 1):
			var w = maxi(1, roundi(46 * pow(1 - absf(y) / (h + 1), 3)))
			g.box(c.x - w, c.y + y, 2 * w, 1, CORE if abs(y) < h * 0.45 else EMBER)
	for i in 31:
		var dx = (i * 43 % 101 - 50) * (0.32 + age * 2.6)
		var dy = age * (240 * age - 47 - i * 23 % 102)
		g.box(c.x + dx, c.y + dy, 3 + i % 4, 2 + i % 3, g.INK)
		g.box(c.x + dx, c.y + dy, 3 + i % 4, 1, EMBER if i % 3 else RIM)
