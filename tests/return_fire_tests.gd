extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
var failures = 0
var s = Sim.new()
var a
var b


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func setup(gun, rival = -1, distance = 620):
	s = Sim.new()
	s.combat.preview = true
	s.start(2, 6, Sim.TRAINING)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	a = s.players[0]
	b = s.players[1]
	a.pos = Vector2(320, 632)
	b.pos = a.pos + Vector2(distance, 0)
	a.gun = gun
	a.ammo = Sim.LOAD[gun]
	b.gun = rival
	b.ammo = 0 if rival < 0 else Sim.LOAD[rival]


func frames(count):
	for i in count:
		s.tick([0, 0], DT)


func rack():
	s.start(2, 1, Sim.TRAINING)
	check(s.combat.gun_count() == 10 and not s.combat.available(C.BOOMERANG), "Opt in only")
	check(s.combat.cycle(C.BOOMERANG) == 0, "Default rack wraps at Grapple")
	s.combat.preview = true
	s.start(2, 1, Sim.TRAINING)
	for gun in Sim.GUNS.size():
		check(
			s.loot.any(func(item): return item.gun == gun), "Training still stocks " + Sim.GUNS[gun]
		)
	var featured = []
	for map in Sim.TRAINING:
		s.start(4, 1, map)
		for n in 12:
			if n:
				s.next(map)
			var ledge = s.Arenas.EXTRA[map][0]
			var crown = s.stations[ledge]
			var specials = s.loot.filter(func(item): return item.gun >= C.BOOMERANG)
			check(specials.size() <= (2 if map == Sim.Arenas.FREIGHT else 1), "Sparse opening")
			for item in specials:
				check(item.gold or (map == Sim.Arenas.FREIGHT and item.ledge == 5), "Contested loot")
				if item.gun != C.BOX and item.gun not in featured:
					featured.append(item.gun)
			var pool = s.Arenas.POOLS.get(map, [0, 1, 2, 7])
			for i in 4:
				check(s.stations[i].gun in pool, "Local spawn pool")
				check(s.stations[i].gun == s.stations[i ^ 1].gun, "Opposite seats match")
			for item in s.loot:
				s.refill(item)
				if map == Sim.Arenas.FREIGHT and item.ledge in [4, 5]:
					check(item.gun == C.BOX, "Freight keeps shipping")
				elif item == crown:
					check(item.gun in s.Arenas.PRIZES[map], "Regular crown on refill")
				else:
					check(item.gun in pool, "Local refill")
	check(featured.size() == 8, "All eight additions rotate on contested ledges")
	s.starter = C.BOOMERANG
	s.start(2, 1, 0)
	s.tick([Sim.FIRE, 0], DT)
	s.toggle_combat("Boomerang")
	check(
		s.starter == -1 and s.players[1].gun == -1 and s.shots.is_empty(),
		"Disable drops the kit and clears projectiles"
	)
	check(s.loot.all(func(item): return item.gun != C.BOOMERANG), "Toggle cleans dispensers")
	s.toggle_combat("Lid")
	s.toggle_combat("Rocket")
	s.toggle_combat("Ball")
	s.toggle_combat("Magnet")
	s.toggle_combat("Gravity")
	s.toggle_combat("Tuna")
	s.toggle_combat("Bubble")
	s.party.variant = s.party.Variant.ARMS_RACE
	s.scores[0] = 10
	s.next(0)
	check(
		s.players[0].gun == 0 and s.loot.all(func(item): return item.gun < 10),
		"Arms Race skips disabled weapons"
	)


