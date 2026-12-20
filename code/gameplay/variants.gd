extends RefCounted

const Maps = preload("res://assets/maps/arenas.gd")
const V = preload("res://assets/maps/variants.gd")


static func phase(t):
	return fposmod(t, V.PERIOD)


static func reverse(t):
	return floori(t / V.PERIOD) % 2 == 1


static func wave(t):
	var x = 320 + (phase(t) - V.SURGE) * 520
	return 1280 - x if reverse(t) else x


static func rise(t):
	var u = phase(t)
	return smoothstep(2.5, 3.15, u) - smoothstep(4.0, 5.35, u)


static func place(s, i):
	var m = s.machines
	if s.map == Maps.ERUPTION:
		s.floors[i][1] = Vector2(0, m.base[i][1] - 210 * rise(m.time)).y
	elif s.map == Maps.SNOW:
		var remaining = m.timers.get(i, 0.0)
		var sag = smoothstep(-0.9, 0.0, remaining) if remaining < 0 else 0.0
		s.floors[i][1] = Vector2(0, m.base[i][1] + 36 * sag).y


static func advance(s, dt):
	var m = s.machines
	if s.map == Maps.SNOW and not m.timers.has(V.BRIDGE) and m.occupied(s, V.BRIDGE):
		m.timers[V.BRIDGE] = -0.9
	elif s.map == Maps.DARK:
		var t = phase(m.time)
		if t >= V.OUTAGE and t - dt < V.OUTAGE:
			m.collapse(s, V.LANES[int(reverse(m.time))])


static func in_surge(s, p, lead):
	var t = s.machines.time
	if not s.machines.on_floor(p.pos, s.floors[4]) or not p.ground:
		return false
	var gap = (p.pos.x - wave(t)) * (-1 if reverse(t) else 1)
	return phase(t) >= V.SURGE - lead and gap >= -30 and gap <= 30 + lead * 520


static func interact(s, p, predict):
	if s.map == Maps.RAIN and in_surge(s, p, 0.0):
		s.combat.launch(p, Vector2(-880 if reverse(s.machines.time) else 880, -250), 0.18)
		p.launch_time = 0.18
		p.warp = 1.4
		if not predict:
			s.emit("bank", p.pos, p.id)


static func evade(s, p):
	var m = s.machines
	if s.map == Maps.RAIN and in_surge(s, p, 0.16):
		return s.JUMP
	if not p.ground:
		return 0
	if s.map == Maps.SNOW and m.timers.get(V.BRIDGE, -1.0) > -0.26 and m.on_floor(p.pos, s.floors[V.BRIDGE]):
		return s.JUMP
	if s.map == Maps.DARK and absf(phase(m.time) - V.OUTAGE + 0.1) < 0.1:
		if m.on_floor(p.pos, s.floors[V.LANES[int(reverse(m.time))]]):
			return s.JUMP
	return 0
