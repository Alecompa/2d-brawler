extends "res://tests/fixtures/suite.gd"

const Sim = preload("res://code/gameplay/match.gd")
const Combat = Sim.Combat
var s


func fresh(count = 2, map = 0):
	s = Sim.new()
	s.combat.preview = true
	s.duel.active = true
	s.party.rules["Arena toys"] = false
	s.start(count, 7, map)
	for item in s.loot:
		item.wait = 999.0
	return s.players[0]


# Advance the whole round with one held input for the first cat.
func hold(keys, ticks = 1, other = 0):
	for i in ticks:
		s.tick([keys, other, 0, 0], DT)


func stand(p, x, y = 622.0, face = 1):
	p.pos = Vector2(x, y)
	p.last_pos = p.pos
	p.v = Vector2.ZERO
	p.face = face
	p.ground = true
	p.guard = 0.0


func arm(p, gun, ammo = -1):
	p.gun = gun
	p.ammo = Sim.LOAD[gun] if ammo < 0 else ammo
	p.cd = 0.0


func hands():
	var p = fresh()
	stand(p, 500)
	stand(s.players[1], 1200)
	arm(p, 0)
	hold(Sim.GRAB)
	check(p.gun == -1 and s.shots.size() == 1 and s.shots[0].thrown, "Y throws the weapon in hand")
	s.shots.clear()
	arm(p, 0, 5)
	hold(0)
	hold(Sim.GRAB | Sim.DOWN)
	check(p.gun == -1 and s.shots.is_empty(), "Down and Y put it down")
	var laid = s.loot.back()
	check(laid.gun == 0 and laid.ammo == 5 and absf(laid.pos.x - p.pos.x) < 1, "It lies where the cat stands")
	hold(Sim.DOWN)
	hold(Sim.DOWN | Sim.GRAB)
	check(p.gun == 0 and p.ammo == 5, "The next press picks it up")
	# A cat with a weapon in hand cannot swap it in one press.
	s.combat.loose(s, p.pos - Vector2(0, 16), 7, 1)
	hold(0)
	hold(Sim.GRAB)
	check(p.gun == -1, "First press throws")
	hold(0)
	hold(Sim.GRAB)
	check(p.gun == 7, "Second press takes the new one")


func throws():
	for gun in range(Combat.NAMES.size()):
		if gun in [Combat.BALL, Combat.LID, Combat.BOOMERANG]:
			continue
		var p = fresh()
		var q = s.players[1]
		stand(p, 500)
		stand(q, 700, 622, -1)
		arm(p, gun)
		arm(q, 0, 3)
		hold(Sim.GRAB)
		hold(0, 40)
		if gun in [Combat.BLADE, Combat.BAT]:
			check(not q.alive, Combat.NAMES[gun] + " kills when thrown")
		else:
			check(q.alive and q.gun == -1, Combat.NAMES[gun] + " only disarms")
			var dropped = s.loot.filter(func(item): return not item.fixed)
			check(dropped.any(func(item): return item.gun == 0 and item.ammo == 3), "The knocked gun is on the ground")
	fresh()
	s.duel.toggle("Disarm")
	stand(s.players[0], 500)
	stand(s.players[1], 700)
	arm(s.players[0], 0)
	hold(Sim.GRAB)
	hold(0, 40)
	check(not s.players[1].alive, "The switch brings the old throw back")


func shooting():
	var p = fresh()
	stand(p, 500)
	stand(s.players[1], 1200)
	arm(p, 0)
	hold(Sim.FIRE | Sim.UP | Sim.RIGHT)
	check(s.shots[0].v == Vector2(3300, 0), "Level and three times faster, even with Up held")
	hold(0, 5)
	hold(Sim.FIRE)
	check(p.ammo == 8, "The gun is still cycling")
	hold(0, 20)
	check(p.ammo == 7 and p.queue == 0, "One early press is kept")
	hold(0, 60)
	check(p.ammo == 7, "Only one")
	p = fresh()
	stand(p, 500)
	stand(s.players[1], 500 + 280 * 1.0)
	arm(p, 3)
	hold(Sim.FIRE, 40)
	check(not s.players[1].alive, "The scatter reaches as far as before")
	p = fresh()
	stand(p, 500)
	stand(s.players[1], 860)
	arm(p, 3)
	hold(Sim.FIRE, 40)
	check(s.players[1].alive, "And not further")
	# No body is skipped between two ticks at any distance.
	for offset in 30:
		p = fresh()
		stand(p, 300)
		stand(s.players[1], 700 + offset)
		s.duel.values["Shots %"] = 400
		arm(p, 0)
		hold(Sim.FIRE, 30)
		check(not s.players[1].alive, "Bullet meets the body at %d" % offset)


