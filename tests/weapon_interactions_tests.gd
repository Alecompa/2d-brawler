extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const DT = 1.0 / 120
const PROJECTILES = [
	0, 1, 2, 3, C.DOUBLE, C.RICO, C.STICKY, C.BOOMERANG, C.LID, C.ROCKET, C.BALL, C.TUNA, C.BUBBLE
]
var failures = 0
var checks = 0
var s
var a
var b


func check(ok, label):
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func setup(first, second, gap = 250):
	s = Sim.new()
	s.combat.preview = true
	s.start(2, 73, Sim.TRAINING)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	a = s.players[0]
	b = s.players[1]
	for p in s.players:
		p.pos = Vector2(420 + p.id * gap, 632)
		p.last_pos = p.pos
		p.home = p.pos
		p.gun = first if p.id == 0 else second
		p.ammo = Sim.LOAD[p.gun]
		p.face = 1 - 2 * p.id
		p.aim = Vector2(p.face, 0)


func inbound(gun, x = 60):
	var shot = s.combat.projectile(s, b, Vector2.LEFT * 800, 1)
	shot.gun = gun
	shot.pos = C.Gear.center(a) + Vector2(x, 0)
	shot.last_pos = shot.pos
	if gun in [C.LID, C.BOOMERANG]:
		shot.thrown = true
		shot.ammo = 1
	if gun == C.BOOMERANG:
		C.ReturnFire.cast(s, shot)
	if gun == C.BALL:
		C.Escapes.aim_ball(s, shot, Vector2.LEFT)
	return shot


func redirects():
	for gun in PROJECTILES:
		for weapon in [C.BAT, C.BLADE]:
			setup(weapon, gun)
			var shot = inbound(gun)
			s.combat.fire(s, a)
			s.combat.melee(s, a)
			if weapon == C.BLADE:
				check(
					s.shots.has(shot) == (gun in [2, C.STICKY, C.BOOMERANG, C.LID]),
					"Cut " + Sim.GUNS[gun]
				)
			else:
				check(
					shot.v.x > 0 and shot.owner == (1 if gun == C.BALL else 0),
					"Redirect " + Sim.GUNS[gun]
				)
				if gun == C.BALL:
					check(
						shot.target.x > shot.pos.x,
						"Ball keeps the original link and changes destination"
					)
	for weapon in [C.BLADE, C.BAT]:
		setup(weapon, C.BOOMERANG)
		var blade = inbound(C.BOOMERANG)
		blade.banks = 1
		blade.pause = 0
		s.combat.fire(s, a)
		s.combat.melee(s, a)
		check(
			s.shots.size() == 1 and blade.owner == (0 if weapon == C.BAT else 1),
			"Return leg conservation"
		)
		setup(weapon, C.TUNA)
		var fish = inbound(C.TUNA)
		fish.banks = 8
		fish.pos.y = 632
		fish.offset = fish.pos.x
		fish.v = Vector2.ZERO
		fish.life = 0.01
		s.combat.fire(s, a)
		s.combat.melee(s, a)
		if weapon == C.BAT:
			check(
				fish.banks == 0 and fish.v.y < 0 and fish.owner == 0 and fish.life > 1,
				"Lift an armed fish off the deck"
			)
		else:
			check(s.shots.is_empty(), "Cut an armed fish")


