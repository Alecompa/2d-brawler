extends RefCounted

const TAPS = 3


static func fire(sim, p, origin):
	var c = sim.combat
	if p.gun == c.TUNA:
		c.projectile(sim, p, p.aim * 680 - Vector2(0, 160), 2.5)
		sim.emit("toss", origin, p.id)
	else:
		c.projectile(sim, p, p.aim * 740, 1.25)
		sim.emit("bubble", origin, p.id)


# The shot's bank slot carries a one-based socket ID while the fish is live.
# Recompute the circuit from live surfaces so broken sections stay safe.
static func circuit(sim, shot):
	var socket = shot.banks - 1
	if (
		socket < 0
		or socket >= sim.floors.size()
		or not sim.machines.surfaces.has(sim.floors[socket])
	):
		return []
	var result = [sim.floors[socket]]
	for group in sim.Arenas.CIRCUITS.get(sim.map, []):
		if socket in group:
			for i in group:
				if i != socket and sim.machines.surfaces.has(sim.floors[i]):
					result.append(sim.floors[i])
			break
	return result


static func grounded(sim, p, plates):
	if p.alive and p.ground:
		for f in plates:
			if sim.machines.on_floor(p.pos, f):
				return true
	return false


static func conduct(sim, s):
	var plates = circuit(sim, s)
	if plates.is_empty():
		return true
	var plate = plates[0]
	s.pos = Vector2(plate[0] + s.offset, plate[1])
	if s.life > 0:
		return false
	sim.emit("shock", s.pos, s.owner)
	for p in sim.players:
		if grounded(sim, p, plates):
			sim.kill(p, s.owner)
	return true


static func touches(q, origin, dest):
	var center = q.pos - Vector2(0, 22)
	return Geometry2D.get_closest_point_to_segment(center, origin, dest).distance_to(center) < 44


static func pop(sim, p, predict = false):
	p.bubble = 0.0
	p.wiggles = 0
	p.v = Vector2.ZERO
	if not predict:
		sim.emit("plink", p.pos - Vector2(0, 22), p.id)


static func float_cat(sim, p, press, dt, predict):
	if press & sim.JUMP:
		p.wiggles += 1
	p.bubble -= dt
	p.pos.y = maxf(122 * sim.bounds.y / 720, p.pos.y - 108 * dt)
	if p.wiggles >= TAPS or p.bubble <= 0:
		pop(sim, p, predict)


static func trap(sim, p):
	sim.combat.clear_action(p)
	p.bubble = sim.combat.values["Float ms"] * 0.001
	p.wiggles = 0
	p.ground = false
	p.clinging = false
	p.diving = false
	p.v = Vector2.ZERO
	p.buffer = -1.0
	p.coyote = -1.0
	for key in ["slam", "slide", "dash", "lock", "cling"]:
		p[key] = 0.0
	sim.emit("trap", p.pos - Vector2(0, 22), p.id)


static func step(sim, s, dt):
	var c = sim.combat
	var tuna = s.gun == c.TUNA
	if tuna and s.banks > 0:
		return conduct(sim, s)
	if tuna:
		s.v.y += 1250 * dt * sim.machines.gravity(sim, s.pos.x)
	var dest = s.pos + s.v * dt
	for q in sim.players:
		if not q.alive or q.id == s.owner:
			continue
		if q.bubble > 0 and touches(q, s.pos, dest):
			pop(sim, q)
			return true
		if q.gun == c.LID and c.ReturnFire.blocked(sim, q, s, dest):
			return true
		if not sim.scenery.crosses(sim.hurtbox(q).grow(6), s.pos, dest):
			continue
		if not tuna:
			trap(sim, q)
			return true
		if not s.has("slapped"):
			s.slapped = true
			sim.emit("bonk", dest, q.id)
			c.launch(q, Vector2(signf(s.v.x) * 440, -270), 0.11)
			s.v = Vector2(0, 180)
		break
	if tuna:
		var y = sim.land_y(s.pos, dest)
		if y < 10000:
			dest.y = y
			for i in sim.floors.size():
				var f = sim.floors[i]
				if not sim.machines.on_floor(dest, f) or not sim.machines.surfaces.has(f):
					continue
				if i in sim.Arenas.WOOD.get(sim.map, []):
					sim.emit("bonk", dest, s.owner)
					return true
				s.pos = dest
				s.v = Vector2.ZERO
				s.banks = i + 1
				s.offset = dest.x - f[0]
				s.life = c.values["Shock ms"] * 0.001
				sim.emit("sizzle", dest, s.owner)
				return false
	s.pos = dest
	return (
		s.life <= 0
		or dest.x < 0
		or dest.x > sim.bounds.x
		or dest.y > sim.bounds.y + 30
		or dest.y < 0 and not tuna
	)
