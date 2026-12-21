extends RefCounted

const LEFT = 1
const RIGHT = 2
const UP = 4
const DOWN = 8
const JUMP = 16
const GRAB = 32
const FIRE = 64
const DASH = 128
const THROW = 256
const MEOW = 512
var teams = preload("res://code/party_night/teams.gd").new()
var pick = preload("res://code/party_night/losers_pick.gd").new()
var potato = preload("res://code/party_night/hot_potato.gd").new()
var party = preload("res://code/gameplay/party.gd").new()
const Combat = preload("res://code/gameplay/combat.gd")
const Tricks = preload("res://code/gameplay/tricks.gd")
var combat = Combat.new()
var slow = 0.0
var movement = preload("res://code/gameplay/movement.gd").new()

const Arenas = preload("res://assets/maps/arenas.gd")
const NAMES = Arenas.NAMES
const MEDIUM = Arenas.MEDIUM
const LARGE = Arenas.LARGE
const MAPS = Arenas.MAPS
const TRAINING = Arenas.TRAINING

var dojo = preload("res://code/gameplay/claw_lab.gd").new()
var bounds: Vector2:
	get:
		return dojo.Plans.SIZE * 4 if dojo.active else Arenas.SIZES[map]

const GUNS = Combat.NAMES
const LOAD = Combat.AMMO
const DELAY = Combat.DELAY
const DEFAULT_TUNE = {
	"Speed": 470,
	"Jump": 940,
	"Gravity": 2350,
	"Run accel": 3000,
	"Coyote ms": 85,
	"Buffer ms": 110,
	"Shot speed": 1100,
	"Blast radius": 122,
	"Fuse ms": 1050,
	"Wins": 5
}
var tune = DEFAULT_TUNE.duplicate()
var rng = RandomNumberGenerator.new()
var players = []
var loot = []
var stations = {}
var fixed_count = 0
var shots = []
var shot_serial = 0
var events = []
var scores = []
var map = -1
var floors = []
var round_no = 0
var winner = -1
var done = false
var elapsed = 0.0
var starter = -1
var bag = []
var rotation = []
var practice = false
var lab = false
var lab_weapon = 0
var machines = preload("res://code/gameplay/mechanisms.gd").new()
var scenery = preload("res://code/gameplay/scenery.gd").new()


func start(count, seed_value, first = -1, stages = []):
	rotation = stages.duplicate()
	rng.seed = seed_value
	pick.clear()
	party.start(count)
	scores.resize(count)
	scores.fill(0)
	round_no = 0
	bag.clear()
	next(first)
	if first >= 0:
		bag = range(TRAINING)
		bag.erase(first)


# The last round winner and the match champion can be different players.
func champion():
	if scores.is_empty() or practice:
		return -1
	if teams.active:
		return teams.champion(self)
	var best = scores.max()
	if (round_no if party.fixed_rounds else best) < tune.Wins or scores.count(best) != 1:
		return -1
	return scores.find(best)


func goal_label():
	if not party.fixed_rounds:
		return "FIRST TO %d" % tune.Wins
	return "%d ROUND%s" % [tune.Wins, "" if tune.Wins == 1 else "S"]


