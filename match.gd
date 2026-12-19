extends RefCounted

const LEFT = 1
const RIGHT = 2
const UP = 4
const DOWN = 8
const JUMP = 16
const GRAB = 32
const FIRE = 64
const NAMES = [
	"Sunset Relay",
	"Split Summit",
	"High Voltage",
	"Switchyard",
	"Twin Peaks",
	"Sky Market",
	"Neon Canyon"
]
const MEDIUM = 5
const LARGE = 6
# Simulation coordinates have four units per sprite pixel.
const SIZES = [
	Vector2(1280, 720),
	Vector2(1280, 720),
	Vector2(1280, 720),
	Vector2(1280, 720),
	Vector2(1280, 720),
	Vector2(1920, 1080),
	Vector2(2560, 1440)
]
var bounds: Vector2:
	get:
		return SIZES[map]
# One-way ledges [left, height, right]. The first four also host fighters.
const MAPS = [
	[
		[60, 506, 320],
		[960, 506, 1220],
		[288, 366, 492],
		[788, 366, 992],
		[515, 487, 765],
		[532, 242, 748],
		[0, 622, 1280]
	],
	[
		[24, 425, 256],
		[1024, 425, 1256],
		[340, 536, 536],
		[744, 536, 940],
		[200, 282, 448],
		[832, 282, 1080],
		[520, 397, 760],
		[0, 622, 584],
		[696, 622, 1280]
	],
	[
		[86, 552, 370],
		[910, 552, 1194],
		[80, 276, 352],
		[928, 276, 1200],
		[302, 415, 538],
		[742, 415, 978],
		[512, 286, 768],
		[392, 620, 888]
	],
	[
		[0, 480, 236],
		[1044, 480, 1280],
		[356, 310, 568],
		[712, 310, 924],
		[280, 580, 518],
		[762, 580, 1000],
		[520, 448, 760],
		[0, 210, 208],
		[1072, 210, 1280],
		[0, 620, 228],
		[1052, 620, 1280]
	],
	[
		[32, 544, 250],
		[1030, 544, 1248],
		[312, 272, 524],
		[756, 272, 968],
		[150, 406, 390],
		[890, 406, 1130],
		[512, 444, 768],
		[250, 620, 1030]
	],
	# Sky Market: alternating stalls above a continuous lower street.
	[
		[96, 768, 400],
		[1520, 768, 1824],
		[452, 476, 728],
		[1192, 476, 1468],
		[0, 464, 288],
		[1632, 464, 1920],
		[268, 616, 544],
		[1376, 616, 1652],
		[784, 624, 1136],
		[596, 784, 844],
		[1076, 784, 1324],
		[812, 328, 1108],
		[0, 928, 1920]
	],
	# Neon Canyon: two climbable towers, a central crossing and a split base.
	[
		[232, 940, 560],
		[2000, 940, 2328],
		[640, 628, 920],
		[1640, 628, 1920],
		[0, 1088, 328],
		[2232, 1088, 2560],
		[560, 1088, 940],
		[1620, 1088, 2000],
		[0, 1240, 1136],
		[1424, 1240, 2560],
		[1064, 1072, 1496],
		[840, 920, 1136],
		[1424, 920, 1720],
		[1132, 772, 1428],
		[452, 784, 756],
		[1804, 784, 2108],
		[0, 784, 232],
		[2328, 784, 2560],
		[188, 632, 476],
		[2084, 632, 2372],
		[364, 480, 688],
		[1872, 480, 2196],
		[948, 488, 1228],
		[1332, 488, 1612],
		[1172, 628, 1388]
	]
]
const GUNS = ["Blaster", "Bow", "Bomb", "Scatter"]
const LOAD = [9, 6, 3, 4]
const DELAY = [0.16, 0.29, 0.52, 0.48]
var tune = {
	"Speed": 470,
	"Jump": 940,
	"Gravity": 2350,
	"Air accel": 3900,
	"Coyote ms": 85,
	"Buffer ms": 110,
	"Shot speed": 1100,
	"Blast radius": 122,
	"Fuse ms": 1050,
	"Wins": 5
}
var rng = RandomNumberGenerator.new()
var players = []
var loot = []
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
var practice = false


