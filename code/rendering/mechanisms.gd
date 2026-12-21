extends RefCounted

const Spec = preload("res://assets/maps/mechanisms.gd")
const Train = preload("res://code/rendering/train.gd")
const Concert = preload("res://code/rendering/concert.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const ALERT = Color("ff6252")
const METAL = Color("373858")


func arrow(g, x, y, dir, c):
	for k in 3:
		g.box(x - k, y + dir * k, 1, 1, c)
		g.box(x + k, y + dir * k, 1, 1, c)


func paint(g, s):
	var m = s.machines
	if not m.enabled:
		return
	if s.map == Maps.TRAIN:
		Train.paint(g, s)
		return
	if s.map == Maps.CONCERT:
		Concert.paint(g, s)
		return
	if s.map >= Maps.SKYHOOK:
		return
	var t = m.time
	match s.map:
		0:
			for side in 2:
				var i = m.movers[side]
				var f = m.drawn_floor(s, i, g.game.render_fraction())
				var x = Spec.SHAFT_X[side] / 4
				var y = roundi(f[1] * 0.25)
				var c = g.MINT if side == 0 else g.PINK
				var returning = m.lifts[side] > 4.35
				for px in [x - 10, x + 10]:
					g.box(px, 56, 1, 100, Color(c, 0.28))
					for level in [56, 92, 127, 156]:
						g.box(px - 1, level - 4, 3, 4, g.INK)
						g.box(px, level - 3, 1, 2, c)
				for level in [92, 127, 156]:
					g.box(x - 5, level, 11, 5, g.INK)
					arrow(g, x, level + 1, 1, g.GOLD if m.lifts[side] == 0 else c)
				g.box(x - 10, y - 19, 21, 19, Color("14172a97"))
				for dx in [-10, 9]:
					g.box(x + dx, y - 19, 2, 19, METAL)
					g.box(x + dx, y - 14, 1, 7, c)
				g.box(x - 10, y - 20, 21, 2, g.INK)
				g.box(x - 7, y - 19, 15, 1, c)
				var warning = (
					not s.potato.active and s.combat.preview and s.movement.enabled("Crush") and m.lifts[side] >= 3.85
				)
				if warning:
					var blink = g.GOLD if int(t * 9) % 2 else ALERT
					var edge = roundi(s.movement.values["Crush width"] / 8.0)
					for level in [92, 127, 156]:
						if level <= y:
							continue
						g.box(x - edge, level - 1, 2 * edge + 1, 2, ALERT)
						for dx in range(-edge, edge - 1, 4):
							g.box(x + dx, level - 1, 2, 2, g.INK)
						for dx in [-edge, edge]:
							arrow(g, x + dx, level - 4, -1, blink)
					g.box(x - 4, y - 15, 9, 10, g.INK)
					g.box(x - 1, y - 14, 3, 5, blink)
					g.box(x - 1, y - 8, 3, 2, blink)
				if returning:
					g.box(x - 10, y, 21, 2, ALERT if warning else METAL)
				else:
					g.box(x - 11, y, 23, 5, g.INK)
					g.box(x - 10, y, 21, 1, g.MILK)
					g.box(x - 10, y + 1, 21, 1, c)
					for dx in [-8, 0, 8]:
						arrow(g, x + dx, y + 2, 1, g.GOLD)
		1, 3:
			var id = m.movers[0]
			var f = m.drawn_floor(s, id, g.game.render_fraction())
			var x = roundi((f[0] + f[2]) * 0.125)
			var y = roundi(f[1] * 0.25)
			for side in [-1, 1]:
				var dx = x + side * 24
				g.box(dx - 3, y + 1, 7, 5, g.INK)
				for k in 3:
					g.box(dx + side * (1 - k), y + 3 - k, 1, 1, g.GOLD)
					g.box(dx + side * (1 - k), y + 3 + k, 1, 1, g.GOLD)
		2:
			for i in 4:
				var f = s.floors[i]
				var x = roundi((f[0] + f[2]) * 0.125)
				var y = roundi(f[1] * 0.25)
				g.box(x - 15, y, 30, 6, g.INK)
				var on = s.scenery.powered(s, i)
				g.box(x - 15, y, 30, 1, g.MINT if on else METAL)
				for dx in [-10, 0, 10]:
					arrow(g, x + dx, y + 2, 1, g.GOLD if on else METAL)
					if on:
						var rise = posmod(int(t * 22) + dx, 14)
						g.box(x + dx, y - 1 - rise, 1, 2, Color(g.MINT, 0.6 - 0.04 * rise))
		Maps.LARGE:
			for id in m.movers:
				var f = m.drawn_floor(s, id, g.game.render_fraction())
				var x = roundi((f[0] + f[2]) * 0.125)
				var y = roundi(f[1] * 0.25)
				for dx in [-26, 26]:
					g.box(x + dx, 196, 2, 67, METAL)
					g.box(x + dx, 196, 1, 67, Color("75519c"))
					for k in range(197, 262, 6):
						g.box(x + dx, k, 2, 1, g.INK)
					g.box(x + dx - 2, y, 6, 6, g.INK)
					g.box(x + dx - 1, y + 1, 4, 4, g.GOLD)
				g.plate(x - 8, y + 1, 17, 9, g.INK, g.NAVY)
				for dx in [-4, 4]:
					arrow(g, x + dx, y + 4, 1, g.MINT)
					arrow(g, x + dx, y + 7, -1, g.PINK)
		Maps.ORBIT:
			for x in [120, 200]:
				for j in 17:
					var y = 154 - posmod(j * 8 + int(t * 13), 134)
					g.box(x, y, 1, 3, Color("8ca8ff99"))
				g.plate(x - 4, 140, 9, 10, g.MINT, g.NAVY)
				arrow(g, x, 143, 1, g.MINT)
			g.label("LOW G", 160, 143, Color("b8e4ff"))
	if Spec.BRITTLE.has(s.map):
		for i in Spec.BRITTLE[s.map]:
			var f = s.floors[i]
			var x = roundi(f[0] * 0.25)
			var y = roundi(f[1] * 0.25)
			var w = roundi((f[2] - f[0]) * 0.25)
			var timer = m.timers.get(i, 0.0)
			if timer > 0:
				# Broken edges, then a dotted reconstruction cue in the last second.
				for side in [0, w - 3]:
					g.box(x + side, y + 1, 3, 3, ALERT)
				# A broken deck comes apart in strips with staggered falls.
				var age = Spec.RESTORE - timer
				if age < 0.44:
					var paint = Color("cf2d45") if s.map == Maps.SHRINE else Color("c07948")
					for j in 7:
						var dt = maxf(0, age - 0.017 * (j * 5 % 7))
						var fall = roundi(380 * dt * dt)
						var dx = x + roundi(j * w / 7.0 + dt * (j - 3) * 7)
						var fade = clampf(1 - age * 2.35, 0, 1)
						g.box(dx, y + fall, w / 7, 5, Color(g.INK, fade))
						g.box(dx + 1, y + fall + 1, w / 7 - 1, 2, Color(paint, fade))
						g.box(dx + 1, y + fall, w / 7 - 2, 1, Color(g.GOLD, fade))
				if timer < 1.0:
					for px in range(x, x + w, 5):
						g.box(px, y, 2, 1, Color(g.MINT, 1.0 - timer))
			else:
				for edge in [x + 1, x + w - 8]:
					g.box(edge, y + 1, 7, 4, g.INK)
					for k in 3:
						g.box(edge + 1 + k, y + 3 - k, 2, 1, ALERT)
				if timer < 0:
					g.box(x, y, w, 2, g.GOLD if int(t * 12) % 2 else ALERT)
					g.box(x, y + 3, w * (-timer / 0.65), 1, g.MILK)
