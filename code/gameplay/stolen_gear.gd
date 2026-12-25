extends RefCounted

const WIND_TIME = 0.85
const CAPACITY = 6
const LATCH_TIME = 0.2


static func center(p):
	return p.pos - Vector2(0, 10 if p.slide > 0 else 14 if p.get("crouch", false) else 22)


static func lined_up(delta, aim, reach, width):
	var along = delta.dot(aim)
	return along >= 0 and along <= reach and absf(delta.cross(aim)) <= width


static func magnetic(c, gun):
	return gun >= 0 and gun not in [1, c.BAT, c.TUNA, c.MAGNET, c.BOX]


# Resolve after every player has acted. A grab, catch or throw on this tick
# gets priority. The host spends a charge only on actual contact.
static func magnet(sim, p, dt = 1.0 / 120):
	var c = sim.combat
	if (
		not p.alive
		or p.gun != c.MAGNET
		or p.ammo <= 0
		or p.cd > 0
		or p.guard > 0
		or p.bubble > 0
		or p.stun > 0
		or p.flop > 0
		or p.rise > 0
	):
		p.wind = 0.0
		p.magnet_target = -1
		return
	var start = center(p)
	var reach = c.values["Magnet dist"]
	var pulled = false
	for shot in sim.shots:
		if shot.gun not in [2, c.STICKY] or shot.stuck >= 0 or start.distance_to(shot.pos) > reach:
			continue
		# Never drain the rack by attracting the same live fuse each tick.
		if shot.has("drawn"):
			continue
		pulled = true
		shot.drawn = true
		shot.reel = start
		shot.v = shot.pos.direction_to(start) * 1450
	var target = null
	if not pulled:
		for q in sim.players:
			if sim.teams.protected_from(p.id, q.id):
				continue
			if p.id == q.id or not q.alive or q.guard > 0 or q.ammo <= 0 or not magnetic(c, q.gun):
				continue
			var distance = start.distance_to(center(q))
			if distance <= reach:
				reach = distance
				target = q
	# Bombs interrupt the coil immediately. A different target starts a fresh charge.
	if target:
		if p.magnet_target != target.id:
			p.magnet_target = target.id
			p.wind = 0.0
		p.wind += dt / LATCH_TIME
		if p.wind < 0.99999:
			return
	p.wind = 0.0
	p.magnet_target = -1
	if not pulled and not target:
		return
	p.cd = c.DELAY[c.MAGNET]
	p.kick = 0.09
	if sim.party.glitch != 2 and not sim.lab:
		p.ammo -= 1
		if p.ammo == 0:
			sim.emit("empty", start, p.id)
	sim.party.stats[p.id][0] += 1
	var end = start
	var gun = -1
	if target:
		gun = target.gun
		end = center(target)
		c.loose(sim, p.pos - Vector2(0, 16), p.gun, p.ammo)
		c.clear_action(target)
		c.clear_action(p)
		p.gun = gun
		p.ammo = target.ammo
		target.gun = -1
		target.ammo = 0
		p.guard = 0.42
		target.guard = 0.42
		sim.party.stats[p.id][2] += 1
		sim.party.reward(sim, p, 40)
		sim.emit("snatch", end, p.id)
	sim.events.append(["magnet", start, p.id, end, gun])


# The field is directional. Keep the rear open and never touch spawn
# dispensers or reset a live fuse. Captured bullets retain their owner
# until launch, so a disarm or KO simply lets them resume their flight.
static func inside(p, point, reach):
	var delta = point - center(p)
	return lined_up(delta, p.aim, reach, 42 + maxf(0, delta.dot(p.aim)) * 0.33)


# Fused pickups stay on the ground until a deliberate grab transfers
# the sticky. Launching the pickup would leave a dangling attachment.
static func movable(sim, item):
	if item.fixed or item.gun in [sim.Combat.BALL, sim.Combat.BOOMERANG]:
		return false
	for shot in sim.shots:
		if shot.has("pickup") and is_same(shot.pickup, item):
			return false
	return true


static func field_reach(c, wind):
	return c.values["Field dist"] * (0.7 + wind * 0.3)


static func attract(sim, p, dt):
	var c = sim.combat
	var reach = field_reach(c, p.wind)
	var core = center(p) + p.aim * 76
	for q in sim.players:
		if (
			q.id == p.id
			or sim.teams.protected_from(p.id, q.id)
			or not q.alive
			or q.bubble > 0
			or q.dash > 0
			or not inside(p, center(q), reach)
		):
			continue
		var offset = core - center(q)
		q.v += offset.limit_length(120) * (dt * 54)
		q.v = q.v.limit_length(920)
		q.lock = 0.03
	var count = 0
	for shot in sim.shots:
		if shot.get("field", -1) == p.id:
			count += 1
	for shot in sim.shots:
		if count >= CAPACITY:
			break
		if shot.has("field") or shot.thrown or shot.gun not in [0, 1, 3, c.DOUBLE, c.RICO]:
			continue
		if inside(p, shot.pos, reach):
			shot.field = p.id
			count += 1
	for item in sim.loot:
		if not movable(sim, item) or not inside(p, item.pos, reach):
			continue
		item.pos = item.pos.move_toward(core, dt * 780)
		item.vy = 0


static func suspend(sim, shot, dt):
	var p = sim.players[shot.field]
	if not p.alive or p.wind <= 0 or p.gun != sim.Combat.GRAVITY:
		shot.erase("field")
		return false
	var orbit = Vector2.RIGHT.rotated(shot.uid * 2.4 + sim.elapsed * 9) * 24
	shot.pos = shot.pos.move_toward(center(p) + p.aim * 76 + orbit, 1400 * dt)
	return true


static func release(sim, p):
	var c = sim.combat
	var core = center(p) + p.aim * 76
	var speed = 820 + p.wind * 730
	var count = 0
	for shot in sim.shots:
		if shot.get("field", -1) != p.id:
			continue
		shot.erase("field")
		shot.owner = p.id
		shot.returned = true
		shot.banks = 0
		shot.v = p.aim.rotated(0.035 * ((count + 1) % 3 - 1)) * speed
		shot.life = 1.0
		count += 1
	for item in sim.loot.duplicate():
		if count >= CAPACITY:
			break
		if not movable(sim, item) or item.pos.distance_to(core) > 85:
			continue
		var shot = c.projectile(sim, p, p.aim * speed - Vector2(0, 90), 1.25)
		shot.pos = item.pos
		shot.last_pos = item.pos
		shot.gun = item.gun
		shot.thrown = true
		shot.ammo = item.ammo
		sim.loot.erase(item)
		count += 1
	for q in sim.players:
		if sim.teams.protected_from(p.id, q.id):
			continue
		if p.id != q.id and q.alive and inside(p, center(q), 140 + p.wind * 130):
			if q.bubble > 0:
				c.Hazards.pop(sim, q)
				continue
			c.launch(q, p.aim * speed - Vector2(0, 240), 0.25)
			q.slam = 0.46
			q.hook = 0
	sim.events.append(["burst", center(p), p.id, p.aim])