func start(count, seed_value):
	rng.seed = seed_value
	scores.resize(count)
	scores.fill(0)
	round_no = 0
	bag.clear()
	next()


func next(chosen = -1):
	if chosen < 0:
		if bag.is_empty():
			bag = range(MAPS.size())
		var pool = bag.duplicate()
		pool.erase(map)
		if pool.is_empty():
			pool = bag
		chosen = pool[rng.randi_range(0, pool.size() - 1)]
		bag.erase(chosen)
	else:
		bag.clear()
	map = chosen
	floors = MAPS[map]
	round_no += 1
	winner = -1
	done = false
	elapsed = 0.0
	events.clear()
	players.clear()
	shots.clear()
	loot.clear()
	for i in scores.size():
		var f = floors[i]
		var pos = Vector2((f[0] + f[2]) * 0.5, f[1])
		var p = {
			id = i,
			home = pos,
			pos = pos,
			last_pos = pos,
			stride = 0.0,
			land = 0.0,
			v = Vector2.ZERO,
			face = 1 if pos.x < bounds.x * 0.5 else -1,
			alive = true,
			ground = true,
			coyote = 0.0,
			buffer = 0.0,
			drop = 0.0,
			cd = 0.0,
			gun = starter,
			ammo = LOAD[starter] if starter >= 0 else 0,
			prev = 0,
			aim = Vector2.RIGHT,
			respawn = 0.0,
			kick = 0.0
		}
		p.aim.x = p.face
		players.append(p)
	for i in floors.size():
		var f = floors[i]
		var x = (f[0] + f[2]) * 0.5
		if i < 4:
			x += 60 if x < bounds.x * 0.5 else -60
		var g = (round_no - 1 + [0, 0, 1, 1, 2, 3, 1, 2, 3, 0, 0][i % 11]) % 4
		loot.append(
			{pos = Vector2(x, f[1] - 16), gun = g, ammo = LOAD[g], wait = 0.0, fixed = true}
		)


func emit(kind, pos, id = -1):
	events.append([kind, pos, id])


func kill(p):
	if not p.alive:
		return
	p.alive = false
	p.respawn = 0.75
	emit("ko", p.pos - Vector2(0, 22), p.id)


func land_y(a, b):
	var y = 10000.0
	if b.y >= a.y:
		for f in floors:
			if a.y <= f[1] and b.y >= f[1] and b.x >= f[0] - 6 and b.x <= f[2] + 6:
				y = min(y, f[1])
	return y


func grab(p):
	var nearest = null
	var dist = 79.0
	for item in loot:
		if item.wait > 0:
			continue
		var d = item.pos.distance_to(p.pos - Vector2(0, 18))
		if d < dist:
			nearest = item
			dist = d
	if p.gun >= 0 and p.ammo > 0:
		loot.append(
			{
				pos = p.pos - Vector2(0, 16),
				gun = p.gun,
				ammo = p.ammo,
				wait = 0.0,
				fixed = false,
				vy = 0.0
			}
		)
	p.gun = -1
	p.ammo = 0
	if nearest:
		p.gun = nearest.gun
		p.ammo = nearest.ammo
		if nearest.fixed:
			nearest.wait = 4.0
		else:
			loot.erase(nearest)
	emit("grab", p.pos, p.id)


func fire(p):
	var g = p.gun
	var start_pos = p.pos - Vector2(0, 22)
	var speed = tune["Shot speed"] * [1.0, 0.84, 0.62, 0.92][g]
	for i in 5 if g == 3 else 1:
		var vel = p.aim.rotated((i - 2) * 0.115 if g == 3 else 0.0) * speed
		if g == 2:
			vel.y -= 345
		shot_serial += 1
		shots.append(
			{
				uid = shot_serial,
				pos = start_pos,
				last_pos = start_pos,
				v = vel,
				gun = g,
				owner = p.id,
				life = tune["Fuse ms"] * 0.001 if g == 2 else (0.32 if g == 3 else 2.0)
			}
		)
	p.ammo -= 1
	p.cd = DELAY[g]
	p.kick = 0.09
	emit("fire", start_pos + p.aim * 34, p.id)
	if p.ammo == 0:
		p.gun = -1