func blade():
	setup(C.BOOMERANG)
	s.party.glitch = 2
	var predicted = a.duplicate(true)
	s.move_player(predicted, Sim.FIRE, DT, true)
	s.move_player(predicted, 0, DT, true)
	check(predicted.gun == -1 and s.shots.is_empty(), "Prediction does not duplicate blade")
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	check(s.events.any(func(e): return e[0] == "blade"), "Launch cue")
	check(
		a.gun == -1 and s.shots.size() == 1 and s.shots[0].ammo == 1,
		"One physical blade even under Infinite Ammo"
	)
	frames(63)
	check(s.shots[0].banks == 1 and s.shots[0].v == Vector2.ZERO, "Readable pause at turn")
	check(is_equal_approx(s.shots[0].pos.x, 760.0), "Exact turn point")
	frames(59)
	s.tick([Sim.GRAB, 0], DT)
	frames(10)
	check(
		a.alive and a.gun == C.BOOMERANG and a.ammo == 1 and s.shots.is_empty(),
		"Owner can catch the return"
	)
	setup(C.BOOMERANG)
	s.tick([Sim.THROW, 0], DT)
	frames(140)
	check(
		not a.alive and s.party.stats[0][7] == 1 and s.loot.size() == 1,
		"Ignored return hits owner and leaves one pickup"
	)
	setup(C.BOOMERANG)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	a.pos.x += 120
	a.pos.y -= 190
	a.ground = false
	a.v.y = -150
	frames(70)
	a.pos.x = 160
	frames(80)
	check(a.alive and s.loot.size() == 1 and s.shots.is_empty(), "Missed blade becomes a pickup")
	check(abs(s.loot[0].pos.x - 320) < 0.1, "Return targets launch point")
	setup(C.BOOMERANG, 0, 180)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	frames(13)
	s.tick([0, Sim.GRAB], DT)
	frames(15)
	check(
		b.alive and b.gun == C.BOOMERANG and s.loot.size() == 1 and s.loot[0].gun == 0,
		"Rival swaps held weapon for blade"
	)
	s.tick([0, Sim.FIRE], DT)
	frames(30)
	check(not a.alive and s.scores == [0, 1], "Rival gains kill credit")
	setup(C.BOOMERANG, C.BAT, 240)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	frames(21)
	s.tick([0, Sim.FIRE], DT)
	frames(2)
	check(s.shots[0].owner == 1 and s.shots[0].v.x < 0, "Bat recasts from contact")
	frames(30)
	check(not a.alive and s.party.stats[1][3] == 1, "Bat return gets credit")


func charge():
	for key in [Sim.FIRE, Sim.THROW]:
		for ticks in [1, 8, 42, 84, 120]:
			setup(C.BOOMERANG)
			for i in ticks:
				s.tick([key, 0], DT)
			check(a.gun == C.BOOMERANG and s.shots.is_empty(), "Hold without auto-firing")
			var wind = minf(1, ticks * DT / 0.7)
			var scale = 1.0 + clampf((wind - 0.15) / 0.85, 0, 1)
			var marker = C.ReturnFire.endpoint(s, a.pos - Vector2(0, 22), a.aim, a.wind)
			s.tick([0, 0], DT)
			check(s.shots.size() == 1 and a.gun == -1 and a.wind == 0, "One release")
			var shot = s.shots[0]
			check(shot.turn.is_equal_approx(marker), "Marker agrees with actual turn")
			check(is_equal_approx(shot.turn.x - shot.home.x, 440.0 * scale), "Same ramp as Ball")
	setup(C.BOOMERANG)
	for i in 90:
		s.tick([Sim.FIRE | Sim.UP, 0], DT)
	s.tick([0, 0], DT)
	check(s.shots[0].turn.is_equal_approx(Vector2(320, 0)), "Ceiling limits charge")
	setup(C.BOOMERANG)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([Sim.GRAB, 0], DT)
	check(a.wind == 0 and s.shots.is_empty() and a.gun == -1, "Drop cancels charge")


