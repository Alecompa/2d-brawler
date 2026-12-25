extends RefCounted
const Chase = preload("res://code/party_night/chase.gd")
const Districts = preload("res://code/gameplay/districts.gd")
const Variants = preload("res://code/gameplay/variants.gd")
const Concert = preload("res://code/gameplay/concert.gd")
const Train = preload("res://code/gameplay/train.gd")
const Navigation = preload("res://code/gameplay/bot_navigation.gd")
const Sim = preload("res://code/gameplay/match.gd")

# Decisions are spaced apart. Between them the bot holds ordinary player controls.
const LEVELS = ["Chill", "Normal", "Fierce"]
# Attack timing is independent of route choice and defensive reactions.
const LOOKAHEAD = [0.105, 0.145, 0.19]
const EVADE_COOLDOWN = [1.65, 1.1, 0.75]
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
var hold_until = 0.0
var reaction = 0.0
var retreat = 0.0
var via = null
var senses = preload("res://code/gameplay/bot_senses.gd").new()


func _init(seed_value):
	rng.seed = seed_value
	delay = rng.randf_range(0.1, 0.32)
	dodge = rng.randf_range(0.55, 1.65)
	hold_until = rng.randf_range(2.15, 2.85)


func controls(sim, p, dt):
	if not p.alive:
		held = 0
		via = null
		age = 0
		retreat = 0
		reaction = 0
		senses.reset()
		return 0
	delay -= dt
	age += dt
	cooldown -= dt
	reaction -= dt
	retreat -= dt
	dodge -= dt
	if p.bubble > 0:
		if delay <= 0:
			delay = [0.49, 0.31, 0.19][level]
			return Sim.JUMP
		return 0
	if sim.combat.preview and not sim.potato.active:
		if p.stun > 0 or p.rise > 0:
			return 0
		if p.limp:
			return senses.rise(sim, p, level)
		if p.flop > 0:
			return Sim.MEOW if p.flop < 0.32 else 0
		if sim.map == 0 and sim.machines.enabled and sim.movement.enabled("Crush"):
			for side in 2:
				var clock = sim.machines.lifts[side]
				var x = sim.machines.Spec.SHAFT_X[side]
				if (
					clock > 4.12
					and absf(p.pos.x - x) < 62
					and p.ground
					and p.pos.y > sim.machines.lift_y(clock)
				):
					return Sim.RIGHT if side == 0 else Sim.LEFT
		if (
			level > 0 and not p.ground and p.v.y > 0 and sim.movement.enabled("Stomp")
			and (senses.hunting or not sim.duel.on("Fair bots"))
		):
			for q in sim.players:
				if (
					q != p
					and not sim.teams.allies(p.id, q.id)
					and q.alive
					and q.stomp_guard <= 0
					and absf(p.pos.x - q.pos.x) <= 21
					and q.pos.y - p.pos.y > 44
					and q.pos.y - p.pos.y < 115
					and platform_below(sim, p.pos.x, p.pos.y) < sim.bounds.y
				):
					return Sim.DOWN
	if delay <= 0:
		delay = rng.randf_range(0.065, 0.115)
		if sim.potato.active:
			delay = [0.125, 0.085, 0.055][level]
			held = Chase.decide(sim, p, self)
		else:
			if sim.duel.on("Fair bots"):
				senses.look(sim, p, age, rng)
			held = decide(sim, p)
	if sim.map == Sim.Arenas.TRAIN and level > 0 and Train.evade(sim, p):
		return Sim.DOWN | Sim.JUMP
	if level > 0 and sim.machines.enabled and sim.map >= Sim.Arenas.CONCERT:
		var escape = 0
		if sim.map == Sim.Arenas.CONCERT:
			escape = Concert.evade(sim, p)
		elif sim.map <= Sim.Arenas.FLOOD:
			escape = Districts.evade(sim, p)
		else:
			escape = Variants.evade(sim, p)
		if escape:
			return escape
	return held


func platform_below(sim, x, y):
	var floor_y = 9999
	for f in sim.machines.surfaces:
		if x >= f[0] + 4 and x <= f[2] - 4 and f[1] >= y:
			floor_y = min(f[1], floor_y)
	return floor_y