func climbing():
	var p = fresh()
	stand(p, 500)
	stand(s.players[1], 1200)
	arm(p, Combat.RICO)
	var angles = []
	var seen = 0
	for i in 200:
		hold(Sim.FIRE)
		if s.shot_serial > seen:
			seen = s.shot_serial
			angles.append(roundi(rad_to_deg(-s.shots.back().v.angle())))
			s.shots.clear()  # A bank shot would find a cat that stands still.
	check(angles.slice(0, 4) == [0, 26, 52, 78], "The barrel climbs with fast shots: %s" % [angles])
	hold(0, 140)
	check(p.climb == 0 and p.aim == Vector2.RIGHT, "It comes back down")


func gliding():
	var p = fresh()
	stand(p, 420)
	stand(s.players[1], 1200)
	arm(p, 0)
	hold(Sim.JUMP, 20)
	hold(0, 20)
	hold(Sim.JUMP)
	check(p.glide > 0, "The second press starts a glide")
	hold(Sim.JUMP, 45)
	check(is_equal_approx(p.v.y, s.duel.values["Glide fall"]) and not p.ground, "It falls slowly")
	check(p.aim == Vector2.UP, "The gun points up by itself")
	hold(Sim.JUMP | Sim.FIRE)
	check(s.shots.back().v.x == 0 and s.shots.back().v.y < 0, "Shoots straight up")
	hold(0, 2)
	check(p.glide == 0 and p.aim == Vector2.RIGHT, "Letting go ends it")
	var height = p.pos.y
	hold(Sim.JUMP)
	hold(Sim.JUMP, 5)
	check(p.glide > 0 and p.pos.y > height, "It can start again but never climbs")
	hold(Sim.JUMP | Sim.DOWN, 2)
	check(p.glide == 0 and p.diving, "Down dives out of it")
	p = fresh()
	stand(p, 640)
	hold(Sim.JUMP, 80)
	check(p.glide == 0, "Holding the first jump does not glide")


func stance():
	var p = fresh()
	var q = s.players[1]
	stand(p, 500)
	stand(q, 700, 622, -1)
	hold(0, 1)
	hold(0, 60, Sim.DOWN)
	check(q.crouch and s.hurtbox(q).size.y == 32, "Stays down as long as Down is held")
	arm(p, 0)
	hold(Sim.FIRE, 20, Sim.DOWN)
	check(not q.alive, "A level shot still hits")
	p = fresh()
	q = s.players[1]
	stand(p, 500)
	stand(q, 1200)
	hold(Sim.RIGHT, 30)
	hold(Sim.RIGHT | Sim.DOWN)
	check(p.slide > 0 and not p.crouch, "A run still slides")
	hold(Sim.RIGHT | Sim.DOWN, 100)
	check(p.crouch and absf(p.v.x) < 1, "The slide ends in a crouch")
	hold(Sim.DOWN | Sim.LEFT)
	check(p.face == -1 and p.crouch, "It can turn round")
	# LB locks the face, on the ground and in the air. The dash is gone.
	p = fresh()
	stand(p, 500)
	stand(s.players[1], 1200)
	hold(Sim.DASH | Sim.LEFT, 30)
	check(p.face == 1 and p.v.x < -400, "Walks backwards")
	hold(Sim.DASH | Sim.LEFT | Sim.JUMP, 10)
	check(p.face == 1 and not p.ground, "Held LB keeps the face in a jump")
	hold(Sim.LEFT | Sim.JUMP)
	check(p.face == -1, "Letting go turns round")
	hold(Sim.DASH | Sim.RIGHT | Sim.JUMP)
	check(p.dash == 0 and not p.spent and p.face == -1, "A new press in the air does not dash")


