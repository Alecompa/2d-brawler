extends RefCounted

const Plans = preload("res://assets/maps/districts.gd")
const Maps = preload("res://assets/maps/arenas.gd")


static func reset(s):
	if s.map == Maps.SKYHOOK:
		s.machines.movers.append(Plans.GIRDER)


static func place(s, i):
	var phase = fposmod(s.machines.time, 6.0)
	var u = smoothstep(0.75, 3.0, phase) - smoothstep(3.75, 6.0, phase)
	var base = s.machines.base[i]
	var dx = 552.0 * u
	s.floors[i][0] = base[0] + dx
	s.floors[i][2] = base[2] + dx


# Water reaches the two lower grates at 2 s and the middle grate at
# 2.8 s. The ebb returns the grates in reverse order.
static func tide(time):
	var t = fposmod(time, 8.0)
	return 668 - 125 * clampf(minf(t, 8.0 - t) - 1.2, 0, 1.8)


static func advance(s, _dt, predict):
	var m = s.machines
	if s.map == Maps.HARBOUR:
		for i in Plans.FLOES:
			if not m.timers.has(i) and m.occupied(s, i):
				m.timers[i] = -Plans.CRACK_TIME
				if not predict:
					s.emit("bank", Vector2(s.floors[i][0], 540))
	elif s.map == Maps.FLOOD:
		for i in Plans.GRATES:
			var covered = tide(m.time) <= s.floors[i][1]
			if covered and not m.missing(i):
				m.collapse(s, i)
			if covered:
				# Keep the timer alive until the ebb actually exposes this slot.
				m.timers[i] = 1.0
			elif m.missing(i):
				m.timers.erase(i)
				m.rebuild(s)


static func on_metal(s, p):
	return p.ground and s.machines.on_floor(p.pos, s.floors[Plans.METAL])


static func interact(s, p, predict):
	if s.map != Maps.STORM or not on_metal(s, p):
		return
	var phase = fposmod(s.machines.time, Plans.CYCLE)
	if phase >= Plans.DISCHARGE and phase < Plans.DISCHARGE + 0.12:
		s.combat.launch(p, Vector2(-650 if p.pos.x < 640 else 650, -720), 0.18)
		p.launch_time = 0.18
		p.warp = 0.3
		if not predict:
			s.emit("bank", p.pos, p.id)


static func evade(s, p):
	var m = s.machines
	if not m.enabled or not p.ground:
		return 0
	if s.map == Maps.STORM and on_metal(s, p):
		var until = Plans.DISCHARGE - fposmod(m.time, Plans.CYCLE)
		if until > 0 and until < 0.25:
			return s.JUMP
	elif s.map == Maps.HARBOUR:
		for i in Plans.FLOES:
			if m.timers.get(i, -1.0) > -0.3 and m.on_floor(p.pos, s.floors[i]):
				return s.JUMP | (s.LEFT if p.pos.x < 640 else s.RIGHT)
	elif s.map == Maps.FLOOD:
		var y = tide(m.time)
		if fposmod(m.time, 8.0) < 3 and y > p.pos.y and y < p.pos.y + 32:
			return s.JUMP | (s.LEFT if p.pos.x < 640 else s.RIGHT)
	return 0
