extends RefCounted

const Arrow = preload("res://assets/challenges/one_arrow.gd")
const Ballet = preload("res://assets/challenges/bullet_ballet.gd")
const Sender = preload("res://assets/challenges/return_to_sender.gd")
const ArrowAlt = preload("res://assets/challenges/one_arrow_2.gd")
const BalletAlt = preload("res://assets/challenges/bullet_ballet_2.gd")
const SenderAlt = preload("res://assets/challenges/return_to_sender_2.gd")
const ArrowFinal = preload("res://assets/challenges/one_arrow_3.gd")
const BalletFinal = preload("res://assets/challenges/bullet_ballet_3.gd")
const SenderFinal = preload("res://assets/challenges/return_to_sender_3.gd")
const ROOMS = [Arrow, Ballet, Sender]
const ALTS = [ArrowAlt, BalletAlt, SenderAlt]
const FINALS = [ArrowFinal, BalletFinal, SenderFinal]
const ARCHERY = [Arrow, ArrowAlt, ArrowFinal]
const CONCERT = [Ballet, BalletAlt, BalletFinal]
const DUEL = [Sender, SenderAlt, SenderFinal]
const EXTRA = ["arrow_ready", "ballet_warn", "ballet_sweep", "sender_warn"]
var held = false
var shield_break = 0
var shields_broken = 0
var missile = {}
var lined_up = false
var cue = ""


func setup(s, room):
	var p = s.players[0]
	p.face = 1
	p.aim = Vector2.RIGHT
	p.gun = 1 if room in ARCHERY else s.Combat.BAT if room in DUEL else -1
	p.ammo = 1 if p.gun >= 0 else 0
	if room in DUEL:
		var q = s.players[1]
		q.pos = room.GUNNER * 4
		q.last_pos = q.pos
		q.home = q.pos
		q.face = -1
		q.aim = Vector2.LEFT
		q.gun = 0
		q.ammo = 1


static func shield_count(room):
	return 2 if room == SenderFinal else 1 if room == SenderAlt else 0


func launch_tick(room):
	return shield_break + room.SECOND_DELAY if shield_break else room.LAUNCH


func inputs(s, run, mask):
	cue = ""
	mask &= ~(s.THROW | s.GRAB)
	if run.room in DUEL:
		var left = launch_tick(run.room) - run.ticks
		if left in [120, 60, 30]:
			cue = "sender_warn"
		# Each return needs a deliberate swing. Holding Fire cannot auto-parry.
		var pressed = mask & s.FIRE
		if held:
			mask &= ~s.FIRE
		held = bool(pressed)
		var action = s.FIRE if not left else 0
		if shield_break and run.ticks - shield_break <= 60:
			action = s.JUMP if shields_broken == 1 else s.DOWN | s.JUMP
		return [mask, action]
	return [mask & ~s.FIRE if run.room in CONCERT else mask]


func mark(run):
	run.crossings.append(run.ticks)
	run.passed += 1


func resolve(s, run):
	var p = s.players[0]
	if not p.alive or p.pos.y > s.bounds.y:
		run.verdict = "Hit!" if not p.alive and p.pos.y <= s.bounds.y else "Fell off"
		if run.room in CONCERT:
			finish_phrase(run)
	elif run.room in ARCHERY:
		archery(s, run, p)
	elif run.room in CONCERT:
		dance(s, run, p)
	else:
		return_shot(s, run)
	if not run.verdict and run.ticks >= run.room.LIMIT:
		run.verdict = "Time up"


# Predict a level release from the current stance. Use the same semi-implicit
# gravity as the bow and sample moving targets at their future crossing time.
static func aligned(s, p, tick, room = Arrow):
	if p.face < 0 or p.aim.y or p.pos.x >= room.X[0] * 4:
		return false
	for i in room.X.size():
		var frames = (room.X[i] * 4 - p.pos.x) * room.HZ / (s.tune["Shot speed"] * 0.84)
		var dy = 550.0 * frames * (frames + 1) / (2 * room.HZ * room.HZ)
		var y = (p.pos.y - (10 if p.slide > 0 else 22) + dy) / 4
		if absf(y - room.center(i, tick + frames).y) > room.RADIUS:
			return false
	return true