# Down slides whenever the cat moves. A dive goes straight into a faster slide.
func slides():
	var p = fresh()
	stand(s.players[1], 1200)
	stand(p, 300)
	hold(Sim.DOWN, 5)
	check(p.crouch and p.slide <= 0, "Standing still, Down only ducks")
	hold(Sim.DOWN | Sim.RIGHT, 10)
	check(p.crouch and p.slide <= 0 and p.pos.x == 300, "A duck does not turn into a slide")
	for speed in [25, 100, 300, 470]:
		p = fresh()
		stand(p, 300)
		p.v.x = speed
		hold(Sim.DOWN)
		check(p.slide > 0 and p.v.x > 700, "Down slides at a speed of %d, stick released" % speed)
	var start = p.pos.x
	hold(Sim.DOWN, 20)
	hold(0, 20)
	var tap = p.pos.x - start
	check(p.slide <= 0, "A tap is a short slide")
	p = fresh()
	stand(p, 300)
	p.v.x = 470
	hold(Sim.DOWN, 120)
	check(p.pos.x - 300 > tap + 30 and p.crouch and absf(p.v.x) < 1, "Holding Down slides further, then stops")
	var flat = p.pos.x - 300
	hold(Sim.DOWN, 240)
	check(p.pos.x - 300 < flat + 1, "It never slides on for ever")
	# Down pressed in the air, held through the landing.
	p = fresh()
	stand(p, 300)
	hold(Sim.RIGHT, 30)
	hold(Sim.RIGHT | Sim.JUMP, 40)
	hold(Sim.RIGHT | Sim.JUMP | Sim.DOWN)
	check(not p.ground and p.slide <= 0, "Still in the air")
	var landed = 0
	for i in 60:
		hold(Sim.RIGHT | Sim.JUMP | Sim.DOWN)
		if p.ground:
			landed = i
			break
	check(landed > 0 and p.slide > 0 and p.v.x > 1100, "A dive lands in a slide, with speed from the fall")
	start = p.pos.x
	hold(Sim.RIGHT | Sim.DOWN, 120)
	check(p.pos.x - start > flat * 1.5, "And goes further")
	# Falling straight down stays put.
	p = fresh()
	stand(p, 300)
	p.pos.y -= 150
	p.last_pos = p.pos
	p.ground = false
	hold(Sim.DOWN, 60)
	check(p.ground and p.crouch and p.pos.x == 300, "A dive without a run only ducks")
	# Tapping again at once slides on without a new push.
	p = fresh()
	stand(p, 300)
	p.v.x = 470
	hold(Sim.DOWN, 5)
	hold(Sim.RIGHT, 30)
	var pace = p.v.x
	hold(Sim.RIGHT | Sim.DOWN)
	check(p.slide > 0 and p.v.x <= pace, "No push without a rest")
	# Jump leaves a slide, and Down with jump still drops when not sliding.
	p = fresh()
	stand(p, 300)
	p.v.x = 470
	hold(Sim.DOWN, 5)
	hold(Sim.DOWN | Sim.JUMP)
	check(not p.ground and p.v.y < 0 and p.v.x > 700, "Jump out of a slide with its speed")
	p = fresh()
	s.duel.toggle("Easy slide")
	stand(p, 300)
	p.v.x = 100
	hold(Sim.DOWN)
	check(p.slide <= 0, "The old slide needs a run and the stick")


func dive():
	var p = fresh()
	var q = s.players[1]
	stand(q, 640)
	arm(q, 0, 4)
	p.pos = Vector2(640, 500)
	p.last_pos = p.pos
	p.ground = false
	hold(Sim.DOWN, 20)
	check(q.limp and q.flop > 0 and q.gun == -1 and q.alive, "A dive leaves the victim limp and disarmed")
	check(s.loot.any(func(item): return item.gun == 0 and item.ammo == 4 and item.pos.distance_to(q.pos) < 70), "The gun lies beside it")
	p.pos.x = 200
	hold(0, 200)
	check(q.limp, "It stays down until it jumps")
	hold(0, 2, Sim.JUMP)
	check(not q.limp and q.rise > 0 and q.stomp_guard > 0.5, "A jump press gets up, safe for a moment")
	hold(0, 30)
	check(q.rise == 0, "Back in control")
	# Pressing during the first moment is remembered while it is held.
	s.duel.floor_cat(s, q)
	hold(0, 20, Sim.JUMP)
	check(q.limp, "Not before the delay")
	hold(0, 20, Sim.JUMP)
	check(not q.limp, "Held presses count")