func move_player(p, keys, dt, prediction = false):
	p.last_pos = p.pos
	p.land = maxf(0, p.land - dt)
	var press = keys & ~p.prev
	p.prev = keys
	if not p.alive:
		p.respawn -= dt
		if practice and p.respawn <= 0:
			p.alive = true
			p.pos = p.home
			p.last_pos = p.home
			p.v = Vector2.ZERO
			p.gun = starter
			p.ammo = LOAD[starter] if starter >= 0 else 0
		return
	var dx = int(bool(keys & RIGHT)) - int(bool(keys & LEFT))
	if dx:
		p.face = dx
	p.aim = Vector2(dx, -1).normalized() if keys & UP else Vector2(p.face, 0)
	p.cd -= dt
	p.kick = max(0, p.kick - dt)
	p.drop -= dt
	p.buffer -= dt
	p.coyote = tune["Coyote ms"] * 0.001 if p.ground else p.coyote - dt
	if press & JUMP:
		if keys & DOWN and p.ground:
			p.drop = 0.11
			p.coyote = -1
			p.buffer = -1
		else:
			p.buffer = tune["Buffer ms"] * 0.001
	if p.buffer >= 0 and p.coyote >= 0:
		p.v.y = -tune.Jump
		p.coyote = -1
		p.buffer = -1
		emit("jump", p.pos, p.id)
	if not keys & JUMP and p.v.y < -340:
		p.v.y = -340
	p.v.x = move_toward(p.v.x, dx * tune.Speed, dt * (8200 if p.ground else tune["Air accel"]))
	p.v.y = min(p.v.y + dt * tune.Gravity, 1250)
	var dest = p.pos + p.v * dt
	dest.x = clampf(dest.x, 16, bounds.x - 16)
	var ceiling = 122 * bounds.y / 720
	if dest.y < ceiling:
		dest.y = ceiling
		p.v.y = maxf(0, p.v.y)
	var y = land_y(p.pos, dest) if p.drop <= 0 else 10000
	p.ground = y < 10000
	if p.ground:
		if p.v.y > 420:
			p.land = 0.067
		p.stride += abs(dest.x - p.pos.x) / 15.0
		dest.y = y
		p.v.y = 0
	p.pos = dest
	if prediction:
		return
	if dest.y > bounds.y + 35:
		kill(p)
		return
	if press & GRAB:
		grab(p)
	if keys & FIRE and p.gun >= 0 and p.cd <= 0:
		fire(p)


func projectile(s, dt):
	s.last_pos = s.pos
	s.life -= dt
	if s.gun == 2 or s.gun == 1:
		s.v.y += (1550 if s.gun == 2 else 550) * dt
	var dest = s.pos + s.v * dt
	if s.gun == 2:
		var y = land_y(s.pos, dest)
		if y < 10000:
			dest.y = y
			s.v.y *= -0.46
			s.v.x *= 0.72
		if dest.x < 0 or dest.x > bounds.x:
			s.v.x *= -1
			dest.x = clampf(dest.x, 0, bounds.x)
		if s.life <= 0:
			emit("boom", dest)
			for p in players:
				if (p.pos - Vector2(0, 22)).distance_to(dest) <= tune["Blast radius"]:
					kill(p)
			return true
	else:
		for p in players:
			if (
				p.alive
				and p.id != s.owner
				and Rect2(p.pos - Vector2(17, 44), Vector2(34, 44)).has_point(dest)
			):
				kill(p)
				return true
	s.pos = dest
	return s.life <= 0 or dest.y > bounds.y + 80 or dest.x < 0 or dest.x > bounds.x


func tick(inputs, dt):
	events.clear()
	if done:
		return
	elapsed += dt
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
				item.gun = (item.gun + 1) % 4
				item.ammo = LOAD[item.gun]
	for p in players:
		move_player(p, inputs[p.id], dt)
	for i in range(shots.size() - 1, -1, -1):
		if projectile(shots[i], dt):
			shots.remove_at(i)
	var alive = players.filter(func(p): return p.alive)
	if alive.size() <= 1 and not practice:
		done = true
		if alive.size() == 1:
			winner = alive[0].id
			scores[winner] += 1
