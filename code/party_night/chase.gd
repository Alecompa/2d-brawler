extends RefCounted

const Navigation = preload("res://code/gameplay/bot_navigation.gd")


static func intercept(s, p, level):
	var best = INF
	var goal = p.pos
	for q in s.players:
		if not q.alive or p.id == q.id:
			continue
		var distance = p.pos.distance_to(q.pos)
		var lead = minf(distance / s.tune.Speed, [0.0, 0.12, 0.25][level])
		var aim = q.pos + Vector2(q.v.x * lead, minf(0, q.v.y * lead))
		aim.x = clampf(aim.x, 22, s.bounds.x - 22)
		var cost = p.pos.distance_to(aim) + maxf(0, p.pos.y - aim.y - 160)
		if s.potato.locks.has(s.potato.pair(p.id, q.id)):
			cost += 300
			# Break contact before trying a return, even in a two-cat duel.
			if distance < 54:
				aim.x = 24 if p.pos.x > s.bounds.x * 0.5 else s.bounds.x - 24
		if cost < best:
			best = cost
			goal = aim
	return goal


static func decide(s, p, brain):
	var level = brain.level
	var chasing = s.potato.carrier == p.id
	var goal = intercept(s, p, level) if chasing else s.players[s.potato.carrier].pos
	if not chasing or p.ground or brain.via not in s.machines.surfaces:
		brain.via = null
	elif brain.via != null and goal.y < brain.via[1]:
		var f = brain.via
		goal = Vector2(clampf(p.pos.x, f[0] + 35, f[2] - 35), f[1])
	var delta = goal - p.pos
	var dir = signf(delta.x)
	var keys = 0
	if not chasing:
		dir = -dir if dir else p.face
		var corner = p.pos.x + dir * 110
		if corner < 16 or corner > s.bounds.x - 16:
			dir = -dir
			if p.ground:
				keys |= s.JUMP
		elif p.ground and absf(delta.x) < [75, 120, 165][level] and absf(delta.y) < 70:
			keys |= s.JUMP
			if delta.y < -12 and Navigation.supported(s, p.pos.x, p.pos.y + 2):
				keys |= s.DOWN
		elif not p.ground and p.v.y < 0 and p.prev & s.JUMP:
			keys |= s.JUMP
		elif level > 0 and not p.ground and absf(delta.x) < 130 and delta.y > 20:
			keys |= s.DASH
	elif p.ground:
		# Climb via a live intermediate ledge if a single jump won't reach.
		var jump_height = s.tune.Jump * s.tune.Jump / (2.0 * s.tune.Gravity)
		if delta.y < -jump_height:
			var best = INF
			for floor in s.machines.surfaces:
				var rise = p.pos.y - floor[1]
				if rise < 20 or rise > jump_height - 3:
					continue
				var x = clampf(p.pos.x, floor[0] + 35, floor[2] - 35)
				var cost = absf(x - p.pos.x) + 0.35 * absf(x - goal.x) - rise
				if cost < best:
					best = cost
					dir = signf(x - p.pos.x)
					brain.via = floor
			if brain.via != null:
				delta.x = clampf(p.pos.x, brain.via[0] + 35, brain.via[2] - 35) - p.pos.x
		if delta.y < -28 and absf(delta.x) < (240 if brain.via != null else 410):
			keys |= s.JUMP
		elif delta.y > 52 and absf(delta.x) < 225:
			keys |= s.DOWN | s.JUMP
		elif level > 0 and absf(delta.x) > 160 and absf(delta.y) < 50:
			keys |= s.DOWN
	else:
		if (delta.y < -20 or brain.via != null) and p.v.y < 0:
			keys |= s.JUMP
		if delta.y > 65 and p.v.y >= 0:
			keys |= s.DOWN
		if brain.via == null and level > 0 and absf(delta.y) < 38 and absf(delta.x) > 40:
			if level == 1 or s.potato.ticks <= 120 or absf(delta.x) < 170:
				keys |= s.DASH
	if dir:
		keys |= s.LEFT if dir < 0 else s.RIGHT
	return Navigation.guide(s, p, keys)
