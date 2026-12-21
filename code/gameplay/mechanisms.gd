extends RefCounted
const Eruption = preload("res://code/gameplay/eruption.gd")
const Districts = preload("res://code/gameplay/districts.gd")
const Variants = preload("res://code/gameplay/variants.gd")
const Concert = preload("res://code/gameplay/concert.gd")
const Train = preload("res://code/gameplay/train.gd")
const Spec = preload("res://assets/maps/mechanisms.gd")
const Maps = preload("res://assets/maps/arenas.gd")
var time = 0.0
var lifts = [0.0, 0.0]
var operators = [-1, -1]
var balance = 0.0
# Negative timers warn before breaking. Positive timers count down to repair.
var timers = {}
var enabled = false
var surfaces = []
var previous = {}
var movers = []
var base = []


func reset(s):
	time = 0.0
	lifts = [0.0, 0.0]
	operators = [-1, -1]
	balance = 0.0
	timers.clear()
	base = s.dojo.decks() if s.dojo.layout >= 0 else s.MAPS[s.map]
	enabled = s.party.rules["Arena toys"] and s.map != s.TRAINING
	previous.clear()
	movers.clear()
	s.floors = base.duplicate(true)
	if s.dojo.layout >= 0:
		movers = range(s.dojo.Plans.DECKS[s.dojo.layout].size(), base.size())
	if enabled:
		if s.map == 0:
			for x in Spec.SHAFT_X:
				movers.append(s.floors.size())
				s.floors.append([x - 42, 622, x + 42])
		elif Spec.TRAVEL.has(s.map):
			movers.append(Spec.TRAVEL[s.map][0])
		elif s.map == Maps.LARGE:
			movers = [11, 12]
		elif s.map == Maps.CONCERT:
			movers = Maps.Concert.MOVERS.duplicate()
		elif s.map >= Maps.SKYHOOK and s.map <= Maps.FLOOD:
			Districts.reset(s)
		elif s.map == Maps.ERUPTION:
			movers = [Maps.Variants.RAFT]
		elif s.map == Maps.SNOW:
			movers = [Maps.Variants.BRIDGE]
	rebuild(s)


func rebuild(s):
	surfaces.clear()
	for i in s.floors.size():
		var returning = s.map == 0 and i >= base.size() and lifts[i - base.size()] > 4.35
		if not missing(i) and not returning:
			surfaces.append(s.floors[i])


func missing(i):
	return timers.get(i, 0.0) > 0


func snapshot():
	return [time, lifts, balance, timers]


func restore(s, data):
	if enabled != (s.party.rules["Arena toys"] and s.map != s.TRAINING):
		reset(s)
	time = data[0]
	lifts = data[1].duplicate()
	balance = data[2]
	timers = data[3].duplicate()
	previous.clear()
	for i in movers:
		place(s, i)
	rebuild(s)


func on_floor(point, f):
	return abs(point.y - f[1]) < 0.01 and point.x >= f[0] - 6 and point.x <= f[2] + 6


func occupied(s, id):
	for p in s.players:
		if p.alive and p.ground and on_floor(p.pos, s.floors[id]):
			return true
	return false


func lift_y(t):
	# Stop at each hallway. Descending cars retract through the floors empty.
	if t < 0.25:
		return 622.0
	if t < 0.95:
		return lerpf(622, 506, smoothstep(0.25, 0.95, t))
	if t < 1.35:
		return 506.0
	if t < 2.15:
		return lerpf(506, 366, smoothstep(1.35, 2.15, t))
	if t < 2.55:
		return 366.0
	if t < 3.35:
		return lerpf(366, 222, smoothstep(2.55, 3.35, t))
	if t < 4.35:
		return 222.0
	return lerpf(222, 622, smoothstep(4.35, 6.1, t))


func place(s, i):
	var f = s.floors[i]
	# Vector2 stores single precision. Quantize the surface to that same
	# precision so a rider cannot start a tick just below the floor.
	if s.dojo.layout >= 0:
		s.dojo.place(s, i)
	elif s.map == 0:
		f[1] = Vector2(0, lift_y(lifts[i - base.size()])).y
	elif s.map == Maps.LARGE:
		f[1] = Vector2(0, base[i][1] + balance * (1 if i == 11 else -1)).y
	elif s.map == Maps.CONCERT:
		f[1] = Concert.height(i, time)
	elif s.map == Maps.SKYHOOK:
		Districts.place(s, i)
	elif s.map in [Maps.ERUPTION, Maps.SNOW]:
		Variants.place(s, i)
	else:
		var trip = Spec.TRAVEL[s.map]
		var dx = trip[1] * sin(time * TAU / trip[2])
		f[0] = base[i][0] + dx
		f[2] = base[i][2] + dx
		for prop in s.scenery.props:
			if prop.ledge == i:
				prop.foot.x = prop.home.x + dx
				prop.rect.position.x = prop.foot.x - prop.rect.size.x * 0.5