func blade():
	for distance in [55, 64, 74, 90, 140]:
		for old in [false, true]:
			var p = fresh()
			if old:
				s.duel.toggle("Short blade")
			stand(p, 500)
			stand(s.players[1], 500 + distance)
			arm(p, Combat.BLADE)
			hold(Sim.FIRE, 20)
			var hit = not s.players[1].alive
			check(hit == (distance <= (140 if old else 66)), "Blade at %d, %s rules" % [distance, "old" if old else "new"])


func floors():
	var p = fresh()
	stand(p, 420)
	for i in 90:
		hold(Sim.DOWN | Sim.JUMP if i < 60 else 0)
		check(p.pos.y <= 622, "The street is solid")
	stand(p, 640, 242)
	hold(Sim.DOWN | Sim.JUMP, 10)
	check(p.pos.y > 242, "A ledge above it is not")


func places():
	for map in Sim.TRAINING:
		fresh(4, map)
		var plain = s.loot.filter(func(item): return not item.gold and item.gun != Combat.BOX)
		check(plain.size() >= 3 and plain.size() <= 7, "%s has %d weapons" % [Sim.NAMES[map], plain.size()])
		check(s.loot.filter(func(item): return item.gold).size() == 1, "One crown")
		for item in plain:
			var near = s.players.map(func(p): return p.pos.distance_to(item.pos + Vector2(0, 16))).min()
			check(near > 180, "%s: weapon %d from a start" % [Sim.NAMES[map], near])
			check(s.land_y(item.pos, item.pos + Vector2(0, 17)) == item.pos.y + 16, "%s: weapon stands on a floor" % Sim.NAMES[map])
			check(item.gun in s.Arenas.OWN[map], "Own weapons")
			check(s.refill_delay(item) == 10, "Ten seconds to refill")
		var keys = s.stations.keys()
		check(keys.size() == s.loot.size(), "Every place is found by its key")


func winning():
	var p = fresh()
	var q = s.players[1]
	s.kill(q)
	hold(0)
	check(not s.done and s.fuse > 1.6 and s.scores == [0, 0], "The word starts burning")
	hold(0, 195)
	check(not s.done, "Still burning")
	hold(0, 5)
	check(s.done and s.winner == 0 and s.scores == [1, 0], "Survived: one point")
	check(is_equal_approx(s.duel.result_time(s, 1.45, 0.85), 2.5), "Five seconds from the last kill to the next start")
	p = fresh()
	s.kill(s.players[1])
	hold(0, 100)
	s.kill(p)
	hold(0)
	check(s.done and s.winner == -1 and s.scores == [0, 0] and s.fuse == 0, "Died while it burned: nobody scores")


func meow():
	var p = fresh()
	var pitches = []
	for i in 14:
		s.tick([Sim.MEOW if i % 2 == 0 else 0, 0], DT)
		for e in s.events:
			if e[0] == "meow":
				pitches.append(snappedf(e[3], 0.01))
	check(pitches == [1.0, 1.06, 1.12, 1.18, 1.24, 1.3, 1.36], "Every press sings, each a little higher: %s" % [pitches])
	hold(0, 80)
	hold(Sim.MEOW)
	check(s.events[0][3] == 1.0, "A pause brings the voice back down")
	check(p.voice > 0, "The mouth is open")


func old_rules():
	var p = fresh()
	s.duel.active = false
	stand(p, 500)
	stand(s.players[1], 1200)
	arm(p, 0)
	hold(Sim.FIRE | Sim.UP)
	check(s.shots[0].v.x == 0 and absf(s.shots[0].v.y + 1100) < 1, "The master switch restores the old game")
	s.duel.active = true
	s.potato.active = true
	s.next(0)
	check(not s.duel.on("Glide"), "Hot Potato keeps its own rules")


func run():
	hands()
	throws()
	shooting()
	climbing()
	gliding()
	stance()
	slides()
	dive()
	blade()
	floors()
	places()
	winning()
	meow()
	old_rules()
	print("Duel rules: %d checks, %d failures" % [checks, failures])
	return failures
