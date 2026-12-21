extends RefCounted

const Arrow = preload("res://assets/challenges/one_arrow.gd")
const Ballet = preload("res://assets/challenges/bullet_ballet.gd")
const Sender = preload("res://assets/challenges/return_to_sender.gd")
const ROOMS = [Arrow, Ballet, Sender]
const EXTRA = ["arrow_ready", "ballet_warn", "ballet_sweep", "sender_warn"]
var held = false
var missile = {}
var lined_up = false
var cue = ""


func setup(s, room):
	var p = s.players[0]
	p.face = 1
	p.aim = Vector2.RIGHT
	p.gun = 1 if room == Arrow else s.Combat.BAT if room == Sender else -1
	p.ammo = 1 if p.gun >= 0 else 0
	if room == Sender:
		var q = s.players[1]
		q.pos = Sender.GUNNER * 4
		q.last_pos = q.pos
		q.home = q.pos
		q.face = -1
		q.aim = Vector2.LEFT
		q.gun = 0
		q.ammo = 1


func inputs(s, run, mask):
	cue = ""
	mask &= ~(s.THROW | s.GRAB)
	if run.room == Sender:
		if run.ticks in [18, 78, 108]:
			cue = "sender_warn"
		# Each return needs a deliberate swing. Holding Fire cannot auto-parry.
		var pressed = mask & s.FIRE
		if held:
			mask &= ~s.FIRE
		held = bool(pressed)
		return [mask, s.FIRE if run.ticks == Sender.LAUNCH else 0]
	return [mask & ~s.FIRE if run.room == Ballet else mask]


func mark(run):
	run.crossings.append(run.ticks)
	run.passed += 1


func resolve(s, run):
	var p = s.players[0]
	if not p.alive or p.pos.y > s.bounds.y:
		run.verdict = "Hit!" if not p.alive and p.pos.y <= s.bounds.y else "Fell off"
		if run.room == Ballet:
			finish_phrase(run)
	elif run.room == Arrow:
		archery(s, run, p)
	elif run.room == Ballet:
		dance(s, run, p)
	else:
		return_shot(s, run)
	if not run.verdict and run.ticks >= run.room.LIMIT:
		run.verdict = "Time up"


# Predict a level release from the current stance. Use the same semi-implicit
# gravity as the bow and sample moving targets at their future crossing time.
static func aligned(s, p, tick):
	if p.face < 0 or p.aim.y or p.pos.x >= Arrow.X[0] * 4:
		return false
	for i in 3:
		var frames = (Arrow.X[i] * 4 - p.pos.x) * Arrow.HZ / (s.tune["Shot speed"] * 0.84)
		var dy = 550.0 * frames * (frames + 1) / (2 * Arrow.HZ * Arrow.HZ)
		var y = (p.pos.y - (10 if p.slide > 0 else 22) + dy) / 4
		if absf(y - Arrow.center(i, tick + frames).y) > Arrow.RADIUS:
			return false
	return true


func archery(s, run, p):
	if p.ammo:
		var ready = aligned(s, p, run.ticks)
		if ready and not lined_up:
			cue = "arrow_ready"
		lined_up = ready
		return
	lined_up = false
	if s.shots.is_empty():
		run.verdict = "Arrow lost"
		return
	var a = s.shots[0]
	if missile.is_empty():
		missile = a
	var x = Arrow.X[run.passed] * 4
	if not is_same(a, missile) or a.owner != 0 or a.gun != 1 or a.thrown or a.v.x <= 0 or a.last_pos.x >= x:
		run.verdict = "Off line"
	elif a.pos.x >= x:
		var t = inverse_lerp(a.last_pos.x, a.pos.x, x)
		var y = lerpf(a.last_pos.y, a.pos.y, t) / 4
		if absf(y - Arrow.center(run.passed, run.ticks - 1 + t).y) > Arrow.RADIUS:
			run.verdict = "Missed ring"
		else:
			mark(run)
			if run.passed == 3:
				run.verdict = "Clear"


func finish_phrase(run):
	if run.crossings.is_empty() or run.crossings.back() != run.ticks:
		mark(run)
	run.verdict = "Clear" if run.ticks >= Ballet.TARGETS.back() else "Off beat"


func dance(s, run, p):
	var i = Ballet.wave(run.ticks)
	if i >= 0:
		var age = run.ticks - Ballet.WAVES[i][0]
		if age == -Ballet.WARNING:
			cue = "ballet_warn"
		elif age == 0:
			cue = "ballet_sweep"
		if age >= 0:
			var body = s.hurtbox(p)
			for rect in Ballet.lanes(i, age):
				if body.intersects(Rect2(rect.position * 4, rect.size * 4)):
					finish_phrase(run)
					return
	if run.ticks == Ballet.LIMIT:
		finish_phrase(run)
	elif run.ticks % Ballet.BAR == 0:
		mark(run)


func return_shot(s, run):
	var enemy = s.players[1]
	if run.ticks == Sender.LAUNCH and s.shots.size() == 1:
		var incoming = s.shots[0]
		if incoming.owner == enemy.id and incoming.gun == 0 and not incoming.thrown and not incoming.get("returned", false):
			missile = incoming
			mark(run)
	if missile and run.passed == 1 and missile.owner == 0 and missile.get("returned", false):
		mark(run)
	if not enemy.alive:
		# The original blaster shot must have been consumed by a return KO.
		if run.passed == 2 and missile.owner == 0 and missile.get("returned", false) and s.shots.is_empty() and s.party.stats[0][3] == 1:
			mark(run)
			run.verdict = "Clear"
		else:
			run.verdict = "No return"
	elif run.ticks >= Sender.LAUNCH and (not missile or s.shots.size() != 1 or not is_same(s.shots[0], missile)):
		run.verdict = "Shot lost"
	elif enemy.slam > 0:
		run.verdict = "Direct hit"
