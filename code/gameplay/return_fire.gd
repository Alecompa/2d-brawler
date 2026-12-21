extends RefCounted


# A boomerang and a lid are physical weapons. Fire and Throw both put the
# one object in flight, even during Infinite Ammo and Map Lab.
static func release(sim, p, predict):
	var combat = sim.combat
	var blade = p.gun == combat.BOOMERANG
	if not predict:
		var speed = combat.values["Blade speed" if blade else "Lid speed"]
		var velocity = p.aim * speed
		velocity *= sim.Tricks.return_speed(sim, p)
		if not blade:
			velocity.y -= 95
		var shot = combat.projectile(sim, p, velocity, 1.25)
		shot.thrown = true
		shot.ammo = p.ammo
		if blade:
			cast(sim, shot, p.wind)
		sim.emit("blade" if blade else "lid", shot.pos, p.id)
		sim.party.stats[p.id][0] += 1
	p.cd = combat.DELAY[p.gun]
	combat.clear_action(p)
	p.gun = -1
	p.ammo = 0


# The return targets the launch point. The owner can move away, catch the
# blade, or be hit. A bat takes ownership and starts a fresh trip from contact.
static func endpoint(sim, origin, dir, wind):
	var reach = sim.combat.values["Blade reach"] * sim.Combat.Escapes.range_scale(wind)
	if dir.x:
		var edge = 0 if dir.x < 0 else sim.bounds.x
		reach = minf(reach, (edge - origin.x) / dir.x)
	if dir.y < 0:
		reach = minf(reach, -origin.y / dir.y)
	var point = origin + dir * maxf(0, reach)
	return Vector2(clampf(point.x, 0, sim.bounds.x), maxf(point.y, 0))


static func cast(sim, shot, wind = 0.0):
	var speed = shot.v.length()
	shot.home = shot.pos
	shot.turn = endpoint(sim, shot.pos, shot.v.normalized(), wind)
	var reach = shot.home.distance_to(shot.turn)
	shot.pause = sim.combat.values["Turn ms"] * 0.001
	shot.back = -shot.v
	shot.life = 2 * maxf(0, reach) / speed + shot.pause + 0.05


static func step(sim, shot, dt):
	if shot.banks == 0:
		var dest = shot.pos.move_toward(shot.turn, shot.v.length() * dt)
		if dest == shot.turn:
			shot.banks = 1
			shot.v = Vector2.ZERO
			sim.events.append(["return", dest, shot.owner, shot.back.normalized()])
		return dest
	if shot.pause > 0:
		shot.pause -= dt
		return shot.pos
	shot.v = shot.back
	var dest = shot.pos.move_toward(shot.home, shot.v.length() * dt)
	if dest == shot.home:
		shot.life = 0
	return dest


# Face a shot to absorb it. Sweep the segment so even fast pellets cannot
# tunnel through. Bombs, melee and steep dive shots bypass the guard.
static func blocked(sim, p, shot, dest):
	var travel = dest - shot.pos
	if (
		p.get("flop", 0) > 0
		or p.get("stun", 0) > 0
		or p.ammo <= 0
		or -p.face * travel.x <= absf(travel.y)
	):
		return false
	var center = p.pos + Vector2(p.face * 26, -10 if p.slide > 0 else -22)
	var shield = Rect2(center - Vector2(6, 26), Vector2(12, 52))
	if not sim.scenery.crosses(shield, shot.pos, dest):
		return false
	var contact = dest.clamp(shield.position, shield.end)
	if shot.thrown:
		var drop = Vector2(contact.x, minf(contact.y, p.pos.y - 16))
		sim.combat.loose(sim, drop, shot.gun, shot.ammo)
	sim.events.append(["block", contact, p.id, Vector2(p.face, 0)])
	return true
