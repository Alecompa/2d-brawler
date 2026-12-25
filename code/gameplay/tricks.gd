extends RefCounted


# A buffered grab still works. Only a late press on an incoming trajectory
# stores a single faster return. Measure time to the paws at the original press.
static func timed_catch(s, p, shot, direct):
	if not s.movement.enabled("Perfect") or shot.v.length_squared() < 1:
		return false
	var gap = p.pos - Vector2(0, 18) - shot.pos
	var approach = gap.dot(shot.v) / shot.v.length_squared()
	# Count to the near edge of the hurtbox, before the shot reaches the centre.
	var impact = maxf(0, approach - 17.0 / shot.v.length())
	var window = s.combat.values["Catch ms"] * 0.001
	var elapsed = 0.0 if direct else maxf(0, window - p.catch_time)
	return (
		approach >= 0
		and elapsed + impact <= minf(window, s.movement.values["Perfect ms"] * 0.001)
		and (gap - shot.v * approach).length() <= 30
	)


static func return_speed(s, p):
	if s.combat.preview and p.perfect and s.movement.enabled("Perfect"):
		s.emit("riposte", p.pos - Vector2(0, 22), p.id)
		return 1.45
	return 1.0


static func starts_flop(s, p, keys, press):
	return (
		p.alive
		and p.ground
		and p.stun <= 0
		and p.rise <= 0
		and p.flop <= 0
		and p.bubble <= 0
		and p.slam <= 0
		and p.swing <= 0
		and p.hook <= 0
		and keys & s.DOWN
		and press & s.MEOW
		and s.movement.enabled("Flop")
	)


# Keep normal gravity, floor contacts and pit checks active throughout.
static func restrict(s, p, keys, press, start, dt, predict):
	p.stomp_guard = maxf(0, p.stomp_guard - dt) if s.movement.enabled("Stomp") else 0.0
	p.stun = maxf(0, p.stun - dt) if s.movement.enabled("Stomp") else 0.0
	p.rise = maxf(0, p.rise - dt)
	if not s.movement.enabled("Perfect"):
		p.perfect = false
	if not s.movement.enabled("Flop") and not p.limp:
		p.flop = 0.0
		p.rise = 0.0
	if p.limp:
		p.stomp_guard = s.duel.SHELTER
	if start:
		s.combat.clear_action(p)
		p.flop = dt
		p.slide = 0.0
		p.voice = 0.0
		p.buffer = -1.0
		if not predict:
			s.emit("flop", p.pos, p.id)
	elif p.flop > 0:
		p.flop += dt
		if s.duel.gets_up(s, p, keys, press, dt) if p.limp else (
			p.flop >= s.movement.values["Flop ms"] * 0.001
			or (p.flop >= 0.16 and (not keys & s.MEOW or press & s.JUMP))
		):
			p.flop = 0.0
			p.limp = false
			p.rise = 0.15
			if p.ground:
				p.v.y = -385
				p.launch_time = 0.08
				p.ground = false
				p.coyote = -1.0
			if not predict:
				s.emit("spring", p.pos, p.id)
	if p.flop > 0:
		p.lock = dt * 2
		p.v.x = move_toward(p.v.x, 0, dt * 900)
	return p.flop > 0 or p.rise > 0 or p.stun > 0


static func contacts(s):
	if s.movement.enabled("Crush") and s.map == 0 and s.machines.enabled:
		for side in 2:
			if s.machines.lifts[side] <= 4.35:
				continue
			var id = s.machines.movers[side]
			var before = s.machines.previous[id][1]
			var now = s.floors[id][1]
			for p in s.players:
				if (
					not p.alive
					or not p.ground
					or (
						absf(p.pos.x - s.machines.Spec.SHAFT_X[side])
						> s.movement.values["Crush width"] * 0.5
					)
				):
					continue
				# The returning car passes through one-way floors. Only pin a
				# grounded cat as the underside crosses head height.
				var top = s.hurtbox(p).position.y
				if before < top and now >= top:
					var operator = s.machines.operators[side]
					s.emit("crush", p.pos, operator)
					s.kill(p, operator, "crush")
	if not s.movement.enabled("Stomp"):
		return
	for p in s.players:
		if (
			not p.alive
			or not p.prev & s.DOWN
			or p.pos.y <= p.last_pos.y
			or p.flop > 0
			or p.stun > 0
			or p.bubble > 0
			or p.rise > 0
			or p.drop > 0
			or p.dash > 0
		):
			continue
		for q in s.players:
			if (
				p == q
				or s.teams.protected_from(p.id, q.id)
				or not q.alive
				or q.stomp_guard > 0
				or q.bubble > 0
				or q.dash > 0
				or absf(p.pos.x - q.pos.x) > 25
			):
				continue
			var top = s.hurtbox(q).position.y
			if p.last_pos.y > top + q.last_pos.y - q.pos.y or p.pos.y < top:
				continue
			p.pos.y = top
			p.v.y = -730
			p.launch_time = 0.18
			p.ground = false
			p.coyote = -1
			p.diving = false
			q.flop = 0.0
			q.slide = 0.0
			q.buffer = -1.0
			if s.duel.on("Dive KO"):
				s.duel.floor_cat(s, q)
			else:
				q.stun = s.movement.values["Stomp ms"] * 0.001
				q.stomp_guard = q.stun + 0.65
				s.combat.clear_action(q)
			s.party.reward(s, p, 20)
			s.emit("stomp", p.pos, p.id)
			break