func next(chosen = -1):
	# A restart reuses the same round number. Only completed rounds advance the list.
	if chosen < 0 and not rotation.is_empty():
		chosen = rotation[round_no % rotation.size()]
	if chosen < 0:
		if bag.is_empty():
			bag = range(TRAINING)
		var pool = bag.duplicate()
		pool.erase(map)
		if pool.is_empty():
			pool = bag
		chosen = pool[rng.randi_range(0, pool.size() - 1)]
		bag.erase(chosen)
	else:
		bag.clear()
	map = chosen
	slow = 0.0
	if not potato.active and not combat.available(starter):
		starter = -1
	dojo.reset(map == TRAINING)
	machines.reset(self)
	scenery.reset(self)
	round_no += 1
	party.next_round(self)
	winner = -1
	done = false
	elapsed = 0.0
	events.clear()
	players.clear()
	shots.clear()
	loot.clear()
	stations.clear()
	for i in scores.size():
		var f = floors[i]
		var pos = Vector2((f[0] + f[2]) * 0.5, f[1])
		var kit = -1 if potato.active else party.kit(self, i)
		var p = {
			id = i,
			home = pos,
			pos = pos,
			last_pos = pos,
			stride = 0.0,
			land = 0.0,
			land_pos = pos,
			v = Vector2.ZERO,
			face = 1 if pos.x < bounds.x * 0.5 else -1,
			alive = true,
			ground = true,
			coyote = 0.0,
			buffer = 0.0,
			drop = 0.0,
			cd = 0.0,
			gun = kit,
			ammo = 1 if party.glitch == 4 else LOAD[kit] if kit >= 0 else 0,
			charge = 0,
			wind = 0.0,
			magnet_target = -1,
			perfect = false,
			stun = 0.0,
			stomp_guard = 0.0,
			flop = 0.0,
			rise = 0.0,
			bubble = 0.0,
			wiggles = 0,
			boost = 0.0,
			warp = 0.0,
			submerged = 0.0,
			voice = 0.0,
			watch = -1,
			launch_time = 0.0,
			prev = 0,
			aim = Vector2.RIGHT,
			respawn = 0.0,
			kick = 0.0,
			dash = 0.0,
			dash_start = pos,
			spent = false,
			slide = 0.0,
			lock = 0.0,
			cling = 0.0,
			clinging = false,
			diving = false,
			guard = 0.0,
			catch_time = 0.0,
			slam = 0.0,
			swing = 0.0,
			attack = -1,
			swing_dir = Vector2.RIGHT,
			struck = 0,
			hook = 0.0,
			pulling = false,
			anchor = pos
		}
		p.aim.x = p.face
		players.append(p)
	potato.reset(self)
	if potato.active:
		fixed_count = 0
		return
	if dojo.active:
		if dojo.partner:
			dojo.setup_partner(self)
		dojo.stock(self)
		return
	for i in MAPS[map].size():
		if map != TRAINING and i >= 4 and i not in Arenas.EXTRA[map]:
			continue
		var f = floors[i]
		var x = (f[0] + f[2]) * 0.5
		if i < 4:
			x += 60 if x < bounds.x * 0.5 else -60
		# Keep the spring, vending machine and shrine plaque clear.
		elif (map == 0 and i == 6) or (map == 2 and i == 7):
			x -= 92
		elif map == Arenas.SHRINE and i == 7:
			x += 112
		var gold = map != TRAINING and i == Arenas.EXTRA[map][0] and party.glitch != 3
		var seed_index = round_no - 1 + [0, 0, 1, 1, 4, 5, 6, 7, 8, 9, 3, 2][i % 12]
		var g = prize() if gold else dispenser(seed_index)
		if combat.preview and map == TRAINING and i < 4 and party.glitch != 3:
			var lab_gun = [Combat.TUNA, Combat.BUBBLE, Combat.MAGNET, Combat.ROCKET][i]
			if combat.available(lab_gun):
				g = lab_gun
		elif boxes_enabled() and (gold or (map == Arenas.FREIGHT and i == 5)):
			g = Combat.BOX
		elif gold and combat.preview:
			g = featured(g)
		var item = {
			pos = Vector2(x, f[1] - 16),
			gun = g,
			ammo = 1 if g == Combat.BOX else LOAD[g],
			# Give the opening race to the boxes. Backup guns arrive after four seconds.
			wait = 4.0 if map == Arenas.FREIGHT and i < 4 and boxes_enabled() else 0.0,
			fixed = true,
			ledge = i,
			gold = gold
		}
		loot.append(item)
		stations[i] = item

	if map == TRAINING:
		var rack = [[120, 2], [320, 8], [900, 9], [1160, 3]]
		if combat.preview:
			rack.append_array(
				[
					[220, 0],
					[1060, 1],
					[425, Combat.BALL],
					[795, Combat.GRAVITY],
					[530, Combat.BOOMERANG],
					[690, Combat.LID]
				]
			)
		for pair in rack:
			var g = combat.cycle(pair[1])
			loot.append(
				{pos = Vector2(pair[0], 616), gun = g, ammo = LOAD[g], wait = 0.0, fixed = true}
			)
	fixed_count = loot.size()
	if party.glitch == 4:
		loot.clear()
		stations.clear()
		fixed_count = 0


