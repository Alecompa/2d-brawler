extends RefCounted

# Cosmetic state belongs to the viewport. Network snapshots replace player
# dictionaries, so use the seat and the renderer's pausable clock instead.
enum { NORMAL, IDLE, PANIC, FALL, WIN }
const NAP_AFTER = 4.0
const FALL_SPEED = 620.0
var seats = {}


func update(p, now, danger, celebrate):
	var pose = NORMAL
	if celebrate:
		pose = WIN
	elif p.slide <= 0 and p.dash <= 0 and not p.clinging:
		if danger:
			pose = PANIC
		elif not p.ground and p.v.y > FALL_SPEED and p.hook <= 0:
			pose = FALL
		elif (
			p.ground
			and absf(p.v.x) < 1
			and p.gun < 0
			and p.voice <= 0
			and p.swing <= 0
			and p.guard <= 0
			and p.catch_time <= 0
			and p.hook <= 0
			and p.boost <= 0
			and p.land <= 0
			and not p.prev
		):
			pose = IDLE
	var state = seats.get(p.id)
	if (
		not state
		or state.pose != pose
		or now < state.last
		or now - state.last > 0.35
		or (pose == IDLE and p.face != state.face)
	):
		state = {pose = pose, start = now, face = p.face}
		seats[p.id] = state
	state.last = now
	state.age = now - state.start
	return state


# Anticipation, a surprised pause, then two uneven hops and a landing.
static func celebration_height(t):
	if t < 0.3:
		return 0
	var beat = fmod(t - 0.3, 0.95)
	if beat < 0.4:
		return roundi(6 * sin(PI * beat / 0.4))
	if beat < 0.5:
		return 0
	return roundi(3 * sin(PI * (beat - 0.5) / 0.45))


static func head(rows, state):
	var t = state.age
	match state.pose:
		PANIC, FALL:
			rows[0] = "#..........#."
			rows[1] = "#w#.......#w#"
			rows[2] = "#cc#######cc#"
			rows[5] = "#Sc#www##www#"
			rows[6] = "#Sc#w#w##w#w#"
			rows[7] = "#Sc#www##www#"
			if state.pose == FALL:
				rows[6] = "#Sc#www##www#"
				rows[7] = "#Sc#w#w##w#w#"
			elif fmod(t, 0.55) < 0.08:
				rows[5] = rows[8]
				rows[6] = "#Sc#w#w##w#w#"
				rows[7] = "#Sc##w####w##"
		WIN:
			if t < 0.23:
				rows[5] = "#Sc#www##www#"
				rows[6] = "#Sc#w#w##w#w#"
				rows[7] = "#Sc#www##www#"
			else:
				rows[6] = "#Sc##w###w###"
				rows[7] = "#Sc#w#w#w#w##"
		IDLE:
			if t < NAP_AFTER:
				return
			rows[0] = "............."
			rows[1] = "###.......###"
			rows[6] = rows[8]
			rows[7] = "#Sc#www##www#"


static func tail(g, state, c):
	var t = state.age
	match state.pose:
		PANIC:
			var flick = roundi(1.3 * sin(t * TAU * 4))
			g.stamp(
				[
					"..c..",
					".#wc.",
					"c#cc#",
					".#sc#",
					"c#cc#",
					".#sc#",
					"c#cc#",
					".#sc#",
					".#cc#",
					"..#cc##",
					"...#ccc#"
				],
				-13,
				-15 + flick,
				g.palette(c)
			)
			g.box(-10, -6, 8, 2, c)
		FALL:
			# The tip follows the base two beats later.
			for i in 12:
				var x = -6 - roundi(i * 0.42) + roundi(sin(t * TAU * 3 - i * 0.5))
				g.box(x - 1, -6 - i, 3, 3, g.INK)
				g.box(x, -5 - i, 1, 2, c if i < 10 else g.MILK)
		IDLE:
			g.box(-9, -4, 8, 3, g.INK)
			g.box(-8, -3, 6, 1, c)
			g.box(-11, -6, 4, 4, g.INK)
			g.box(-10, -5, 2, 2, c)
			g.box(-10, -6 - int(fmod(t - NAP_AFTER, 2.4) > 2.1), 2, 2, g.MILK)


static func gesture(g, state, c, armed):
	var t = state.age
	match state.pose:
		PANIC:
			var sweat = fmod(t, 0.55) / 0.55
			var x = -8 - roundi(sweat * 6)
			var y = -17 - roundi(sin(sweat * PI) * 5)
			g.stamp([".w.", "wm.", "mm."], x, y, {"w": g.MILK, "m": g.MINT})
			g.box(8, -12, 2, 1, c)
			g.box(8, -10, 3, 1, c)
		IDLE:
			var breath = fmod(t - NAP_AFTER, 2.4) / 2.4
			var x = 9 + roundi(2 * sin(breath * TAU))
			var y = -12 - roundi(11 * breath)
			if breath < 0.85:
				g.stamp(
					["www", "..w", ".w.", "w..", "www"],
					x,
					y,
					{"w": Color(g.MILK, minf(1, (0.85 - breath) * 5))}
				)
			g.box(-5, -2, 10, 2, g.INK)
			g.box(-4, -2, 3, 1, g.MILK)
			g.box(1, -2, 3, 1, g.MILK)
		FALL, WIN:
			for side in [-1, 1]:
				if armed and side > 0 and state.pose == FALL:
					continue
				var paw = roundi(sin(t * TAU * 3) * side * 3) - 10
				if state.pose == WIN:
					paw = -6 if t < 0.3 else -7 - celebration_height(t)
					var age = fmod(t + (0.4 if side > 0 else 0.0), 0.8)
					if t > 0.3 and age < 0.68:
						var x = side * (10 + roundi(5 * age))
						var y = -16 - roundi(age * 14)
						g.stamp(
							["c.c", "ccc", ".c."], x - 1, y, {"c": g.PINK if side > 0 else g.GOLD}
						)
				g.box(side * 6 - 1, min(paw, -6), 3, abs(paw + 6) + 2, g.INK)
				g.box(side * 6, min(paw, -6), 1, abs(paw + 6) + 1, c)
				g.stamp([".##.", "#ww#", "#cc#", ".##."], side * 8 - 2, paw - 2, g.palette(c))
