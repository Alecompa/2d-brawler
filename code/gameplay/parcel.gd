extends RefCounted


# Roll on impact. Stealing or catching a sealed parcel never duplicates the prize.
static func launch(s, p, predict):
	if not predict:
		var speed = s.combat.values["Throw speed"] * 0.53 * s.Tricks.return_speed(s, p)
		var velocity = p.aim * speed + Vector2.UP * 175
		var shot = s.combat.projectile(s, p, velocity, 0.85)
		shot.thrown = true
		shot.ammo = 1
		s.emit("toss", shot.pos, p.id)
	s.combat.clear_action(p)
	p.gun = -1
	p.ammo = 0


static func prize(s):
	var c = s.Combat
	var pool = [c.DOUBLE, 3, c.BLADE]
	if s.combat.preview:
		if s.map == 3:
			pool = [c.MAGNET, c.ROCKET]
		elif s.map == s.Arenas.MEDIUM:
			pool = [c.BOOMERANG, c.BUBBLE]
		else:
			pool = [c.ROCKET, c.GRAVITY, c.BOOMERANG, c.TUNA]
	var allowed = pool.filter(func(g): return s.combat.available(g))
	return 3 if allowed.is_empty() else allowed[s.rng.randi_range(0, allowed.size() - 1)]


static func advance(s, shot, dt):
	shot.v.y += 1500 * dt * s.machines.gravity(s, shot.pos.x, shot.pos.y)
	var dest = shot.pos + shot.v * dt
	var floor_y = s.land_y(shot.pos, dest)
	var hit = dest.x <= 12 or dest.x >= s.bounds.x - 12 or dest.y <= 80 or floor_y < 10000
	for q in s.players:
		if not q.alive or q.id == shot.owner:
			continue
		if s.combat.enabled("Catch") and q.catch_time > 0 and s.hurtbox(q).grow(24).has_point(dest):
			s.combat.catch_weapon(s, q, shot)
			return true
		if s.hurtbox(q).grow(8).has_point(dest):
			hit = true
			dest.y = minf(dest.y, q.pos.y - 16)
			break
	if not hit and shot.life > 0:
		shot.pos = dest
		return false
	dest.x = clampf(dest.x, 12, s.bounds.x - 12)
	dest.y = clampf(minf(dest.y, floor_y - 16), 80, s.bounds.y - 16)
	var gun = prize(s)
	s.combat.loose(s, dest, gun, s.LOAD[gun])
	s.loot.back().vy = -290
	s.emit("unbox", dest, shot.owner)
	return true