# Only the first crown can feature a new weapon. Opening pairs and
# regular refills keep their local pool. Box stages use the parcel table.
const SPOTLIGHT = [
	Combat.LID, Combat.BALL, Combat.TUNA, -1, Combat.ROCKET,
	-1, Combat.BALL, Combat.GRAVITY, Combat.ROCKET, Combat.GRAVITY,
	Combat.LID, Combat.BUBBLE, Combat.MAGNET, Combat.BOOMERANG, Combat.TUNA,
	Combat.BUBBLE, Combat.MAGNET, Combat.BOOMERANG, Combat.ROCKET, Combat.GRAVITY, -1
]


func featured(fallback):
	var gun = SPOTLIGHT[map]
	if gun < 0 or not combat.available(gun):
		return fallback
	if gun == Combat.ROCKET:
		return gun if round_no % 3 == 0 else fallback
	if gun == Combat.GRAVITY:
		return gun if round_no % 3 == 2 else fallback
	return fallback if round_no % 3 == 2 else gun


func boxes_enabled():
	return (
		party.rules["Arena toys"] and party.glitch not in [3, 4]
		and (map == Arenas.FREIGHT or (combat.preview and map in [3, Arenas.MEDIUM]))
	)


func refill(item):
	if dojo.active:
		item.gun = combat.cycle(item.gun)
		item.ammo = LOAD[item.gun]
		return
	var gun = prize() if item.get("gold", false) else dispenser(0, item.gun)
	if item.gun == Combat.BOX and map == Arenas.FREIGHT and boxes_enabled():
		gun = Combat.BOX
	item.gun = gun
	item.ammo = 1 if gun == Combat.BOX else LOAD[gun]


func prize():
	var pool = Arenas.PRIZES[map]
	for n in pool.size():
		var gun = pool[(round_no - 1 + n) % pool.size()]
		if combat.available(gun):
			return gun
	return dispenser(0)


func refill_delay(item):
	if dojo.active:
		return 1.5
	if map == TRAINING:
		return 4.0
	if item.gun == Combat.BOX:
		return 15.0
	return Arenas.GOLD_REFILL if item.get("gold", false) else Arenas.REFILL


func dispenser(index, previous = -1):
	if party.glitch == 3 and combat.available(Combat.BLADE):
		return Combat.BLADE
	if map == TRAINING:
		return combat.cycle(previous + 1 if previous >= 0 else index)
	var pool = Arenas.POOLS.get(map, [0, 1, 2, 7])
	if previous >= 0:
		index = pool.find(previous) + 1
	for n in pool.size():
		var gun = pool[(index + n) % pool.size()]
		if combat.available(gun):
			return gun
	return 0


func cycle_starter(direction):
	starter = posmod(starter + 1 + direction, GUNS.size() + 1) - 1
	while not combat.available(starter):
		starter = posmod(starter + 1 + direction, GUNS.size() + 1) - 1


func toggle_combat(feature):
	combat.toggle(feature)
	if combat.enabled(feature):
		return
	if not combat.available(starter):
		starter = -1
	if feature in GUNS.slice(Combat.BOOMERANG):
		shots = shots.filter(func(shot): return shot.gun != GUNS.find(feature))
	for item in loot:
		if item.gun != Combat.BOX and not combat.available(item.gun):
			refill(item)
	for p in players:
		if feature == "Bubble":
			p.bubble = 0.0
			p.wiggles = 0
		if p.gun != Combat.BOX and not combat.available(p.gun):
			combat.clear_action(p)
			p.gun = -1
			p.ammo = 0


func emit(kind, pos, id = -1):
	events.append([kind, pos, id])


