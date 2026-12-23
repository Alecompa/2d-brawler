extends RefCounted

const Plans = preload("res://assets/maps/claw_lab.gd")
const HALF = Vector2(28, 28)
const RESET = 1.1
const PARTNERS = ["Off", "Dummy", "Pitch", "Fire"]
var partner = 0
var interval = 0.0
var active = false
var targets = []
var hits = [0, 0, 0, 0]


func reset(stage_is_lab):
	targets.clear()
	hits.fill(0)
	interval = 1.5
	if not stage_is_lab:
		active = false
		partner = 0
	if not active:
		return
	for spec in Plans.TARGETS:
		var origin = Vector2(spec[0], spec[1]) * 4
		var travel = Vector2(spec[2], spec[3]) * 4
		targets.append({
			origin = origin, travel = travel, pos = origin, last = origin,
			cooldown = 0.0, owner = -1
		})


# A practice partner is an ordinary fighter with scripted input. No lobby
# device, bot preference or profile is added for this temporary second cat.
func setup_partner(s):
	var p = s.players[1]
	p.home = s.players[0].home + Vector2(168, 0)
	p.pos = p.home
	p.last_pos = p.home
	p.face = -1
	p.aim = Vector2.LEFT
	p.gun = 0
	p.ammo = s.LOAD[0]


func partner_input(s, dt):
	var p = s.players[1]
	interval -= dt
	if interval > 0 or not p.alive or p.bubble > 0 or p.stun > 0:
		return 0
	if p.gun < 0 or p.ammo == 0:
		p.gun = 0
		p.ammo = s.LOAD[0]
		interval = 0.7
		return 0
	interval = 1.6
	p.face = 1 if s.players[0].pos.x > p.pos.x else -1
	return [0, 0, s.THROW, s.FIRE][partner]


func decks():
	var out = []
	for row in Plans.DECKS:
		out.append([row[0] * 4, row[1] * 4, row[2] * 4])
	for row in Plans.CARRIERS:
		out.append([row[0] * 4, row[1] * 4, (row[0] + row[2]) * 4])
	return out


func stock(s):
	for gun in s.combat.gun_count():
		if not s.combat.available(gun):
			continue
		var rack = Plans.RACKS[gun / 6]
		var point = Vector2(rack[0] + 26 * (gun % 6), rack[1] - 4)
		s.loot.append({
			pos = point * 4, gun = gun, ammo = s.LOAD[gun], wait = 0.0, fixed = true
		})
	s.fixed_count = s.loot.size()


func place(s, slot):
	var i = slot - Plans.DECKS.size()
	var spec = Plans.CARRIERS[i]
	var wave = sin(TAU * s.machines.time / spec[5]) * (-1 if i == 1 else 1)
	var delta = Vector2(spec[3], spec[4]) * (4 * wave)
	var base = s.machines.base[slot]
	var floor_row = s.floors[slot]
	floor_row[0] = base[0] + delta.x
	floor_row[1] = Vector2(0, base[1] + delta.y).y
	floor_row[2] = base[2] + delta.x


func advance(time, dt):
	for i in targets.size():
		var t = targets[i]
		t.last = t.pos
		t.pos = t.origin + t.travel * sin(time * (1.7 + 0.25 * (i % 4)))
		t.cooldown = maxf(0, t.cooldown - dt)


# A single packed value per plate keeps credit and rearm time together
# even when the hit effect never reaches the client.
func snapshot():
	var data = PackedInt32Array()
	if active:
		data.append_array(PackedInt32Array(hits))
		for t in targets:
			var ms = maxi(1, roundi(t.cooldown * 1000))
			data.append(((ms << 2) | t.owner) if t.cooldown > 0 else 0)
	return data


func valid_snapshot(data, training):
	if not data is PackedInt32Array:
		return false
	if data.is_empty():
		return true
	if not training or data.size() != hits.size() + Plans.TARGETS.size():
		return false
	for i in data.size():
		if data[i] < 0 or (i >= hits.size() and (data[i] >> 2) > RESET * 1000):
			return false
	return true


func restore(data, time):
	if not active:
		return
	for i in hits.size():
		hits[i] = data[i]
	advance(time, 0.0)
	for i in targets.size():
		var t = targets[i]
		var code = data[hits.size() + i]
		t.cooldown = (code >> 2) * 0.001
		t.owner = (code & 3) if code else -1
		t.last = t.pos


func hit(s, t, owner):
	t.cooldown = RESET
	t.owner = owner
	hits[owner] += 1
	s.emit("bank", t.pos, owner)


# Sweep in the target's moving frame. Thrown and returning gear keep their
# normal flight, while a bullet stops and a rocket detonates on contact.
func strike(s, shot, dest):
	for t in targets:
		if t.cooldown > 0:
			continue
		if s.scenery.crosses(Rect2(-HALF, HALF * 2), shot.pos - t.last, dest - t.pos):
			hit(s, t, shot.owner)
			return not shot.get("thrown", false) and shot.gun in [0, 1, 3, 4, s.Combat.ROCKET]
	return false


func blast(s, pos, radius, owner):
	for t in targets:
		if t.cooldown <= 0 and pos.distance_to(pos.clamp(t.pos - HALF, t.pos + HALF)) <= radius:
			hit(s, t, owner)


func sweep(s, p):
	for t in targets:
		if t.cooldown > 0:
			continue
		var rammed = s.rams(p) and s.hurtbox(p).intersects(Rect2(t.pos - HALF, HALF * 2))
		if rammed or (p.swing > 0 and s.combat.in_arc(p, t.pos, 104)):
			hit(s, t, p.id)
