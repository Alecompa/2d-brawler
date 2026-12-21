extends RefCounted

const Sim = preload("res://code/gameplay/match.gd")
# Longest interval between steering decisions, plus a simulation tick.
const STEP = 0.125
const MARGIN = 18.0


static func steer(keys, dir):
	keys &= ~(Sim.LEFT | Sim.RIGHT | Sim.DOWN | Sim.DASH)
	if dir:
		keys |= Sim.LEFT if dir < 0 else Sim.RIGHT
	return keys


static func landing_time(dy, vy, gravity):
	var discriminant = vy * vy + 2.0 * gravity * dy
	if discriminant < 0:
		return -1.0
	return (sqrt(discriminant) - vy) / gravity


static func supported(sim, x, y):
	for f in sim.machines.surfaces:
		if f[1] >= y and x >= f[0] + MARGIN and x <= f[2] - MARGIN:
			return true
	return false


static func can_cross(sim, p, dir, gravity):
	var jump = sim.tune.Jump * (1.2 if p.boost > 0 else 1.0) * sim.machines.fan_jump(sim, p)
	var speed = sim.tune.Speed
	var run_up = maxf(0, speed - p.v.x * dir) / sim.tune["Run accel"]
	for f in sim.machines.surfaces:
		var distance = (f[0] - p.pos.x if dir > 0 else p.pos.x - f[2]) + MARGIN
		if distance <= MARGIN:
			continue
		var time = landing_time(f[1] - p.pos.y, -jump, gravity)
		if distance < speed * (time - run_up * 0.5 - 0.04):
			return true
	return false


# Estimate where the cat would stop if it released the stick at the next
# decision. Never depend on a missing floor, an unused dash or a future lift.
static func guide(sim, p, keys):
	if p.hook > 0 or p.clinging or p.dash > 0:
		return keys
	var dir = int(bool(keys & Sim.RIGHT)) - int(bool(keys & Sim.LEFT))
	var speed = sim.tune.Speed
	# Bots brake by steering against their motion, like a player would.
	var brake = sim.tune["Run accel"] * sim.movement.TURN
	var gravity = sim.tune.Gravity * sim.machines.gravity(sim, p.pos.x, p.pos.y - 22)
	if sim.party.glitch == 1:
		gravity *= 0.5
	# A landing near the lip can last less than one decision interval.
	# Use the same short coyote window a human has to save a missed step.
	if not p.ground and p.coyote > 0 and p.v.y >= 0 and not p.prev & Sim.JUMP:
		if not supported(sim, p.pos.x, p.pos.y):
			return (keys & ~(Sim.DOWN | Sim.DASH)) | Sim.JUMP
	if p.ground:
		var step = dir * (speed * STEP + speed * speed / (2 * brake))
		var x = p.pos.x + step
		if keys & Sim.DOWN and keys & Sim.JUMP:
			if supported(sim, x, p.pos.y + 2):
				return keys
			# A pickup below a wall can be reachable straight down even
			# when holding toward it projects the landing past the edge.
			if absf(p.v.x) < 40 and supported(sim, p.pos.x, p.pos.y + 2):
				return keys & ~(Sim.LEFT | Sim.RIGHT | Sim.DASH)
			keys &= ~(Sim.DOWN | Sim.JUMP)
		if not dir or supported(sim, x, p.pos.y):
			return keys
		if not p.prev & Sim.JUMP and can_cross(sim, p, dir, gravity):
			return (keys & ~Sim.DOWN) | Sim.JUMP
		return steer(keys & ~Sim.JUMP, -signf(p.v.x) if absf(p.v.x) > 60 else 0.0)

	var accel = sim.tune["Run accel"]
	var dash = sim.movement.values["Dash speed"] * sim.movement.values["Dash ms"] * 0.001
	if p.boost > 0:
		dash *= 1.35
	if keys & Sim.DASH:
		if supported(sim, p.pos.x + dir * (dash + speed * speed / (2 * brake)), p.pos.y):
			return keys
		keys &= ~Sim.DASH
	if p.v.y < -320:
		return keys

	# Check the descending crossing of each live ledge. Braking now may
	# still carry us past a lip, so steer from the projected stop position.
	var stop = p.pos.x + p.v.x * absf(p.v.x) / (2 * brake)
	# Include the run-out after touchdown if the stick will still be held.
	var vx = move_toward(p.v.x, dir * speed, accel * STEP)
	var x = p.pos.x + (p.v.x + vx) * STEP * 0.5 + vx * absf(vx) / (2 * brake)
	var best = INF
	var target = 0.0
	var recover = false
	for f in sim.machines.surfaces:
		var time = landing_time(f[1] - p.pos.y, p.v.y, gravity)
		if time <= 0 or time < p.drop:
			continue
		var left = f[0] + MARGIN
		var right = f[2] - MARGIN
		if x >= left and x <= right:
			return keys
		var delta = clampf(stop, left, right) - stop
		var reach = time * speed
		var need_dash = absf(delta) > reach
		if (
			need_dash
			and (p.spent or not sim.movement.enabled("Dash") or absf(delta) > reach + dash)
		):
			continue
		var cost = absf(delta) + (dash if need_dash else 0.0)
		if cost < best:
			best = cost
			target = delta
			recover = need_dash
	if best == INF:
		return keys
	keys = steer(keys, signf(target))
	return keys | Sim.DASH if recover else keys
