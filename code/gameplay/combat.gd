extends "res://code/gameplay/feature_settings.gd"

const SURFACE = 4  # Fighter indices 0 to 3 identify attached grenades.
const BOMB = 2
const DOUBLE = 4
const RICO = 5
const BLADE = 6
const BAT = 7
const STICKY = 8
const HOOK = 9
const BOOMERANG = 10
const LID = 11
const ROCKET = 12
const BALL = 13
const MAGNET = 14
const GRAVITY = 15
const TUNA = 16
const BUBBLE = 17
# Carried like a weapon but never a starting kit, rack weapon or Arms Race rung.
const BOX = 18
const Parcel = preload("res://code/gameplay/parcel.gd")
const Hazards = preload("res://code/gameplay/hazards.gd")
const Gear = preload("res://code/gameplay/stolen_gear.gd")
const Escapes = preload("res://code/gameplay/escapes.gd")
const ReturnFire = preload("res://code/gameplay/return_fire.gd")
const NAMES = [
	"Blaster",
	"Bow",
	"Bomb",
	"Scatter",
	"Double",
	"Ricochet",
	"Katana",
	"Bat",
	"Sticky",
	"Grapple",
	"Boomerang",
	"Lid",
	"Rocket",
	"Ball",
	"Magnet",
	"Gravity",
	"Tuna",
	"Bubble"
]
# Usage follows the kind of weapon. Guns carry a fixed load and click when
# empty. Melee weapons and the grapple never run out, so they hold a single
# token. A bomb is thrown itself, so it leaves the paw empty.
const AMMO = [9, 6, 1, 2, 2, 6, 1, 1, 3, 1, 1, 1, 3, 1, 3, 1, 2, 4]
const ENDLESS = [BLADE, BAT, HOOK]
const DELAY = [
	0.16,
	0.29,
	0.52,
	0.48,
	0.21,
	0.32,
	0.38,
	0.45,
	0.55,
	0.5,
	0.16,
	0.16,
	0.78,
	0.24,
	0.42,
	0.52,
	1.15,
	0.65
]
const KICK = [95, 55, 0, 560, 940, 140, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
const ROWS = {
	"Throw speed": [1200, 600, 2000, 50, "Throw"],
	"Steal reach": [55, 20, 90, 5, "Steal"],
	"Catch ms": [125, 40, 300, 5, "Catch"],
	"Double %": [100, 50, 180, 5, "Double"],
	"Banks": [3, 1, 6, 1, "Ricochet"],
	"Katana dash": [920, 400, 1600, 20, "Katana"],
	"Bat launch": [1550, 700, 2200, 50, "Bat"],
	"Sticky ms": [1350, 400, 3000, 50, "Sticky"],
	"Hook reach": [540, 200, 900, 20, "Grapple"],
	"Reel speed": [1250, 600, 2000, 50, "Grapple"],
	"Sparks %": [100, 20, 180, 10, "Sparks"],
	"Slow ms": [450, 100, 750, 50, "Slow"],
	"Time %": [25, 10, 80, 5, "Slow"],
	"Blade speed": [880, 480, 1480, 40, "Boomerang"],
	"Blade reach": [440, 160, 880, 20, "Boomerang"],
	"Turn ms": [100, 0, 400, 10, "Boomerang"],
	"Lid speed": [1200, 600, 2000, 50, "Lid"],
	"Missile spd": [940, 480, 1500, 20, "Rocket"],
	"Swap ms": [400, 180, 900, 20, "Ball"],
	"Magnet dist": [112, 64, 224, 8, "Magnet"],
	"Field dist": [420, 200, 620, 20, "Gravity"],
	"Shock ms": [850, 400, 1600, 50, "Tuna"],
	"Float ms": [1600, 750, 2500, 50, "Bubble"]
}

const BLADE_SECONDS = 0.09
# The expanded game set. Bare simulations opt in explicitly.
var preview = false


func _init():
	super(ROWS)


# One shot keeps its single attack for every weapon.
static func endless(sim, g):
	return g in ENDLESS and sim.party.glitch != 4


func gun_count():
	return NAMES.size() if preview else BOOMERANG


func available(g):
	return g < DOUBLE or (g < gun_count() and enabled(NAMES[g]))


func cycle(index):
	var g = posmod(index, gun_count())
	while not available(g):
		g = (g + 1) % gun_count()
	return g


func clear_action(p):
	p.magnet_target = -1
	p.perfect = false
	p.wind = 0.0
	p.swing = 0.0
	p.hook = 0.0
	p.catch_time = 0.0
	p.queue = 0.0
	p.climb = 0.0


func loose(sim, pos, gun, ammo):
	if gun < 0 or ammo <= 0:
		return
	sim.loot.append({pos = pos, gun = gun, ammo = ammo, wait = 0.0, fixed = false, vy = 0.0})
	# Bound unattended drops during long training sessions.
	if sim.loot.size() > sim.fixed_count + 20:
		sim.loot.remove_at(sim.fixed_count)


func transfer_sticky(sim, item, p):
	for shot in sim.shots:
		if shot.has("pickup") and is_same(shot.pickup, item):
			shot.erase("pickup")
			shot.stuck = p.id
			sim.emit("stick", p.pos, p.id)


func take(sim, p, item):
	transfer_sticky(sim, item, p)
	loose(sim, p.pos - Vector2(0, 16), p.gun, p.ammo)
	clear_action(p)
	p.gun = item.gun
	p.ammo = item.ammo
	if item.fixed:
		item.wait = sim.refill_delay(item)
	else:
		sim.loot.erase(item)
	sim.emit("grab", p.pos, p.id)


func grab(sim, p):
	var center = p.pos - Vector2(0, 18)
	# Catch takes precedence over a pickup under the player's feet.
	if enabled("Catch"):
		for shot in sim.shots:
			if not shot.thrown or (shot.owner == p.id and shot.get("banks", 0) == 0):
				continue
			if shot.pos.distance_to(center) < 65:
				catch_weapon(sim, p, shot, true)
				sim.shots.erase(shot)
				return
			if shot.v == Vector2.ZERO:
				continue
			var window = values["Catch ms"] * 0.001
			var closest = Geometry2D.get_closest_point_to_segment(
				center, shot.pos, shot.pos + shot.v * window
			)
			if closest.distance_to(center) < 48:
				p.catch_time = window
				return
	if enabled("Steal") and p.guard <= 0:
		for target in sim.players:
			if sim.teams.protected_from(p.id, target.id) or target == p or not target.alive or target.gun < 0 or target.guard > 0:
				continue
			if p.pos.distance_to(target.pos) > values["Steal reach"]:
				continue
			loose(sim, center, p.gun, p.ammo)
			clear_action(p)
			clear_action(target)
			p.gun = target.gun
			p.ammo = target.ammo
			target.gun = -1
			target.ammo = 0
			target.guard = 0.42
			p.guard = 0.42
			sim.party.stats[p.id][2] += 1
			sim.party.reward(sim, p, 40)
			sim.emit("steal", center, p.id)
			return
	var nearest = null
	var dist = 79.0
	for item in sim.loot:
		if item.wait > 0:
			continue
		var d = item.pos.distance_to(center)
		if d < dist:
			nearest = item
			dist = d
	if nearest:
		take(sim, p, nearest)
	else:
		loose(sim, p.pos - Vector2(0, 16), p.gun, p.ammo)
		clear_action(p)
		p.gun = -1
		p.ammo = 0
		if enabled("Catch"):
			p.catch_time = values["Catch ms"] * 0.001
		sim.emit("grab", p.pos, p.id)


# Put the weapon down on the spot and keep the paws free.
func lay(sim, p):
	loose(sim, p.pos - Vector2(0, 16), p.gun, p.ammo)
	clear_action(p)
	p.gun = -1
	p.ammo = 0
	sim.emit("grab", p.pos, p.id)


# The height of the barrel above the feet.
static func muzzle(p):
	if p.get("glide", 0) > 0 and p.aim == Vector2.UP:
		return Vector2(-16 * p.face, 22)
	return Vector2(0, 10 if p.slide > 0 else 14 if p.get("crouch", false) else 22)


func catch_weapon(sim, p, shot, direct = false):
	var perfect = sim.combat.preview and sim.Tricks.timed_catch(sim, p, shot, direct)
	loose(sim, p.pos - Vector2(0, 16), p.gun, p.ammo)
	clear_action(p)
	p.gun = shot.gun
	p.ammo = shot.ammo
	p.guard = 0.3
	p.perfect = perfect
	if perfect:
		sim.emit("perfect", p.pos - Vector2(0, 28), p.id)
	sim.party.reward(sim, p, 35)
	sim.emit("catch", shot.pos, p.id)


func projectile(sim, p, velocity, life):
	sim.shot_serial += 1
	var origin = p.pos - muzzle(p)
	var shot = {
		uid = sim.shot_serial,
		pos = origin,
		last_pos = origin,
		v = velocity,
		gun = p.gun,
		owner = p.id,
		life = life,
		thrown = false,
		banks = 0,
		stuck = -1
	}
	sim.shots.append(shot)
	return shot


func toss(sim, p):
	if p.gun < 0 or not enabled("Throw"):
		return
	if p.gun == BOX:
		Parcel.launch(sim, p, false)
		return
	if p.gun == BALL:
		fire(sim, p)
		return
	if p.gun in [BOOMERANG, LID]:
		ReturnFire.release(sim, p, false)
		return
	var speed = values["Throw speed"] * (1.35 if p.boost > 0 else 1.0)
	var side = p.aim
	var lift = 95
	if sim.duel.on("Y throws"):
		side = Vector2(p.face, 0)
		lift = sim.duel.values["Throw lift"]
	var shot = projectile(
		sim, p, side * speed * sim.Tricks.return_speed(sim, p) + Vector2(0, -lift), 1.25
	)
	shot.thrown = true
	shot.ammo = p.ammo
	clear_action(p)
	p.gun = -1
	p.ammo = 0
	sim.emit("toss", shot.pos, p.id)


# Both distance weapons wait for release. Only Gravity auto-fires at full charge.
func wind_up(sim, p, keys, dt, predict):
	var distance = p.gun in [BALL, BOOMERANG]
	var held = keys & sim.FIRE or (distance and keys & sim.THROW and enabled("Throw"))
	if held and (distance or p.wind < 1):
		if p.wind == 0 and not predict and not distance:
			sim.emit("well", Gear.center(p), p.id)
		p.wind = minf(1, p.wind + dt / (Escapes.CHARGE_TIME if distance else Gear.WIND_TIME))
		if not distance and not predict:
			Gear.attract(sim, p, dt)
	elif p.wind > 0:
		fire(sim, p, predict)
		p.wind = 0.0


func fire(sim, p, predict = false):
	var g = p.gun
	if g == BOX:
		Parcel.launch(sim, p, predict)
		return
	if g < 0 or p.ammo <= 0 or p.cd > 0 or not available(g):
		return
	var origin = p.pos - muzzle(p)
	if g == MAGNET:
		return
	if g == GRAVITY:
		p.cd = DELAY[g]
		p.kick = 0.09
		if sim.party.glitch != 2 and not sim.lab:
			p.ammo -= 1
		if not predict:
			sim.party.stats[p.id][0] += 1
			if p.ammo == 0:
				sim.emit("empty", origin, p.id)
			Gear.release(sim, p)
		p.wind = 0.0
		return
	if g in [ROCKET, BALL]:
		Escapes.fire(sim, p, predict)
		p.cd = DELAY[g]
		p.kick = 0.09
		return
	if g in [BOOMERANG, LID]:
		ReturnFire.release(sim, p, predict)
		return
	if g in [TUNA, BUBBLE]:
		if not predict:
			Hazards.fire(sim, p, origin)
	elif g == HOOK:
		if not grapple(sim, p, origin, predict):
			p.cd = 0.14
			return
	elif g in [BLADE, BAT]:
		p.attack = g
		p.swing = BLADE_SECONDS if preview and g == BLADE else 0.14
		p.swing_dir = p.aim
		p.struck = 0
		if g == BLADE:
			if sim.duel.on("Short blade"):
				var lunge = sim.duel.values["Blade px"] * sim.duel.LUNGE / sim.duel.STEP
				launch(p, p.aim * lunge, sim.duel.STEP)
			else:
				launch(p, p.aim * values["Katana dash"], 0.085 if preview else 0.105)
		if not predict:
			sim.emit("slash" if g == BLADE else "swing", origin + p.aim * 36, p.id)
	elif not predict:
		var scale = sim.duel.shot_scale(g)
		var speed = sim.tune["Shot speed"] * [1.0, 0.84, 0.62, 0.92, 1.1, 1.12, 0, 0, 0.65][g] * scale
		var count = 7 if g == DOUBLE else 5 if g == 3 else 1
		var arc = 0.095 * values["Double %"] * 0.01 if g == DOUBLE else 0.115
		var volley = sim.shot_serial + 1
		for i in count:
			var vel = p.aim.rotated((i - (count - 1) * 0.5) * arc) * speed
			# Faster pellets keep their reach.
			var life = 0.28 / scale if count > 1 else 4.5 if g == RICO else 2.0
			if g in [2, STICKY]:
				vel.y -= 345
				life = (values["Sticky ms"] if g == STICKY else sim.tune["Fuse ms"]) * 0.001
			var shot = projectile(sim, p, vel, life)
			if count > 1:
				shot.volley = volley
		sim.events.append(["fire", origin + p.aim * 34, p.id, g])
		if g in [3, DOUBLE]:
			sim.events.append(["shell", origin, p.id, p.face])
	sim.movement.recoil(p, g)
	if not predict:
		sim.party.stats[p.id][0] += 1
	if sim.party.glitch != 2 and not sim.lab and not endless(sim, g):
		p.ammo -= 1
	p.cd = DELAY[g]
	p.kick = 0.09
	p.queue = 0.0
	sim.duel.climbs(p)
	if p.ammo == 0 and g == BOMB:
		p.gun = -1
	elif p.ammo == 0 and not predict:
		sim.emit("empty", origin, p.id)


func launch(p, v, seconds):
	p.dash = 0.0
	p.slide = 0.0
	p.v = v
	p.lock = seconds
	if v.y < 0:
		p.ground = false
		p.coyote = -1


func grapple(sim, p, origin, predict):
	var reach = values["Hook reach"]
	var anchor = null
	var item = null
	# Cast against a pickup or the top of a ledge, whichever comes first.
	for pick in sim.loot:
		if pick.wait > 0:
			continue
		var delta = pick.pos - origin
		var d = delta.dot(p.aim)
		if d > 76 and d < reach and abs(delta.cross(p.aim)) < 32:
			reach = d
			item = pick
			anchor = pick.pos
	for f in sim.machines.surfaces:
		if p.aim.y >= 0:
			break
		var d = (f[1] - origin.y) / p.aim.y
		var x = origin.x + d * p.aim.x
		if d > 24 and d < reach and x >= f[0] - 12 and x <= f[2] + 12:
			reach = d
			anchor = Vector2(x, f[1])
			item = null
	if p.aim.x != 0:
		var d = ((16 if p.aim.x < 0 else sim.bounds.x - 16) - origin.x) / p.aim.x
		if d > 16 and d < reach:
			anchor = origin + p.aim * d
			item = null
	if anchor == null:
		return false
	p.anchor = anchor
	if not predict:
		sim.emit("hook", anchor, p.id)
	if item:
		if not predict:
			# Pull the pickup to the cat, preserving the hook for the next shot.
			if item.fixed:
				transfer_sticky(sim, item, p)
				item.wait = sim.refill_delay(item)
				loose(sim, p.pos - Vector2(0, 16), item.gun, item.ammo)
			else:
				item.pos = p.pos - Vector2(0, 16)
				item.vy = 0
		p.hook = 0.12
		p.pulling = false
	else:
		p.hook = 0.65
		p.pulling = true
	return true


func reel(p, keys, sim, dt):
	if p.hook <= 0:
		return
	p.hook = maxf(0, p.hook - dt)
	if not p.pulling:
		return
	var delta = p.anchor - p.pos
	if not keys & sim.FIRE or keys & sim.DASH or delta.length() < 22 or not enabled("Grapple"):
		p.hook = 0.0
		return
	launch(p, delta.normalized() * values["Reel speed"], 0.035)


func in_arc(p, point, reach):
	var delta = point - (p.pos - Vector2(0, 22))
	return delta.length() <= reach and delta.dot(p.swing_dir) >= -8


func melee(sim, p):
	if p.swing <= 0 or not p.alive:
		return
	var blade = p.attack == BLADE
	var reach = (72 if preview else 92) if blade else 82
	if blade and sim.duel.on("Short blade"):
		reach = sim.duel.values["Blade px"] * (1 - sim.duel.LUNGE) + 2
	for q in sim.players:
		if sim.teams.protected_from(p.id, q.id) or q == p or not q.alive or p.struck & (1 << q.id):
			continue
		if not in_arc(p, q.pos - Vector2(0, 22), reach):
			continue
		p.struck |= 1 << q.id
		if q.bubble > 0:
			Hazards.pop(sim, q)
		elif blade:
			sim.kill(q, p.id, "melee")
		else:
			launch(q, Vector2(p.face, -0.26) * values["Bat launch"], 0.24)
			q.slam = 0.45
			q.hook = 0
			sim.emit("bonk", q.pos, p.id)
	for shot in sim.shots.duplicate():
		if (
			(shot.owner == p.id and shot.get("banks", 0) == 0)
			or not in_arc(p, shot.pos, 76 if blade and preview else 94)
		):
			continue
		if blade and (shot.gun in [2, STICKY] or shot.get("thrown", false)):
			continue
		shot.erase("field")
		shot.erase("reel")
		if shot.gun == BALL and not blade:
			if shot.get("deflector", -1) == p.id and shot.get("lock", 0.0) > 0:
				continue
			shot.deflector = p.id
			shot.lock = 0.15
			Escapes.aim_ball(sim, shot, p.swing_dir)
		elif blade:
			sim.shots.erase(shot)
		else:
			shot.returned = true
			shot.owner = p.id
			shot.v = p.swing_dir * maxf(shot.v.length(), 1100)
			shot.stuck = -1
			shot.erase("pickup")
			shot.banks = 0
			if shot.gun == TUNA and not shot.thrown:
				shot.erase("slapped")
				shot.pos.y -= 8
				shot.v.y -= 160
				shot.life = 2.5
			if shot.gun == BOOMERANG:
				ReturnFire.cast(sim, shot)
		sim.party.reward(sim, p, 30)
		sim.emit("bonk", shot.pos, p.id)


func advance_shot(sim, s, dt):
	s.last_pos = s.pos
	if s.has("field") and Gear.suspend(sim, s, dt):
		return false
	s.life -= dt
	if s.has("reel"):
		s.pos = s.pos.move_toward(s.reel, dt * 1450)
		if s.pos == s.reel:
			s.erase("reel")
			s.v = Vector2.ZERO
		elif s.life > 0:
			return false
	if s.gun == BOX:
		return Parcel.advance(sim, s, dt)
	if not s.get("thrown", false) and s.gun in [TUNA, BUBBLE]:
		return Hazards.step(sim, s, dt)
	if s.gun == BALL:
		s.lock = maxf(0, s.get("lock", 0.0) - dt)
		return Escapes.ball_step(sim, s, dt)
	if s.gun == ROCKET and not s.thrown:
		return Escapes.rocket_step(sim, s, dt)
	var gravity = sim.machines.gravity(sim, s.pos.x, s.pos.y)
	var thrown = s.get("thrown", false)
	var bomb = not thrown and s.gun in [2, STICKY]
	var blade = s.gun == BOOMERANG
	if thrown and not blade:
		s.v.y += 930 * dt * gravity
	elif s.gun == 1:
		s.v.y += 550 * dt * gravity
	elif bomb and s.stuck < 0:
		s.v.y += 1550 * dt * gravity
	var dest = ReturnFire.step(sim, s, dt) if blade else s.pos + s.v * dt
	var wall = dest.x < 0 or dest.x > sim.bounds.x
	var floor_y = (
		sim.land_y(s.pos, dest) if (thrown and not blade) or bomb or s.gun == RICO else 10000.0
	)
	if bomb:
		if s.stuck >= 0:
			if s.has("pickup"):
				dest = s.pickup.pos
			elif s.stuck < sim.players.size():
				var target = sim.players[s.stuck]
				if target.alive:
					dest = target.pos - Vector2(0, 30)
				else:
					s.stuck = SURFACE
		elif s.gun == STICKY:
			for q in sim.players:
				if sim.teams.protected_from(s.owner, q.id):
					continue
				if q.alive and q.id != s.owner and sim.hurtbox(q).grow(6).has_point(dest):
					s.stuck = q.id
					break
			if s.stuck < 0:
				for item in sim.loot:
					if item.wait <= 0 and dest.distance_to(item.pos) < 20:
						s.stuck = SURFACE
						s.pickup = item
						break
			if s.stuck < 0 and (floor_y < 10000 or wall):
				s.stuck = SURFACE
				dest.x = clampf(dest.x, 0, sim.bounds.x)
				dest.y = minf(dest.y, floor_y)
			if s.stuck >= 0:
				s.v = Vector2.ZERO
				sim.emit("stick", dest, s.owner)
		else:
			if floor_y < 10000:
				dest.y = floor_y
				s.v.y *= -0.46
				s.v.x *= 0.72
			if wall:
				s.v.x *= -1
				dest.x = clampf(dest.x, 0, sim.bounds.x)
		if s.life <= 0:
			sim.party.stats[s.owner][6] += 1
			sim.emit("boom", dest)
			sim.scenery.blast(sim, dest, s.owner)
			for q in sim.players:
				if (q.pos - Vector2(0, 22)).distance_to(dest) <= sim.tune["Blast radius"]:
					sim.kill(q, s.owner)
			return true
	else:
		if sim.scenery.strike(sim, s, dest):
			return true
		if not thrown and sim.party.cabinet(sim, dest, s.owner):
			return true
		if s.gun == RICO and not thrown and (wall or floor_y < 10000 or dest.y < 82):
			if s.banks >= values.Banks:
				return true
			s.banks += 1
			if wall:
				s.v.x *= -1
				dest.x = clampf(dest.x, 0, sim.bounds.x)
			if floor_y < 10000 or dest.y < 82:
				s.v.y *= -1
				dest.y = clampf(dest.y, 82, floor_y)
			sim.events.append(["bank", dest, s.owner, s.v.normalized()])
		var outbound = s.get("banks", 0) == 0 or (blade and s.v == Vector2.ZERO)
		for q in sim.players:
			if not q.alive or (q.id == s.owner and outbound) or s.get("rescued", 0) & (1 << q.id):
				continue
			if (
				thrown
				and enabled("Catch")
				and q.catch_time > 0
				and sim.hurtbox(q).grow(24).has_point(dest)
			):
				catch_weapon(sim, q, s)
				return true
			if q.bubble > 0 and Hazards.touches(q, s.pos, dest):
				Hazards.pop(sim, q)
				# One blast breaks one shell. Sibling pellets from that trigger
				# cannot kill the rescued player on the following simulation tick.
				if s.has("volley"):
					for pellet in sim.shots:
						if pellet.get("volley", -1) == s.volley:
							pellet.rescued = pellet.get("rescued", 0) | (1 << q.id)
				if thrown:
					loose(sim, dest, s.gun, s.ammo)
				return true
			# A teammate can catch a deliberate pass or have a bubble popped.
			# Otherwise the shot continues to the first vulnerable target.
			if sim.teams.protected_from(s.owner, q.id):
				continue
			if q.gun == LID and ReturnFire.blocked(sim, q, s, dest):
				return true
			if (
				q.slide > 0
				and not s.get("graze", false)
				and sim.hurtbox(q).grow(25).has_point(dest)
				and dest.y < q.pos.y - 18
			):
				s.graze = true
				sim.party.reward(sim, q, 25)
			# Sliding clears the boomerang's thin, flat trajectory.
			var body = sim.hurtbox(q).grow(5 if thrown and not blade else 0)
			# A fast bullet can pass a whole body between two ticks.
			if body.has_point(dest) or (sim.duel.active and sim.scenery.crosses(body, s.pos, dest)):
				if thrown and s.gun not in sim.duel.DEADLY and sim.duel.on("Disarm"):
					sim.duel.disarm(sim, s, q, dest)
					return true
				sim.kill(q, s.owner, "return" if s.get("returned", false) else "")
				if thrown:
					if s.gun in [BOOMERANG, LID]:
						dest.y = minf(dest.y, q.pos.y - 16)
					loose(sim, dest, s.gun, s.ammo)
				return true
		if thrown and (floor_y < 10000 or wall or s.life <= 0):
			dest.x = clampf(dest.x, 12, sim.bounds.x - 12)
			dest.y = minf(dest.y, floor_y - 16)
			loose(sim, dest, s.gun, s.ammo)
			sim.emit("bank", dest, s.owner)
			return true
	s.pos = dest
	return s.life <= 0 or dest.y > sim.bounds.y + 80 or dest.x < 0 or dest.x > sim.bounds.x
