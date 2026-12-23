extends RefCounted

const CATS = ["Byte", "Miso", "Vex", "Pip", "Ghost", "Tank", "Nori", "Pixel"]
enum Variant { CLASSIC, ARMS_RACE, CHAOS }
const VARIANTS = ["Classic", "Arms Race", "Chaos"]
var variant = Variant.CLASSIC
var fixed_rounds = false

const MODES = [
	"Classic", "Moon cats", "Infinite ammo", "Sword night", "One shot", "Hyperdrive", "Random kit"
]
const AWARDS = [
	"Trigger happy",
	"Parkour master",
	"Thief",
	"Return to sender",
	"Street samurai",
	"Cat choir",
	"Catastrophe",
	"Wrong button",
	"Pacifist"
]
var colors = [0, 1, 2, 3]
var bot_levels = [-1, -1, -1, -1]
var skins = [0, 1, 2, 3]
var rules = {
	"Overcharge": true, "Arena toys": true, "Ghost cats": true, "Ghost nudges": false, "Glitches": 0
}
var pool = range(1, MODES.size())
var glitch = 0
var stats = []
var toy_ready = true
var refill = 0.0


func start(count):
	stats = []
	for i in count:
		stats.append([0, 0, 0, 0, 0, 0, 0, 0, 0])


func next_round(sim):
	toy_ready = true
	refill = 0
	glitch = 0
	if sim.pick.active:
		glitch = sim.pick.take(sim)
		return
	if sim.teams.active or sim.potato.active or sim.lab or variant == Variant.ARMS_RACE:
		return
	var interval = 1 if variant == Variant.CHAOS else rules.Glitches
	if interval > 0 and sim.map != sim.TRAINING and sim.round_no % interval == 0:
		var candidates = pool.duplicate()
		if not sim.combat.enabled("Katana"):
			candidates.erase(3)
		if not candidates.is_empty():
			glitch = candidates[sim.rng.randi_range(0, candidates.size() - 1)]


func kit(sim, seat):
	if sim.dojo.active and (sim.scores.size() == 1 or sim.dojo.partner) and sim.starter < 0:
		return 0
	if sim.lab:
		return sim.combat.cycle(sim.lab_weapon)
	if not sim.teams.active and not sim.pick.active and variant == Variant.ARMS_RACE and sim.map != sim.TRAINING:
		var ladder = range(sim.combat.gun_count()).filter(
			func(gun): return sim.combat.available(gun)
		)
		return ladder[sim.scores[seat] % ladder.size()]
	match glitch:
		3:
			return sim.Combat.BLADE
		4:
			return 0
		6:
			return sim.combat.cycle(sim.rng.randi_range(0, sim.combat.gun_count() - 1))
	return sim.starter


func award(id):
	var best = -1
	var value = 0
	for i in 8:
		var n = stats[id][i]
		if n == 0:
			continue
		var top = true
		for row in stats:
			if row[i] > n:
				top = false
		if top and (best < 0 or i in [2, 3, 4, 6, 7]):
			best = i
			value = n
	if best < 0:
		if stats[id][0] == 0:
			return "Pacifist"
		return "%d attacks" % stats[id][0]
	return AWARDS[best] + " " + str(value)


func reward(sim, p, amount):
	if sim.potato.active or not rules.Overcharge or p.boost > 0 or not p.alive:
		return
	p.charge += amount
	if p.charge >= 100:
		p.charge = 0
		p.boost = 3.0
		sim.emit("charge", p.pos, p.id)


func before(sim, p, keys, press, dt, prediction):
	p.voice = maxf(0, p.voice - dt)
	p.boost = maxf(0, p.boost - dt)
	p.warp = maxf(0, p.warp - dt)
	if not rules.Overcharge:
		p.charge = 0
		p.boost = 0.0
	if prediction:
		return
	var free = sim.duel.on("Free meow")
	if press & sim.MEOW and (free or p.voice <= 0) and (p.alive or rules["Ghost cats"]):
		# Each quick press cuts the last meow off and sings a little higher.
		p.purr = mini(p.purr + 1, sim.duel.MEOW_TOP) if free and p.voice > 0 else 0
		p.voice = 0.6
		stats[p.id][5] += 1
		if free:
			sim.events.append(["meow", p.pos, p.id, 1.0 + p.purr * sim.duel.values["Meow up %"] * 0.01])
		else:
			sim.emit("meow", p.pos, p.id)
	if p.alive or sim.practice or not rules["Ghost cats"]:
		return
	if press & sim.GRAB:
		p.watch = -1 if p.watch >= 0 else 0
	if p.watch >= 0:
		if press & sim.JUMP:
			p.watch = (p.watch + 1) % sim.players.size()
		for i in sim.players.size():
			var other = sim.players[p.watch]
			if other.alive:
				p.pos = other.pos + Vector2(0, -95)
				return
			p.watch = (p.watch + 1) % sim.players.size()
	var dir = Vector2(
		int(bool(keys & sim.RIGHT)) - int(bool(keys & sim.LEFT)),
		int(bool(keys & sim.DOWN)) - int(bool(keys & (sim.UP | sim.JUMP)))
	)
	p.pos = (p.pos + dir.normalized() * dt * 520).clamp(
		Vector2(24, 120), sim.bounds - Vector2(24, 74)
	)
	if press & sim.FIRE:
		sim.emit("heart", p.pos, p.id)
		if not sim.potato.active and rules["Ghost nudges"]:
			for item in sim.loot:
				if not item.fixed and item.pos.distance_to(p.pos) < 72:
					item.vy = -250
					item.pos.x = clampf(item.pos.x + dir.x * 36, 12, sim.bounds.x - 12)


# Mechanics sit on existing ledges and never move the spawn points.
func toys(sim):
	if not rules["Arena toys"] or (sim.map == 2 and (sim.potato.active or glitch in [3, 4])):
		return []
	match sim.map:
		0:
			return [Vector2(640, 622)]
		1:
			return [Vector2(72, 622), Vector2(1208, 622)]
		2:
			return [Vector2(640, 620)]
	return []


func interact(sim, p, prediction):
	if p.warp > 0 or not p.ground:
		return
	var spots = toys(sim)
	for i in spots.size():
		if p.pos.distance_to(spots[i]) > 29:
			continue
		if sim.map == 0:
			p.v.y = -1350
			p.ground = false
			p.launch_time = 0.32
		elif sim.map == 1:
			p.pos = spots[1 - i]
			p.last_pos = p.pos
			p.v.x = 650 if i else -650
		else:
			return
		p.warp = 0.45
		if not prediction:
			sim.emit("warp", p.pos, p.id)
		return


func cabinet(sim, point, owner):
	if (
		not toy_ready
		or glitch in [3, 4]
		or sim.map != 2
		or not rules["Arena toys"]
		or not Rect2(605, 555, 70, 65).has_point(point)
	):
		return false
	toy_ready = false
	refill = 10.0
	var g = sim.dispenser(sim.rng.randi_range(0, 3))
	sim.combat.loose(sim, Vector2(640, 560), g, sim.LOAD[g])
	sim.loot.back().vy = -390
	sim.emit("warp", point, owner)
	return true
