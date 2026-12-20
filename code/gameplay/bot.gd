extends RefCounted
const Sim = preload("res://code/gameplay/match.gd")

# Decisions are spaced apart. Between them the bot holds ordinary player controls.
const LEVELS = ["Chill", "Normal", "Fierce"]
# Keep traversal responsive even on Chill. Gate only offensive decisions.
const OPENING = [1.65, 0.96, 0.46]
const RECOVERY = [3.4, 1.85, 1.0]
const COMMIT = [0.26, 0.53, 1.0]
var level = 2
var delay = 0.0
var held = 0
var rng = RandomNumberGenerator.new()
var cooldown = 0.0
var dodge = 0.0
var age = 0.0


func _init(seed_value):
	rng.seed = seed_value
	delay = rng.randf_range(0.1, 0.32)
	dodge = rng.randf_range(0.55, 1.65)


func controls(sim, p, dt):
	if not p.alive:
		held = 0
		age = 0
		return 0
	delay -= dt
	age += dt
	cooldown -= dt
	dodge -= dt
	if delay <= 0:
		delay = rng.randf_range(0.065, 0.115)
		held = decide(sim, p)
	return held


func platform_below(sim, x, y):
	var floor_y = 9999
	for f in sim.machines.surfaces:
		if x >= f[0] + 4 and x <= f[2] - 4 and f[1] >= y:
			floor_y = min(f[1], floor_y)
	return floor_y


func decide(sim, p):
	var enemy = null
	var best = INF
	for other in sim.players:
		if not other.alive or other.id == p.id:
			continue
		var dist = other.pos.distance_to(p.pos)
		if dist < best:
			enemy = other
			best = dist
	if enemy == null:
		return 0
	var goal = enemy.pos
	var keys = 0
	if p.gun < 0:
		best = INF
		for item in sim.loot:
			if item.wait > 0:
				continue
			var dist = item.pos.distance_to(p.pos - Vector2(0, 18))
			if dist < best:
				goal = item.pos + Vector2(0, 16)
				best = dist
		if best < 78 and not held & Sim.GRAB:
			keys |= Sim.GRAB

	var dx = goal.x - p.pos.x
	var dy = goal.y - p.pos.y
	var dir = signf(dx) if abs(dx) > 14 else 0.0
	var below = platform_below(sim, p.pos.x, p.pos.y + 2)
	var edge = platform_below(sim, p.pos.x + dir * 65, p.pos.y)
	var jump = false
	var drop = false
	# Move toward a reachable intermediate ledge for targets above jump height.
	if p.ground and -dy > sim.tune.Jump * sim.tune.Jump / (2.0 * sim.tune.Gravity):
		var cost = INF
		for f in sim.machines.surfaces:
			var rise = p.pos.y - f[1]
			if rise < 10 or rise > sim.tune.Jump * sim.tune.Jump / (2.0 * sim.tune.Gravity):
				continue
			var x = clampf(p.pos.x, f[0] + 22, f[2] - 22)
			var score = abs(x - p.pos.x) + abs(x - goal.x) * 0.35 - rise
			if score < cost:
				cost = score
				dir = signf(x - p.pos.x)
	if p.ground:
		drop = dy > 65 and below < sim.bounds.y and abs(dx) < 148
		jump = not drop and (dy < -52 or edge > sim.bounds.y or (p.gun >= 0 and dodge <= 0))
		if jump:
			dodge = rng.randf_range(0.7, 1.8)
	elif p.v.y < 0:
		jump = true
	elif p.pos.y > sim.bounds.y * 0.6 and platform_below(sim, p.pos.x, p.pos.y) > sim.bounds.y:
		var nearest = INF
		for f in sim.machines.surfaces:
			if f[1] < p.pos.y:
				continue
			var delta = clampf(p.pos.x, f[0] + 20, f[2] - 20) - p.pos.x
			if abs(delta) < nearest:
				nearest = abs(delta)
				dir = signf(delta)

	if (
		p.gun >= 0
		and cooldown <= 0
		and age > OPENING[level]
		and (level == 2 or rng.randf() < COMMIT[level])
	):
		var distance = abs(dx)
		var offset = dy
		if p.gun == 1:
			offset -= 275.0 * pow(distance / (sim.tune["Shot speed"] * 0.84), 2)
		var horizontal = abs(offset) < (52 if p.gun == 3 else 24)
		var diagonal = dy < -40 and abs(distance + dy) < 38
		var vertical = dy < -48 and distance < 23
		if p.gun in [Sim.Combat.BAT, Sim.Combat.BLADE]:
			horizontal = distance < 100 and abs(dy) < 58
			diagonal = false
			vertical = false
		if p.gun == Sim.Combat.HOOK:
			if dy >= -70 and distance < 320:
				keys |= Sim.THROW
			horizontal = false
			diagonal = dy < -70
			vertical = diagonal and distance < 80
		if p.gun in [2, Sim.Combat.STICKY]:
			horizontal = distance < 680 and dy > -110
			diagonal = false
			vertical = false
		if horizontal or diagonal or vertical:
			dir = 0.0 if vertical else signf(dx)
			if diagonal or vertical:
				keys |= Sim.UP
			keys |= Sim.FIRE
			cooldown = rng.randf_range(0.25, 0.48) * RECOVERY[level]
			if p.ground and edge < sim.bounds.y:
				jump = false
	# Cross long gaps at the apex and dive onto lower targets.
	if not p.ground and p.clinging and not held & Sim.JUMP:
		jump = true
		dir = -sim.movement.wall_side(p, sim.bounds.x)
	elif (
		not p.ground
		and not p.spent
		and abs(dx) > 260
		and abs(p.v.y) < 320
		and dir
		and not keys & Sim.FIRE
	):
		keys |= Sim.DASH
	elif not p.ground and dy > 90 and abs(dx) < 78 and p.v.y >= 0 and below < sim.bounds.y:
		keys |= Sim.DOWN
	elif p.ground and not jump and not drop and dir and abs(p.v.x) > 200 and not keys & Sim.FIRE:
		for shot in sim.shots:
			var gap = shot.pos.x - p.pos.x
			if (
				shot.owner != p.id
				and abs(gap) < 220
				and gap * shot.v.x < 0
				and abs(shot.pos.y - p.pos.y + 22) < 12
			):
				keys |= Sim.DOWN
				break
	if p.hook > 0:
		keys |= Sim.FIRE
	if not held & Sim.GRAB:
		if (
			level > 0
			and age > OPENING[level]
			and p.gun < 0
			and enemy.gun >= 0
			and enemy.pos.distance_to(p.pos) < 50
		):
			keys |= Sim.GRAB
		for shot in sim.shots:
			if (
				shot.get("thrown", false)
				and shot.owner != p.id
				and shot.pos.distance_to(p.pos) < 100
			):
				keys |= Sim.GRAB
	if dir < 0:
		keys |= Sim.LEFT
	if dir > 0:
		keys |= Sim.RIGHT
	if drop:
		keys |= Sim.DOWN | Sim.JUMP
	elif jump:
		keys |= Sim.JUMP
	return keys