func fields():
	for gun in PROJECTILES:
		for x in [-60, 80, 480]:
			setup(C.GRAVITY, gun)
			a.wind = 1.0
			var shot = inbound(gun, x)
			C.Gear.attract(s, a, DT)
			var eligible = x == 80 and gun in [0, 1, 3, C.DOUBLE, C.RICO]
			check(shot.has("field") == eligible, "Field %s at %s" % [Sim.GUNS[gun], x])
			C.Gear.release(s, a)
			check(
				not shot.has("field") and shot.owner == (0 if eligible else 1),
				"Owner after release"
			)
	setup(C.GRAVITY, C.GRAVITY, 210)
	a.wind = 1.0
	b.wind = 1.0
	for i in 8:
		inbound(0, 100)
	C.Gear.attract(s, a, DT)
	C.Gear.attract(s, b, DT)
	check(s.shots.filter(func(k): return k.field == 0).size() == 6, "Capacity, rival takes two")
	C.Gear.release(s, a)
	check(s.shots.filter(func(k): return k.has("field")).size() == 2, "Competing field ownership")
	for reason in ["trap", "disarm", "ko"]:
		setup(C.GRAVITY, C.MAGNET, 90)
		a.wind = 0.5
		var shot = inbound(0)
		C.Gear.attract(s, a, DT)
		match reason:
			"trap":
				C.Hazards.trap(s, a)
			"disarm":
				C.Gear.magnet(s, b, C.Gear.LATCH_TIME)
			"ko":
				s.kill(a)
		check(
			not C.Gear.suspend(s, shot, DT) and shot.owner == 1 and not shot.has("field"),
			"Cancel on " + reason
		)
	setup(C.GRAVITY, C.STICKY)
	s.combat.loose(s, C.Gear.center(a) + Vector2(75, 0), 0, 3)
	var sticky = inbound(C.STICKY)
	sticky.pickup = s.loot[0]
	sticky.stuck = C.SURFACE
	C.Gear.release(s, a)
	check(s.loot.size() == 1 and is_same(sticky.pickup, s.loot[0]), "Fused loot stays attached")


func ownership():
	for gun in Sim.GUNS.size():
		setup(C.MAGNET, gun, 90)
		for tick in 24:
			s.tick([0, 0], DT)
		var taken = gun not in [1, C.BAT, C.MAGNET, C.TUNA]
		check(
			(b.gun == -1) == taken and a.ammo == (Sim.LOAD[gun] if taken else 3),
			"Passive vs " + Sim.GUNS[gun]
		)
	setup(C.MAGNET, 0, 110)
	b.ammo = 0
	s.tick([Sim.FIRE, 0], DT)
	check(a.ammo == 3 and b.gun == 0, "Ignore empties, no manual pulse")
	setup(C.MAGNET, 2, 95)
	s.tick([0, Sim.THROW], DT)
	check(b.gun == -1 and a.gun == C.MAGNET and s.shots[0].has("reel"), "Throw beats passive steal")
	setup(C.MAGNET, 0, 95)
	var live = inbound(2)
	for i in 72:
		b.pos.x = 900
		s.tick([0, 0], DT)
	check(
		a.ammo == 2 and live.owner == 1 and live.life < 0.5, "One draw per bomb even after recovery"
	)
	setup(C.MAGNET, 0, 98)
	var caught = inbound(C.LID, 98)
	caught.owner = 0
	s.tick([0, Sim.GRAB], DT)
	check(
		b.gun == C.LID and a.gun == C.MAGNET and s.shots.is_empty() and s.loot.size() == 1,
		"Catch wins the tick"
	)
	setup(C.HOOK, C.MAGNET, 105)
	s.combat.loose(s, Vector2(549, 610), 3, 2)
	var stuck = inbound(C.STICKY)
	stuck.stuck = C.SURFACE
	stuck.pickup = s.loot[0]
	s.tick([Sim.FIRE, 0], DT)
	for tick in 23:
		s.tick([0, 0], DT)
	check(
		# The grapple never runs out, so the stolen hook keeps its full load.
		b.gun == C.HOOK and b.ammo == Sim.LOAD[C.HOOK] and a.gun == -1 and s.loot.size() == 2,
		"Grapple resolves once before steal"
	)
	check(stuck.has("pickup") and is_same(stuck.pickup, s.loot[0]), "Hook keeps loose attachment")
	setup(C.MAGNET, 0, 42)
	s.tick([0, Sim.GRAB], DT)
	check(b.gun == C.MAGNET and a.gun == -1 and s.loot.size() == 1, "Manual steal before pulse")