func archery(s, run, p):
	var room = run.room
	if p.ammo:
		var ready = aligned(s, p, run.ticks, room)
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
	var x = room.X[run.passed] * 4
	if not is_same(a, missile) or a.owner != 0 or a.gun != 1 or a.thrown or a.v.x <= 0 or a.last_pos.x >= x:
		run.verdict = "Off line"
	elif a.pos.x >= x:
		var t = inverse_lerp(a.last_pos.x, a.pos.x, x)
		var y = lerpf(a.last_pos.y, a.pos.y, t) / 4
		if absf(y - room.center(run.passed, run.ticks - 1 + t).y) > room.RADIUS:
			run.verdict = "Missed ring"
		else:
			mark(run)
			if run.passed == room.X.size():
				run.verdict = "Clear"


func finish_phrase(run):
	if run.crossings.is_empty() or run.crossings.back() != run.ticks:
		mark(run)
	run.verdict = "Clear" if run.ticks >= run.room.TARGETS.back() else "Off beat"


func dance(s, run, p):
	var room = run.room
	var i = room.wave(run.ticks)
	if i >= 0:
		var age = run.ticks - room.WAVES[i][0]
		if age == -room.WARNING:
			cue = "ballet_warn"
		elif age == 0:
			cue = "ballet_sweep"
		if age >= 0:
			var body = s.hurtbox(p)
			for rect in room.lanes(i, age):
				if body.intersects(Rect2(rect.position * 4, rect.size * 4)):
					finish_phrase(run)
					return
	if run.ticks == room.LIMIT:
		finish_phrase(run)
	elif run.ticks % room.BAR == 0:
		mark(run)


func return_shot(s, run):
	var enemy = s.players[1]
	var launch = launch_tick(run.room)
	var shield = shields_broken < shield_count(run.room)
	var returned_at = 2 + 2 * shields_broken
	if run.ticks == launch and s.shots.size() == 1:
		var incoming = s.shots[0]
		if incoming.owner == enemy.id and incoming.gun == 0 and not incoming.thrown and not incoming.get("returned", false):
			missile = incoming
			if shield_break:
				cue = "sender_fire"
			else:
				mark(run)
	if missile and run.passed == returned_at - 1 and missile.owner == 0 and missile.get("returned", false):
		mark(run)
	if shield and run.passed == returned_at and enemy.alive and missile.pos.x >= run.room.SHIELD_X * 4:
		# Intercept the original returned shot at the shield, before it
		# reaches the shooter. The shooter then switches perches.
		if (
			s.shots.size() != 1 or not is_same(s.shots[0], missile)
			or missile.owner != 0 or not missile.get("returned", false)
			or absf(missile.pos.y - enemy.pos.y + 22) > 24 or missile.v.x <= 0
		):
			run.verdict = "Shot lost"
			return
		s.shots.erase(missile)
		missile = {}
		shield_break = run.ticks
		shields_broken += 1
		enemy.ammo = 1
		mark(run)
		return
	if not enemy.alive:
		# The original blaster shot must have been consumed by a return KO.
		if not shield and run.passed == returned_at and missile.owner == 0 and missile.get("returned", false) and s.shots.is_empty() and s.party.stats[0][3] == 1:
			mark(run)
			run.verdict = "Clear"
		else:
			run.verdict = "No return"
	elif run.ticks >= launch and (not missile or s.shots.size() != 1 or not is_same(s.shots[0], missile)):
		run.verdict = "Shot lost"
	elif enemy.slam > 0:
		run.verdict = "Direct hit"