func kill(p, source = -1, kind = ""):
	if not p.alive or teams.protected_from(source, p.id):
		return
	if source == p.id:
		party.stats[p.id][7] += 1
	elif source >= 0:
		if kind == "melee":
			party.stats[source][4] += 1
		if kind == "return":
			party.stats[source][3] += 1
	pick.eliminated(p.id)
	p.alive = false
	combat.clear_action(p)
	p.stun = 0.0
	p.stomp_guard = 0.0
	p.flop = 0.0
	p.rise = 0.0
	p.bubble = 0.0
	p.wiggles = 0
	for shot in shots:
		if shot.gun == Combat.BALL and shot.owner == p.id:
			shot.cancelled = true
	p.boost = 0.0
	p.charge = 0
	p.respawn = 0.0 if map == TRAINING else 0.35 if lab else 0.75
	emit("ko", p.pos - Vector2(0, 22), p.id)


func land_y(a, b):
	var y = 10000.0
	if b.y >= a.y:
		for f in machines.surfaces:
			if a.y <= f[1] and b.y >= f[1] and b.x >= f[0] - 6 and b.x <= f[2] + 6:
				y = min(y, f[1])
	return y


func move_player(p, keys, dt, prediction = false):
	p.last_pos = p.pos
	for field in ["guard", "catch_time", "slam", "swing"]:
		p[field] = maxf(0, p[field] - dt)
	p.land = maxf(0, p.land - dt)
	var press = keys & ~p.prev
	p.prev = keys
	var flop = not potato.active and combat.preview and Tricks.starts_flop(self, p, keys, press)
	party.before(self, p, keys, press & ~MEOW if flop else press, dt, prediction)
	p.launch_time = maxf(0, p.launch_time - dt)
	if not p.alive:
		p.respawn -= dt
		if practice and p.respawn <= 0:
			p.alive = true
			p.submerged = 0.0
			combat.clear_action(p)
			p.guard = 0.0
			p.slam = 0.0
			p.ground = true
			p.spent = false
			p.clinging = false
			p.diving = false
			for k in [
				"land", "dash", "slide", "lock", "cling", "drop", "buffer", "coyote", "cd", "kick"
			]:
				p[k] = 0.0
			p.buffer = -1.0
			p.pos = p.home
			p.last_pos = p.home
			p.v = Vector2.ZERO
			p.gun = party.kit(self, p.id)
			p.ammo = 1 if party.glitch == 4 else LOAD[p.gun] if p.gun >= 0 else 0
		return
	if p.bubble > 0:
		Combat.Hazards.float_cat(self, p, press, dt, prediction)
		# Floating replaces movement, but a bubble cannot shield a cat from
		# drowning or a lethal jet or lava bomb.
		if map in [Arenas.FLOOD, Arenas.CONCERT, Arenas.ERUPTION]:
			machines.interact(self, p, prediction, dt)
		return
	machines.carry(self, p)
	var restrained = not potato.active and combat.preview and Tricks.restrict(self, p, keys, press, flop, dt, prediction)
	if restrained:
		keys = 0
		press = 0
	var dx = int(bool(keys & RIGHT)) - int(bool(keys & LEFT))
	if dx:
		p.face = dx
	# Releasing aim and the trigger together commits the direction last shown.
	var winding = keys & FIRE or (p.gun in [Combat.BALL, Combat.BOOMERANG] and keys & THROW)
	if p.wind <= 0 or winding:
		p.aim = Vector2(dx, -1).normalized() if keys & UP else Vector2(p.face, 0)
	if p.gun == Combat.ROCKET and keys & DOWN and keys & FIRE:
		p.aim = Vector2(dx, 1).normalized()
		keys &= ~DOWN
		press &= ~DOWN
	p.cd -= dt * (1.35 if p.boost > 0 else 1.0)
	p.kick = max(0, p.kick - dt)
	combat.reel(p, keys, self, dt)
	var airborne = not p.ground
	var dash_ready = not p.spent
	movement.advance(self, p, keys, press, dx, dt)
	party.interact(self, p, prediction)
	machines.interact(self, p, prediction, dt)
	if not p.alive:
		return
	if not prediction:
		if dash_ready and p.spent:
			party.reward(self, p, 12)
		if (
			airborne
			and press & JUMP
			and p.v.y < 0
			and (p.last_pos.x == 16 or p.last_pos.x == bounds.x - 16)
		):
			party.stats[p.id][1] += 1
			party.reward(self, p, 35)
	if (
		not prediction
		and (
			p.pos.y > bounds.y + 35
			or (map == Arenas.TRAIN and p.pos.y >= Arenas.Train.RAIL)
			or (p.slam > 0 and movement.wall_side(p, bounds.x) != 0)
		)
	):
		kill(p)
		return
	if potato.active or restrained:
		return
	if (
		p.gun in [Combat.BALL, Combat.BOOMERANG, Combat.GRAVITY]
		and p.ammo > 0
		and p.cd <= 0
		and not press & GRAB
		and (p.gun != Combat.GRAVITY or not press & THROW)
	):
		combat.wind_up(self, p, keys, dt, prediction)
	elif press & THROW:
		if not prediction:
			combat.toss(self, p)
	elif press & GRAB:
		if not prediction:
			combat.grab(self, p)
	elif keys & FIRE and p.hook <= 0:
		if p.gun >= 0 and p.ammo == 0:
			if press & FIRE and p.cd <= 0 and not prediction:
				emit("dry", p.pos, p.id)
		else:
			combat.fire(self, p, prediction)


