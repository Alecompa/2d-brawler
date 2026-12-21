extends RefCounted

# Time for the launcher to ignite, and time for a rival to hit a stopped ball.
const IGNITION = 0.10
const ROCKET_LIFE = 1.65
const FLIGHT = 0.45
const SPEED = 800.0
const CHARGE_TIME = 0.70


static func fire(sim, p, predict):
	var c = sim.combat
	if p.gun == c.BALL:
		if not predict:
			var ball = c.projectile(sim, p, p.aim * SPEED, 0)
			aim_ball(sim, ball, p.aim, p.wind)
			sim.emit("orb", ball.pos, p.id)
		p.gun = -1
		p.ammo = 0
		c.clear_action(p)
	else:
		if not predict:
			var rocket = c.projectile(sim, p, p.aim * c.values["Missile spd"], ROCKET_LIFE)
			sim.emit("rocket", rocket.pos, p.id)
		if sim.movement.enabled("Recoil"):
			var kick = sim.movement.values["Recoil %"] * 0.01
			if kick > 0:
				# A downward blast can arrest a fast fall. Preserve steering after the impulse.
				c.launch(p, -p.aim * 1100 * kick, 0.105)
				if p.v.y < 0:
					p.launch_time = 0.28
		if sim.party.glitch != 2 and not sim.lab:
			p.ammo -= 1
			if p.ammo == 0 and not predict:
				sim.emit("empty", p.pos, p.id)
	if not predict:
		sim.party.stats[p.id][0] += 1


# The bat redirects the destination but never changes which cat will warp.
static func range_scale(wind):
	# A quick tap keeps the familiar distance, even on a slower controller.
	return 1.0 + clampf((wind - 0.15) / 0.85, 0, 1)


static func destination(sim, origin, direction, wind):
	var edge = sim.bounds - Vector2(16, 22)
	var ceiling = 122.0 * sim.bounds.y / 720 - 22
	return (origin + direction * SPEED * FLIGHT * range_scale(wind)).clamp(Vector2(16, ceiling), edge)


static func aim_ball(sim, shot, direction, wind = 0.0):
	shot.target = destination(sim, shot.pos, direction, wind)
	shot.v = shot.pos.direction_to(shot.target) * SPEED
	shot.life = shot.pos.distance_to(shot.target) / SPEED + sim.combat.values["Swap ms"] * 0.001


static func ball_step(sim, shot, dt):
	var p = sim.players[shot.owner]
	if not p.alive or shot.get("cancelled", false):
		return true
	var dest = shot.pos.move_toward(shot.target, SPEED * dt)
	if sim.dojo.active and dest != shot.pos:
		sim.dojo.strike(sim, shot, dest)
	shot.pos = dest
	if shot.pos == shot.target:
		shot.v = Vector2.ZERO
	if shot.life > 0:
		return false
	var old = p.pos - Vector2(0, 16)
	sim.combat.loose(sim, old, shot.gun, 1)
	p.pos = shot.target + Vector2(0, 22)
	p.last_pos = p.pos
	p.v = Vector2.ZERO
	p.ground = false
	p.clinging = false
	p.diving = false
	p.coyote = -1
	for field in ["dash", "slide", "drop", "hook", "lock", "launch_time", "slam"]:
		p[field] = 0.0
	sim.events.append(["swap", shot.target, p.id, old])
	return true


static func rocket_step(sim, shot, dt):
	var step = shot.v * dt
	if shot.life > ROCKET_LIFE - IGNITION:
		step *= 0.25
	var dest = shot.pos + step
	var floor_y = sim.land_y(shot.pos, dest)
	var hit = dest.x <= 0 or dest.x >= sim.bounds.x or dest.y <= 0 or floor_y < 10000
	dest.x = clampf(dest.x, 0, sim.bounds.x)
	dest.y = clampf(dest.y, 0, floor_y)
	if sim.scenery.strike(sim, shot, dest) or sim.party.cabinet(sim, dest, shot.owner):
		hit = true
	for q in sim.players:
		if (
			q.alive
			and q.id != shot.owner
			and not sim.teams.protected_from(shot.owner, q.id)
			and sim.scenery.crosses(sim.hurtbox(q).grow(4), shot.pos, dest)
		):
			hit = true
			break
	shot.pos = dest
	if not hit and shot.life > 0:
		return dest.y > sim.bounds.y + 80
	var radius = sim.tune["Blast radius"] * 1.25
	sim.party.stats[shot.owner][6] += 1
	sim.events.append(["detonate", dest, shot.owner, radius])
	sim.scenery.blast(sim, dest, shot.owner, radius)
	for q in sim.players:
		if (q.pos - Vector2(0, 22)).distance_to(dest) <= radius:
			sim.kill(q, shot.owner, "return" if shot.get("returned", false) else "")
	return true