func displacement(s, i):
	var f = s.floors[i]
	if not previous.has(i):
		return Vector2.ZERO
	var old = previous[i]
	return Vector2(f[0] - old[0], f[1] - old[1])


func drawn_floor(s, i, alpha):
	var f = s.floors[i]
	if not previous.has(i):
		return f
	var correction = displacement(s, i) * (1.0 - alpha)
	return [f[0] - correction.x, f[1] - correction.y, f[2] - correction.x]


func collapse(s, i):
	if not enabled or missing(i) or i not in Spec.BRITTLE.get(s.map, []):
		return
	timers[i] = Spec.RESTORE
	rebuild(s)
	var f = s.floors[i]
	if s.stations.has(i):
		s.stations[i].wait = maxf(s.stations[i].wait, Spec.RESTORE)
	for p in s.players:
		if p.pulling and on_floor(p.anchor, f):
			p.hook = 0.0
		if p.ground and on_floor(p.pos, f):
			p.ground = false
	for shot in s.shots:
		var anchored = on_floor(shot.pos, f)
		if shot.has("pickup"):
			anchored = on_floor(shot.pickup.pos + Vector2(0, 16), f)
		if shot.get("stuck", -1) == s.combat.SURFACE and anchored:
			shot.stuck = -1
			shot.erase("pickup")
	s.events.append(["collapse", Vector2((f[0] + f[2]) * 0.5, f[1]), -1, f[2] - f[0]])


func step_sections(s, dt, predict):
	for i in timers.keys():
		if timers[i] < 0:
			timers[i] += dt
			if timers[i] >= 0:
				timers.erase(i)
				collapse(s, i)
		else:
			timers[i] -= dt
			if timers[i] <= 0:
				timers.erase(i)
				for k in s.scenery.props.size():
					var prop = s.scenery.props[k]
					if prop.ledge == i and prop.kind == s.scenery.BOLT:
						s.scenery.broken &= ~(1 << k)
				rebuild(s)
				if not predict:
					var f = s.floors[i]
					s.emit("warp", Vector2((f[0] + f[2]) * 0.5, f[1]))
	if s.map == Maps.MEDIUM:
		for i in Spec.BRITTLE[s.map]:
			if not timers.has(i) and occupied(s, i):
				timers[i] = -0.65
				if not predict:
					s.emit("bank", Vector2(s.floors[i][0], s.floors[i][1]))


func advance(s, dt, predict = false):
	if enabled != (s.party.rules["Arena toys"] and s.map != s.TRAINING):
		reset(s)
		s.scenery.reset(s)
		for i in s.stations:
			if s.map in [1, 3, Maps.LARGE] and i in [6, 11, 12]:
				var f = base[i]
				s.stations[i].pos = Vector2((f[0] + f[2]) * 0.5, f[1] - 16)
	if not enabled and s.dojo.layout < 0:
		return
	time += dt
	if s.dojo.layout >= 0:
		s.dojo.advance(time, dt)
	if Spec.BRITTLE.has(s.map):
		step_sections(s, dt, predict)
	if s.map >= Maps.SKYHOOK and s.map <= Maps.FLOOD:
		Districts.advance(s, dt, predict)
	elif s.map in [Maps.SNOW, Maps.DARK]:
		Variants.advance(s, dt, predict)
	if s.map == 0:
		for side in 2:
			if lifts[side] <= 0:
				for p in s.players:
					if (
						p.alive
						and p.ground
						and p.pos.y >= 366
						and abs(p.pos.x - Spec.SHAFT_X[side]) <= 42
					):
						operators[side] = p.id
						lifts[side] = dt
						if not predict:
							s.emit("bank", p.pos, p.id)
						break
			else:
				lifts[side] += dt
				if (
					s.combat.preview
					and s.movement.enabled("Crush")
					and not predict
					and lifts[side] - dt < 3.85
					and lifts[side] >= 3.85
				):
					s.emit("alarm", Vector2(Spec.SHAFT_X[side], 222))
				if lifts[side] > 6.1:
					lifts[side] = 0.0
					operators[side] = -1
		rebuild(s)
	elif s.map == Maps.LARGE:
		var target = 132.0 * (int(occupied(s, 11)) - int(occupied(s, 12)))
		balance = move_toward(balance, target, dt * 164)
	for i in movers:
		var old = s.floors[i].duplicate()
		previous[i] = old
		place(s, i)
		var delta = displacement(s, i)
		if delta == Vector2.ZERO:
			continue
		if s.map == 0:
			# Only carry players on the overlay lifts. Street and hallway
			# equipment stays attached to the permanent floor underneath.
			continue
		if s.stations.has(i):
			var f = s.floors[i]
			s.stations[i].pos = Vector2((f[0] + f[2]) * 0.5, f[1] - 16)
		if predict:
			continue
		for item in s.loot:
			if not item.fixed and item.vy == 0 and on_floor(item.pos + Vector2(0, 16), old):
				item.pos += delta
		for shot in s.shots:
			if shot.get("stuck", -1) == s.combat.SURFACE and on_floor(shot.pos, old):
				shot.pos += delta