# Only backpedal when there is room on this ledge for a step and braking.
func room_behind(sim, p, dir):
	var x = p.pos.x - dir * (sim.tune.Speed * 0.16 + 18)
	for floor in sim.machines.surfaces:
		if (
			abs(floor[1] - p.pos.y) < 3
			and minf(x, p.pos.x) >= floor[0] + 8
			and maxf(x, p.pos.x) <= floor[2] - 8
		):
			return true
	return false


# Read a short stretch of a visible projectile's flight, then commit to one
# response. All counters use player actions, including their ordinary cooldowns.
func defend(sim, p):
	if reaction > 0 or p.hook > 0:
		return 0
	var center = p.pos - Vector2(0, 22)
	var threat = null
	var eta = LOOKAHEAD[level]
	for shot in sim.shots:
		if sim.teams.protected_from(shot.owner, p.id) or shot.has("field"):
			continue
		if sim.duel.on("Fair bots") and shot.owner != p.id and not senses.noticed(sim, shot, age):
			continue
		if not shot.thrown and shot.gun == Sim.Combat.TUNA and shot.banks > 0:
			if (
				shot.life < 0.26
				and Sim.Combat.Hazards.grounded(sim, p, Sim.Combat.Hazards.circuit(sim, shot))
			):
				return Sim.JUMP
			continue
		if not shot.thrown and shot.gun in [2, Sim.Combat.STICKY]:
			if (
				level == 2
				and shot.life < 0.44
				and p.ground
				and shot.stuck != p.id
				and center.distance_to(shot.pos) < sim.tune["Blast radius"] + 30
			):
				reaction = 0.65
				return Sim.JUMP | (Sim.LEFT if center.x < shot.pos.x else Sim.RIGHT)
			continue
		if shot.owner == p.id and shot.get("banks", 0) == 0:
			continue
		# Closest approach in the cat's frame, including diagonal shots.
		var gap = center - shot.pos
		var relative = shot.v - p.v
		if relative.length_squared() < 1:
			continue
		var t = gap.dot(relative) / relative.length_squared()
		if t <= 0 or t > eta or t >= shot.life:
			continue
		var miss = relative * t - gap
		var gravity = (
			930 if shot.thrown and shot.gun != Sim.Combat.BOOMERANG else 550 if shot.gun == 1 else 0
		)
		miss.y += 0.5 * gravity * sim.machines.gravity(sim, shot.pos.x, shot.pos.y) * t * t
		if absf(miss.x) <= 18 and absf(miss.y) <= 23:
			eta = t
			threat = shot
	if not threat:
		return 0
	var face = Sim.LEFT if center.x > threat.pos.x else Sim.RIGHT
	if (
		threat.gun != Sim.Combat.ROCKET
		and p.gun == Sim.Combat.LID
		and absf(threat.v.x) > absf(threat.v.y)
	):
		# Hold the shield into the volley instead of throwing it away.
		return face
	if (
		level > 0
		and p.gun == Sim.Combat.GRAVITY
		and p.ammo > 0
		and p.cd <= 0
		and not threat.thrown
		and threat.gun in [0, 1, 3, Sim.Combat.DOUBLE, Sim.Combat.RICO]
		and absf(center.y - threat.pos.y) < 44
	):
		return face | Sim.FIRE
	if level == 2:
		if (
			p.gun in [Sim.Combat.BAT, Sim.Combat.BLADE]
			and p.cd <= 0
			and center.distance_to(threat.pos) < 175
			and not (p.gun == Sim.Combat.BLADE and threat.thrown)
		):
			reaction = 0.55
			return face | Sim.FIRE
		if threat.thrown and sim.combat.enabled("Catch") and eta < 0.12 and not held & Sim.GRAB and can_grab(sim, p):
			reaction = 0.55
			return Sim.GRAB
	if not p.ground or p.slide > 0 or eta < 0.045:
		return 0
	if (
		sim.combat.preview
		and level > 0
		and sim.movement.enabled("Flop")
		and not threat.thrown
		and threat.gun in [0, Sim.Combat.RICO]
		and absf(p.v.x) < 50
		and absf(threat.v.y) < 5
		and threat.pos.y < p.pos.y - 18
	):
		reaction = EVADE_COOLDOWN[level]
		return Sim.DOWN | Sim.MEOW
	var response = Sim.JUMP
	if absf(threat.v.y) > absf(threat.v.x):
		response = Sim.RIGHT if face == Sim.LEFT else Sim.LEFT
	elif (
		level > 0
		and absf(p.v.x) > sim.tune.Speed * 0.35
		and sim.movement.enabled("Slide")
		and not held & Sim.DOWN
		and threat.pos.y + threat.v.y * eta < p.pos.y - 20
	):
		var dir = signf(p.v.x)
		var motion = sim.movement.values
		var distance = motion["Slide speed"] * motion["Slide ms"] * 0.001
		for f in sim.machines.surfaces:
			if absf(f[1] - p.pos.y) > 2 or p.pos.x < f[0] or p.pos.x > f[2]:
				continue
			var end = p.pos.x + dir * (distance + 60)
			if end > f[0] and end < f[2]:
				response = Sim.DOWN | (Sim.RIGHT if dir > 0 else Sim.LEFT)
				break
	if response == Sim.JUMP and held & Sim.JUMP:
		return 0
	reaction = EVADE_COOLDOWN[level]
	dodge = 1.1
	return response