func shells():
	for gun in [
		0,
		1,
		3,
		C.DOUBLE,
		C.RICO,
		C.BUBBLE,
		C.BOOMERANG,
		C.LID,
		C.BAT,
		C.BLADE,
		C.ROCKET,
		2,
		C.STICKY
	]:
		setup(gun, 0, 68)
		C.Hazards.trap(s, b)
		s.combat.fire(s, a)
		if gun in [2, C.STICKY]:
			s.shots[0].life = 0.001
		for i in 22:
			s.tick([0, 0], DT)
		var explosive = gun in [C.ROCKET, 2, C.STICKY]
		check(b.bubble == 0 and b.alive != explosive, "Shell vs " + Sim.GUNS[gun])
		if gun in [C.BOOMERANG, C.LID]:
			check(s.loot.size() == 1 and s.loot[0].gun == gun, "Physical drop after shell")
	setup(C.BALL, 0)
	s.combat.fire(s, a)
	var target = s.shots[0].target
	C.Hazards.trap(s, a)
	for i in 110:
		s.tick([0, 0], DT)
	check(a.bubble > 0 and a.pos.x == target.x and s.loot.size() == 1, "Warp carries active shell")
	a.pos.y = 122
	s.tick([0, 0], DT)
	check(a.pos.y == 122, "Ceiling")
	s.next(1)
	a = s.players[0]
	a.pos = Vector2(640, 621)
	C.Hazards.trap(s, a)
	for i in 5:
		s.tick([Sim.JUMP if i % 2 == 0 else 0, 0], DT)
	check(a.bubble == 0 and not a.ground, "Escape over pit remains airborne")


func floors():
	setup(C.TUNA, C.TUNA)
	s.tick([Sim.FIRE, Sim.FIRE], DT)
	for i in 185:
		s.tick([0, 0], DT)
	check(s.done and s.winner == -1 and s.scores == [0, 0], "Simultaneous discharge draw")
	s.next(3)
	a = s.players[0]
	b = s.players[1]
	var shot = inbound(C.TUNA)
	shot.banks = 7
	shot.offset = 60
	shot.life = 0.9
	shot.v = Vector2.ZERO
	s.machines.advance(s, 0.25)
	C.Hazards.conduct(s, shot)
	check(shot.pos == Vector2(s.floors[6][0] + 60, s.floors[6][1]), "Moving anchor")
	s.kill(b)
	shot.life = 0
	a.pos = shot.pos
	a.ground = true
	C.Hazards.conduct(s, shot)
	check(not a.alive, "Dead thrower cannot cancel charge")
	for mode in ["jump", "bubble", "dash", "warp", "other deck"]:
		setup(C.TUNA, C.BALL)
		var fish = inbound(C.TUNA)
		fish.banks = 8
		fish.offset = 400
		fish.life = 0
		if mode == "bubble":
			C.Hazards.trap(s, a)
		elif mode == "warp":
			a.gun = C.BALL
			s.combat.fire(s, a)
			var ball = s.shots.back()
			ball.target = Vector2(600, 194)
			ball.life = 0
			C.Escapes.ball_step(s, ball, DT)
		elif mode == "jump":
			s.move_player(a, Sim.JUMP, DT)
		elif mode == "dash":
			s.move_player(a, Sim.DASH | Sim.RIGHT, DT)
		else:
			a.pos = Vector2(600, 216)
		var safe = not a.ground or mode == "other deck"
		C.Hazards.conduct(s, fish)
		check(a.alive == safe and not b.alive, "Shock checks actual contact during " + mode)
	s.next(0)
	check(
		s.shots.is_empty() and s.players.all(func(p): return p.bubble == 0 and p.alive),
		"Round cleanup"
	)


func clips():
	const Clips = preload("res://tests/fixtures/matchup_clips.gd")
	for name in Clips.TICKS:
		s = Sim.new()
		Clips.stage(s, name)
		var seen = []
		for i in Clips.TICKS[name]:
			if s.done:
				break
			s.tick(Clips.controls(name, i), DT)
			for event in s.events:
				seen.append(event[0] + str(event[2]))
		check(Clips.expected(s, name, seen), name)


func _initialize():
	clips()
	redirects()
	fields()
	ownership()
	shells()
	floors()
	print("Interaction checks: ", checks, ", ", failures, " failures")
	quit(failures)