func ownership():
	setup(C.BOOMERANG)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	frames(65)
	a.pos.x = 710
	b.pos.x = 710
	s.tick([Sim.GRAB, Sim.GRAB], DT)
	check(a.gun == C.BOOMERANG and b.gun < 0 and s.shots.is_empty(), "Tied catch uses seat order")
	b.pos.x = 940
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	check(s.shots.size() == 1, "Can relaunch the same blade")
	s.next(Sim.TRAINING)
	check(s.shots.is_empty() and s.loot.size() == s.fixed_count, "Reset clears old blade")
	setup(C.BOOMERANG)
	s.practice = true
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	a.pos.y = s.bounds.y + 90
	a.home = Vector2(70, 632)
	frames(1)
	check(not a.alive and s.shots.size() == 1, "Blade survives owner fall")
	frames(140)
	check(a.gun < 0 and s.loot.size() == 1 and s.shots.is_empty(), "One drop after owner fall")
	setup(C.BOOMERANG)
	a.pos.x = 16
	a.face = -1
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	frames(5)
	check(a.alive and s.shots[0].pos.x == 0, "Point blank turn still gives warning")
	s.tick([Sim.GRAB, 0], DT)
	check(a.gun == C.BOOMERANG and s.shots.is_empty(), "Can catch at wall")
	setup(C.BOOMERANG, -1, 180)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	frames(20)
	b.slide = 0.2
	frames(9)
	check(b.alive and s.shots[0].pos.x > b.pos.x, "Slide under outward pass")


func shield():
	setup(0, C.LID, 300)
	for i in 3:
		s.tick([Sim.FIRE, 0], DT)
		frames(35)
		check(b.alive and b.gun == C.LID and s.shots.is_empty(), "Repeated frontal block")
	b.face = 1
	s.tick([Sim.FIRE, 0], DT)
	frames(36)
	check(not b.alive, "Rear vulnerable")
	setup(0, C.LID, 300)
	var shot = s.combat.projectile(s, a, Vector2.DOWN * 1100, 1.0)
	shot.pos = b.pos - Vector2(0, 104)
	frames(12)
	check(not b.alive, "Overhead vulnerable")
	setup(C.BOOMERANG, C.LID, 200)
	s.tick([Sim.FIRE, 0], DT)
	frames(35)
	check(b.alive and s.loot.size() == 1 and s.loot[0].gun == C.BOOMERANG, "Lid grounds the blade")
	setup(C.LID, -1, 240)
	s.tick([Sim.FIRE, 0], DT)
	check(
		a.gun == -1 and s.events.any(func(e): return e[0] == "lid"), "Launching removes protection"
	)
	frames(17)
	s.tick([0, Sim.GRAB], DT)
	frames(9)
	check(b.alive and b.gun == C.LID, "Rival catches the lid")
	s.tick([0, Sim.THROW], DT)
	frames(28)
	check(not a.alive and b.gun == -1 and s.loot.size() == 1, "Rival throws it back")


func bots():
	setup(C.BOOMERANG, -1, 200)
	a.perfect = true
	var counter = Brain.new(8)
	s.tick([counter.decide(s, a), 0], DT)
	s.tick([counter.decide(s, a), 0], DT)
	check(s.shots.size() == 1 and s.shots[0].v.length() > 1200, "Bot releases perfect return")
	for gun in [C.BOOMERANG, C.LID]:
		for level in 3:
			setup(gun, -1, 275)
			var brain = Brain.new(45)
			brain.level = level
			brain.age = 4
			brain.dodge = 5
			var acted = false
			for i in 30:
				if brain.plan(s, a) & Sim.FIRE:
					acted = true
					break
			check(acted, "Bot uses " + Sim.GUNS[gun])
	setup(0, C.LID, 100)
	s.tick([Sim.FIRE, 0], DT)
	check(Brain.new(9).defend(s, b) == Sim.LEFT, "Turn lid towards shot")
	setup(C.BOOMERANG)
	s.tick([Sim.FIRE, 0], DT)
	frames(120)
	check(Brain.new(8).defend(s, a) & Sim.GRAB, "Fierce catches its own return")


func _initialize():
	rack()
	charge()
	blade()
	ownership()
	shield()
	bots()
	print("Return fire: ", failures, " failures")
	quit(1 if failures else 0)