# Under the duel rules the same button throws while a weapon is in hand.
func can_grab(sim, p):
	return p.gun < 0 or not sim.duel.on("Y throws")


func decide(sim, p):
	if p.perfect and p.wind > 0 and p.gun in [Sim.Combat.BOOMERANG, Sim.Combat.BALL]:
		return 0
	if p.gun == Sim.Combat.BOX:
		# Toss straight up and follow the reward as it falls.
		return Sim.UP | Sim.FIRE
	if sim.combat.preview and p.perfect and sim.combat.enabled("Throw"):
		for other in sim.players:
			if sim.teams.allies(p.id, other.id):
				continue
			if other.id != p.id and other.alive and absf(other.pos.y - p.pos.y) < 24:
				return Sim.THROW | (Sim.RIGHT if other.pos.x > p.pos.x else Sim.LEFT)
	var counter = defend(sim, p)
	return Navigation.guide(sim, p, counter if counter else plan(sim, p))


func plan(sim, p):
	var enemy = null
	var best = INF
	for other in sim.players:
		if not other.alive or other.id == p.id or sim.teams.allies(p.id, other.id):
			continue
		var dist = other.pos.distance_to(p.pos)
		if dist < best:
			enemy = other
			best = dist
	if enemy == null:
		return 0
	var fair = sim.duel.on("Fair bots")
	if fair:
		enemy = senses.seen(enemy)
		best = enemy.pos.distance_to(p.pos)
	# A spent weapon still makes a dangerous throw. Let the final swing or hook finish.
	if p.gun >= 0 and p.ammo == 0 and p.hook <= 0 and p.swing <= 0:
		var discard = Sim.THROW if sim.combat.enabled("Throw") else Sim.GRAB
		if held & discard:
			return 0
		return discard | (Sim.RIGHT if enemy.pos.x >= p.pos.x else Sim.LEFT)
	# A trapped opponent is an opening for a steal, not a reason to
	# waste another shot freeing them. Close the gap before the third tap.
	if (
		p.gun == Sim.Combat.BUBBLE
		and enemy.bubble > 0
		and enemy.gun >= 0
		and sim.combat.enabled("Steal")
		and best <= sim.combat.values["Steal reach"]
		and p.guard <= 0
		and enemy.guard <= 0
		and can_grab(sim, p)
	):
		return Sim.GRAB if not held & Sim.GRAB else 0
	# Break long close-range stalemates. A tool can become a projectile
	# once the opponent has had a chance to dodge or jump the hazard.
	if (
		sim.combat.preview
		and p.gun in [Sim.Combat.TUNA, Sim.Combat.BAT, Sim.Combat.BUBBLE, Sim.Combat.HOOK]
		and p.swing <= 0
		and p.hook <= 0
		and enemy.bubble <= 0
		and sim.combat.enabled("Throw")
		and not held & Sim.THROW
	):
		if (
			absf(p.pos.y - enemy.pos.y) < 24
			and best < 260
			and (
				age > 5
				or (
					p.gun in [Sim.Combat.TUNA, Sim.Combat.BUBBLE]
					and p.ammo < Sim.LOAD[p.gun]
					and best < 145
				)
			)
		):
			return Sim.THROW | (Sim.RIGHT if enemy.pos.x > p.pos.x else Sim.LEFT)
	if p.gun == Sim.Combat.GRAVITY and p.wind > 0:
		# Return a captured volley while the target is still in the lane.
		if p.wind > 0.2 and absf(enemy.pos.y - p.pos.y) < 40:
			for shot in sim.shots:
				if shot.get("field", -1) == p.id and shot.pos.distance_to(p.pos) < 120:
					return 0
		return Sim.FIRE if p.wind < 0.46 + 0.12 * level else 0
	if p.gun == Sim.Combat.BOOMERANG and p.wind > 0:
		var reach = sim.combat.values["Blade reach"] * Sim.Combat.Escapes.range_scale(p.wind)
		if best <= reach or p.wind >= 1.0:
			return 0
		return Sim.FIRE | (held & (Sim.UP | Sim.LEFT | Sim.RIGHT))
	if p.gun == Sim.Combat.BALL and p.wind > 0:
		return Sim.FIRE if best > 500 and p.wind < 0.7 else 0
	var goal = enemy.pos
	var keys = 0
	var cautious = level == 0 and age < hold_until and p.ground and not sim.duel.on("Far guns")
	var passing = fair and not senses.hunting and p.gun >= 0
	if passing:
		goal = senses.destination(sim, p, enemy, rng)
	if level == 2 and not passing:
		# Intercept a runner with close weapons instead of following their last step.
		if p.gun in [Sim.Combat.BAT, Sim.Combat.BLADE, 3, Sim.Combat.DOUBLE] and best > 120:
			goal.x = clampf(goal.x + enemy.v.x * 0.16, 16, sim.bounds.x - 16)
	if p.gun < 0:
		best = INF
		for item in sim.loot:
			if item.wait > 0:
				continue
			var dist = item.pos.distance_to(p.pos - Vector2(0, 18))
			if cautious and dist >= 78:
				continue
			if level == 2 and item.get("gold", false) and dist < 360 and dist >= 78:
				# Prefer a nearby crown over a longer detour, never skip a free grab.
				dist = maxf(79, dist * 0.68)
			if dist < best:
				goal = item.pos + Vector2(0, 16)
				best = dist
		if best < 78 and not held & Sim.GRAB:
			keys |= Sim.GRAB
		if cautious:
			return keys

	# Keep steering toward the intermediate ledge until touchdown. Turning
	# back to a high pickup mid-jump can strand two unarmed bots below it.
	if p.ground or p.gun >= 0 or via not in sim.machines.surfaces:
		via = null
	elif via != null and best >= 78:
		goal = Vector2(clampf(p.pos.x, via[0] + 36, via[2] - 36), via[1])
	var dx = goal.x - p.pos.x
	var dy = goal.y - p.pos.y
	var dir = signf(dx) if abs(dx) > 14 else 0.0
	var below = platform_below(sim, p.pos.x, p.pos.y + 2)
	var edge = platform_below(sim, p.pos.x + dir * 65, p.pos.y)
	# Chill waits with its local pickup and gives approaching players space.
	# Fierce fires and shifts back from retaliation before pressing in again.
	var ranged = (
		p.gun
		in [0, 1, 2, Sim.Combat.RICO, Sim.Combat.STICKY, Sim.Combat.BOOMERANG, Sim.Combat.ROCKET]
	)
	var spacing = (
		p.ground
		and ranged
		and abs(dy) < 56
		and abs(dx) > 14
		and ((level == 0 and abs(dx) < 345) or (level == 2 and retreat > 0 and abs(dx) < 310))
	)
	if spacing:
		dir = -dir if abs(dx) < 245 and room_behind(sim, p, dir) else 0
		edge = platform_below(sim, p.pos.x + dir * 65, p.pos.y)
	if fair and senses.hunting and p.ground and ranged and p.ammo > 0 and abs(dy) < 24:
		# Take a stance in front of the rival instead of running into it.
		var side = signf(dx) if dx else float(p.face)
		if abs(dx) < 130 and room_behind(sim, p, side):
			dir = -side
			if p.face == side and sim.duel.on("Walk back"):
				keys |= Sim.DASH
		elif abs(dx) < 330:
			dir = 0.0 if p.face == side else side
		edge = platform_below(sim, p.pos.x + dir * 65, p.pos.y)
	if cautious:
		# The starter is within grab range. Do not spend the opening chasing a
		# second pickup or closing for a melee hit, even on a tiny platform.
		return (Sim.LEFT if dir < 0 else Sim.RIGHT) if spacing and dir else 0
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
				if p.gun < 0:
					via = f
	if p.ground:
		drop = dy > 65 and below < sim.bounds.y and abs(dx) < 148
		jump = not drop and (dy < -52 or edge > sim.bounds.y or (p.gun >= 0 and dodge <= 0))
		if jump:
			dodge = rng.randf_range(0.7, 1.8)
	elif p.v.y < 0:
		jump = true

	var way = [dx, dy]
	if passing:
		# Walk one way, but look at the rival.
		dx = enemy.pos.x - p.pos.x
		dy = enemy.pos.y - p.pos.y
	var level_aim = sim.duel.on("Level aim")
	if (
		p.gun >= 0
		and cooldown <= 0
		and age > OPENING[level]
		and (level == 2 or rng.randf() < COMMIT[level])
	):
		var distance = abs(dx)
		var offset = dy
		if level == 2 and p.gun in [0, 1, Sim.Combat.RICO] and not enemy.ground:
			var flight = minf(0.22, distance / (sim.tune["Shot speed"] * sim.duel.shot_scale(p.gun)))
			offset += enemy.v.y * flight + sim.tune.Gravity * flight * flight * 0.5
		if p.gun == 1:
			offset -= 275.0 * pow(distance / (sim.tune["Shot speed"] * 0.84 * sim.duel.shot_scale(1)), 2)
		var horizontal = abs(offset) < (52 if p.gun == 3 else 24)
		var diagonal = dy < -40 and abs(distance + dy) < 38
		var vertical = dy < -48 and distance < 23
		if level_aim:
			diagonal = false
			vertical = vertical and p.aim == Vector2.UP
			horizontal = horizontal and p.aim.y > -0.1
		if p.gun in [Sim.Combat.BAT, Sim.Combat.BLADE]:
			horizontal = distance < 100 and abs(dy) < 58
			diagonal = false
			vertical = false
		if p.gun == Sim.Combat.MAGNET:
			var metal = Sim.Combat.Gear.magnetic(sim.combat, enemy.gun)
			if not metal and distance < 420:
				keys |= Sim.THROW
			horizontal = false
			diagonal = false
			vertical = false
		if p.gun == Sim.Combat.BUBBLE and enemy.bubble > 0:
			horizontal = false
			diagonal = false
			vertical = false
		if p.gun == Sim.Combat.TUNA:
			# Throw the weapon when an armed rival is too close to wait for the shock.
			if (
				enemy.ground
				and distance < 270
				and absf(dy) < 25
				and (p.ammo < Sim.LOAD[p.gun] or (level > 0 and distance < 170 and enemy.gun >= 0))
				and sim.combat.enabled("Throw")
			):
				keys |= Sim.THROW
			horizontal = not keys & Sim.THROW and distance < 530 and dy >= -30 and dy < 200
			diagonal = false
			vertical = false
		if p.gun == Sim.Combat.GRAVITY:
			horizontal = distance < sim.combat.values["Field dist"] and abs(offset) < 70
		if p.gun == Sim.Combat.ROCKET:
			horizontal = abs(offset) < 38
			if best < sim.tune["Blast radius"] * 1.4:
				keys |= Sim.THROW
				horizontal = false
				diagonal = false
				vertical = false
		if p.gun == Sim.Combat.BALL:
			var landing = clampf(p.pos.x + signf(dx) * 360, 16, sim.bounds.x - 16)
			horizontal = distance > 200 and platform_below(sim, landing, p.pos.y) < sim.bounds.y
			vertical = dy < -120 and distance < 160
			diagonal = false
			if not horizontal and not vertical and can_grab(sim, p):
				keys |= Sim.GRAB
		if p.gun == Sim.Combat.BOOMERANG and best > sim.combat.values["Blade reach"] * (1.0 + level * 0.5):
			horizontal = false
			diagonal = false
			vertical = false
		if p.gun == Sim.Combat.LID:
			var flight = distance / sim.combat.values["Lid speed"]
			horizontal = abs(dy + 95 * flight - 465 * flight * flight) < 27
		if p.gun == Sim.Combat.HOOK:
			if dy >= -70 and distance < 320:
				keys |= Sim.THROW
			horizontal = false
			diagonal = dy < -70
			vertical = diagonal and distance < 80
			if sim.duel.on("Hook up"):
				diagonal = diagonal and absf(distance + dy) < 150
				vertical = false
		if p.gun in [2, Sim.Combat.STICKY]:
			if (
				sim.combat.preview
				and distance < 230
				and abs(dy) < 30
				and sim.combat.enabled("Throw")
			):
				keys |= Sim.THROW
			horizontal = distance < 680 and dy > -110 and not keys & Sim.THROW
			# Give the live fuse room to land before chasing it.
			if horizontal and sim.combat.preview and p.ground and absf(dy) < 50 and distance < 420:
				retreat = 0.35
			diagonal = false
			vertical = false
		if (
			level == 2
			and p.gun in [3, Sim.Combat.DOUBLE]
			and distance > sim.tune["Shot speed"] * 0.28
		):
			horizontal = false
			diagonal = false
		if fair and p.gun == Sim.Combat.RICO and distance > 420:
			horizontal = false  # A miss from far away comes back several times.
		var clear = horizontal or diagonal or vertical
		if fair and clear != senses.fires(clear, age, level, rng):
			clear = false
			if senses.hunting and p.ground and p.face == signf(dx):
				# Lined up: no hop and no run for a moment, so the aim can be seen.
				if not keys & Sim.DASH:
					dir = 0.0
				jump = false
		if clear:
			if not keys & Sim.DASH:
				dir = 0.0 if vertical else signf(dx)
			if diagonal or vertical:
				keys |= Sim.UP
			keys |= Sim.FIRE
			cooldown = rng.randf_range(0.25, 0.48) * RECOVERY[level]
			if level == 2 and ranged:
				retreat = rng.randf_range(0.21, 0.35)
			if p.ground and edge < sim.bounds.y:
				jump = false
	if level_aim and senses.hunting and p.gun in sim.duel.BULLETS and p.ammo > 0 and sim.duel.on("Glide"):
		# A rival right overhead: jump, press again to glide, and fire upwards.
		if dy < -90 and dy > -460 and absf(dx) < 26 and not drop:
			dir = 0.0
			jump = p.glide > 0 or not held & Sim.JUMP
	dx = way[0]
	dy = way[1]
	if fair and p.ground and not drop:
		for shot in sim.shots:
			# Its own ricochet returns along the same line.
			if shot.owner == p.id and shot.gun == Sim.Combat.RICO and not shot.thrown and absf(shot.pos.y - p.pos.y + 22) < 30:
				jump = true
				if absf(shot.pos.x - p.pos.x) > 900:
					jump = false  # Too early. The hop would end in its path.
	# Cross long gaps at the apex and dive onto lower targets.
	if not p.ground and p.clinging and not held & Sim.JUMP:
		jump = true
		dir = -sim.movement.wall_side(p, sim.bounds.x)
	elif (
		not p.ground
		and not p.spent
		and sim.duel.dashes(sim)
		and abs(dx) > (525 if level == 0 else 260)
		and abs(p.v.y) < 320
		and dir
		and not keys & Sim.FIRE
	):
		keys |= Sim.DASH
	elif not p.ground and dy > 90 and abs(dx) < 78 and p.v.y >= 0 and below < sim.bounds.y:
		keys |= Sim.DOWN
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
				and (shot.owner != p.id or shot.get("banks", 0) > 0)
				and shot.pos.distance_to(p.pos) < 100
				and can_grab(sim, p)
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
