extends RefCounted

const Burglar = preload("res://assets/challenges/cat_burglar.gd")
const Nine = preload("res://assets/challenges/nine_seconds.gd")
const ROOMS = [Burglar, Nine]
const ALTS = [preload("res://assets/challenges/cat_burglar_2.gd"), preload("res://assets/challenges/nine_seconds_2.gd")]
const FINALS = [preload("res://assets/challenges/cat_burglar_3.gd"), preload("res://assets/challenges/nine_seconds_3.gd")]
const EXTRA = ["nine_warn"]

const WINDOW = 94
const WARN = 54
var cue = ""
var stolen = 0
var defeated = 0
var directions = [1, -1, 1]
var ammo = 0
var wave_start = 0


# Inspect the actual steal and shot resolution before a second actor or
# projectile can change the same frame. Only this solo simulation uses it.
class RivalCombat:
	extends "res://code/gameplay/combat.gd"
	var victims = 0
	var hits = 0

	func grab(s, p):
		var armed = 0
		for q in s.players:
			if q.gun >= 0:
				armed |= 1 << q.id
		var steals = s.party.stats[0][2]
		super.grab(s, p)
		if p.id == 0 and s.party.stats[0][2] > steals:
			for q in s.players:
				if q.id and q.gun < 0 and armed & (1 << q.id):
					victims |= 1 << q.id

	func advance_shot(s, shot, dt):
		if shot.owner != 0:
			return super.advance_shot(s, shot, dt)
		var alive = 0
		for q in s.players:
			if q.alive:
				alive |= 1 << q.id
		var spent = super.advance_shot(s, shot, dt)
		for q in s.players:
			if q.id and not q.alive and alive & (1 << q.id):
				hits |= 1 << q.id
		return spent


func setup(s, room):
	var heist = room in [Burglar, ALTS[0], FINALS[0]]
	s.combat = RivalCombat.new()
	s.combat.preview = true
	var p = s.players[0]
	p.face = 1
	p.aim = Vector2.RIGHT
	p.gun = -1 if heist else 0
	p.ammo = 0 if heist else 9
	ammo = p.ammo
	for i in 3:
		var q = s.players[i + 1]
		var lane = room.PATROLS[i]
		q.pos = Vector2(s.rng.randi_range(lane[0], lane[1]), lane[2]) * 4
		q.last_pos = q.pos
		q.home = q.pos
		q.face = directions[i] if heist else signi(p.pos.x - q.pos.x)
		q.aim = Vector2(q.face, 0)
		q.gun = [0, 1, 3][i] if heist else 0
		q.ammo = s.LOAD[q.gun]
		if not heist and shielded(room, i, 0):
			q.gun = s.Combat.LID


static func until_shot(room, i, tick):
	var remaining = room.FIRE_AT[i] - tick
	return remaining if remaining >= 0 else posmod(remaining, room.PERIOD)


static func shielded(room, i, tick):
	return room.SHIELDS and (tick < room.FIRE_AT[i] or posmod(tick - room.FIRE_AT[i], room.PERIOD) >= WINDOW)


func inputs(s, run, mask):
	cue = ""
	var heist = run.kind == Burglar
	var controls = [mask if heist else mask & ~(s.THROW | s.GRAB), 0, 0, 0]
	for i in 3:
		var q = s.players[i + 1]
		if not q.alive:
			continue
		if heist:
			var lane = run.room.PATROLS[i]
			if q.pos.x <= lane[0] * 4:
				directions[i] = 1
			elif q.pos.x >= lane[1] * 4:
				directions[i] = -1
			if not stolen & (1 << q.id):
				controls[q.id] = s.RIGHT if directions[i] > 0 else s.LEFT
		else:
			var wait = until_shot(run.room, i, run.ticks - wave_start)
			if wait == WARN:
				cue = "nine_warn"
			if wait >= WARN:
				q.face = 1 if q.pos.x < s.players[0].pos.x else -1
			q.gun = s.Combat.LID if shielded(run.room, i, run.ticks - wave_start) else 0
			if not wait:
				controls[q.id] = s.FIRE
	return controls


func mark(run):
	run.crossings.append(run.ticks)
	run.passed += 1


func resolve(s, run):
	var p = s.players[0]
	ammo = p.ammo
	if not p.alive or p.pos.y > s.bounds.y:
		run.verdict = "Hit!" if p.pos.y <= s.bounds.y else "Fell off"
		return
	if run.kind == Burglar:
		heist_step(s, run, p)
	else:
		blitz_step(s, run)
	if not run.verdict and run.ticks >= run.room.LIMIT:
		run.verdict = "Time up"


func heist_step(s, run, p):
	for q in s.players:
		if not q.alive:
			run.verdict = "Alarm!"
			return
	if s.combat.victims != stolen:
		stolen = s.combat.victims
		mark(run)
	elif run.passed >= 3:
		var vault = run.passed < run.room.SPLITS.size() - 1
		var target = run.room.EXIT
		if vault:
			target = run.room.VAULT if run.passed == 3 else run.room.SECOND
		if absf(p.pos.x / 4 - target.x) <= 12 and absf(p.pos.y / 4 - target.y) <= 16:
			mark(run)
			if not vault:
				run.verdict = "Clear"


func blitz_step(s, run):
	for i in range(1, 4):
		var q = s.players[i]
		if q.alive or defeated & (1 << i):
			continue
		if not s.combat.hits & (1 << i):
			run.verdict = "Stray hit"
			return
		q.respawn = 10.0
		defeated |= 1 << i
		mark(run)
	if run.passed == run.room.SPLITS.size():
		run.verdict = "Clear"
	elif not ammo and not s.shots.any(func(a): return a.owner == 0):
		run.verdict = "No ammo"
	elif run.passed == 3 and not wave_start:
		# The second squad enters from above. Keep player position, ammo
		# and all live rounds so the first volley can still be dangerous.
		wave_start = run.ticks
		defeated = 0
		s.combat.hits = 0
		for i in 3:
			var q = s.players[i + 1]
			q.home = run.room.RETURN[i] * 4
			q.respawn = 0.0
			s.move_player(q, 0, 0.0)
			q.gun = s.Combat.LID
			q.ammo = s.LOAD[0]
			q.face = 1 if q.pos.x < s.players[0].pos.x else -1
			q.aim = Vector2(q.face, 0)