func hurtbox(p):
	var height = 18 if p.slide > 0 or p.get("flop", 0) > 0 else 44
	return Rect2(p.pos - Vector2(17, height), Vector2(34, height))


func projectile(s, dt):
	return combat.advance_shot(self, s, dt)


# Keep the verdict fixed while the host advances the last few frames.
func finish_frame(dt):
	if slow <= 0:
		return
	slow = maxf(0, slow - dt)
	var step = dt * combat.values["Time %"] * 0.01
	for p in players:
		if p.alive:
			move_player(p, 0, step, true)
	for shot in shots:
		shot.last_pos = shot.pos
		shot.pos += shot.v * step
	events.clear()


func tick(inputs, dt):
	events.clear()
	if done:
		return
	if party.glitch == 5:
		dt *= 1.3
	elapsed += dt
	machines.advance(self, dt)
	advance_loot(dt)
	for p in players:
		var keys = dojo.partner_input(self, dt) if dojo.partner and p.id == 1 else inputs[p.id]
		move_player(p, keys, dt)
	if potato.active:
		for p in players:
			if p.dash > 0:
				scenery.sweep(self, p)
		potato.advance(self)
		resolve_round()
		return
	if combat.preview:
		Tricks.contacts(self)
		for p in players:
			if p.gun == Combat.MAGNET:
				Combat.Gear.magnet(self, p, dt)
	for p in players:
		combat.melee(self, p)
		if p.dash > 0 or p.swing > 0:
			scenery.sweep(self, p)
	for i in range(shots.size() - 1, -1, -1):
		if projectile(shots[i], dt):
			shots.remove_at(i)
	if not practice:
		resolve_round()


func advance_loot(dt):
	party.refill -= dt
	if party.refill <= 0:
		party.toy_ready = true
	for i in range(loot.size() - 1, -1, -1):
		var item = loot[i]
		if not item.fixed:
			item.vy += tune.Gravity * dt
			var feet = item.pos + Vector2(0, 16)
			var dest = feet + Vector2(0, item.vy * dt)
			var ground_y = land_y(feet, dest)
			if ground_y < 10000:
				dest.y = ground_y
				item.vy = 0.0
			item.pos = dest - Vector2(0, 16)
			if dest.y > bounds.y + 35:
				loot.remove_at(i)
		if item.wait > 0:
			item.wait -= dt
			if item.wait <= 0:
				refill(item)


func resolve_round():
	if teams.active:
		teams.resolve(self)
		return
	# Two survivors are enough to continue. None means a draw.
	var survivor = -1
	for p in players:
		if p.alive:
			if survivor >= 0:
				if pick.out_of_shots(self):
					done = true
				return
			survivor = p.id
	done = true
	if combat.enabled("Slow"):
		slow = combat.values["Slow ms"] * 0.001
	if survivor >= 0:
		winner = survivor
		scores[winner] += 1