func carry(s, p):
	for i in previous:
		var old = previous[i]
		var delta = displacement(s, i)
		if missing(i):
			continue
		if s.map == 0 and delta.y > 0:
			continue
		if s.map != 0 and p.pulling and p.hook > 0 and on_floor(p.anchor, old):
			p.anchor += delta
		if p.drop > 0 or p.dash > 0:
			continue
		var riding = p.ground and on_floor(p.pos, old)
		var rising = (
			delta.y < 0
			and p.v.y >= 0
			and p.pos.y < old[1]
			and p.pos.y >= old[1] + delta.y
			and p.pos.x >= old[0]
			and p.pos.x <= old[2]
		)
		if riding or rising:
			p.pos.x += delta.x
			p.pos.y = s.floors[i][1]
			p.ground = true
			p.v.y = 0.0
			return


func vent_phase(side):
	return fposmod(time + side * 1.6, 3.2)


func gravity(s, x, y = -INF):
	if enabled and s.map == Maps.FLOOD:
		return Districts.gravity(s, y)
	return 0.43 if enabled and s.map == Maps.ORBIT and x >= 480 and x <= 800 else 1.0


func fan_jump(s, p):
	if enabled and s.map == 2:
		for i in 4:
			var f = s.floors[i]
			if (
				on_floor(p.pos, f)
				and abs(p.pos.x - (f[0] + f[2]) * 0.5) < 60
				and s.scenery.powered(s, i)
			):
				return 1.34
	return 1.0


func interact(s, p, predict, dt):
	if s.map == Maps.FLOOD:
		Districts.breathe(s, p, dt, predict)
		return
	if not enabled or p.warp > 0:
		return
	if s.map == Maps.CONCERT:
		Concert.interact(s, p, predict)
	elif s.map >= Maps.SKYHOOK and s.map <= Maps.FLOOD:
		Districts.interact(s, p, predict)
	elif s.map == Maps.ERUPTION:
		Eruption.interact(s, p, predict)
	elif s.map == Maps.TRAIN:
		Train.interact(s, p, predict)
	elif s.map == 4 and p.ground and abs(p.v.x) > 40:
		for i in s.scenery.props.size():
			var prop = s.scenery.props[i]
			if (
				prop.kind == s.scenery.NOODLES
				and not s.scenery.intact(i)
				and abs(p.pos.x - prop.foot.x) < 54
				and abs(p.pos.y - prop.foot.y) < 1
			):
				p.slide = 0.26
				p.v.x = signf(p.v.x) * 890.0
				p.warp = 0.5
				if not predict:
					s.emit("bank", p.pos, p.id)
				return
	elif s.map == Maps.CALDERA:
		for side in 2:
			if vent_phase(side) < 2.55 or not s.scenery.powered(s, side + 2):
				continue
			if abs(p.pos.x - Spec.VENTS[side]) < 46 and p.pos.y >= 484 and p.pos.y <= 627:
				s.combat.launch(p, Vector2(p.v.x, -1310), 0.05)
				p.launch_time = 0.34
				p.warp = 0.75
				if not predict:
					s.emit("warp", p.pos, p.id)
