extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const Clips = preload("res://tests/fixtures/gear_clips.gd")
const DT = 1.0 / 120
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func arena(gun):
	var s = Sim.new()
	s.combat.preview = true
	s.practice = true
	s.start(2, 73, Sim.TRAINING)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	for p in s.players:
		p.pos = Vector2(220 + p.id * 450, 632)
		p.home = p.pos
		p.last_pos = p.pos
		p.gun = gun if p.id == 0 else 0
		p.ammo = Sim.LOAD[p.gun]
	return s


func charge():
	for button in [Sim.THROW, Sim.FIRE]:
		for ticks in [1, 48, 100]:
			var s = arena(C.BALL)
			var p = s.players[0]
			for i in ticks:
				s.tick([button, 0], DT)
			check(s.shots.is_empty() and p.wind > 0 and p.gun == C.BALL, "Hold before launch")
			var marker = C.Escapes.destination(s, C.Gear.center(p), p.aim, p.wind)
			s.tick([0, 0], DT)
			var d = marker.x - p.pos.x
			check(
				d == 360 if ticks == 1 else d == 720 if ticks == 100 else d > 360 and d < 720,
				"Charge range"
			)
			check(
				s.shots.size() == 1 and s.shots[0].target == marker and p.wind == 0 and p.gun < 0,
				"Release matches marker"
			)
	var s = arena(C.BALL)
	for i in 85:
		s.tick([Sim.UP | Sim.THROW, 0], DT)
	var p = s.players[0]
	var last_pin = C.Escapes.destination(s, C.Gear.center(p), p.aim, p.wind)
	s.tick([0, 0], DT)
	check(s.shots[0].target == last_pin and last_pin.x == p.pos.x, "Keep last shown aim on release")
	s = arena(C.BALL)
	for i in 35:
		s.tick([Sim.FIRE, 0], DT)
	s.tick([Sim.GRAB, 0], DT)
	s.tick([0, 0], DT)
	check(s.players[0].wind == 0 and s.shots.is_empty(), "Drop cancels throw")


func magnet():
	var s = arena(C.MAGNET)
	var a = s.players[0]
	var b = s.players[1]
	b.pos.x = 321
	b.ammo = 4
	for i in 23:
		s.tick([0, 0], DT)
	check(a.wind > 0 and b.gun == 0 and a.ammo == 3, "Wait for contact, no charge spent")
	b.pos.x = 390
	s.tick([0, 0], DT)
	check(a.wind == 0 and b.gun == 0 and a.ammo == 3, "Escape cancels coil")
	b.pos.x = 321
	for i in 24:
		s.tick([0, 0], DT)
	check(
		b.gun == -1 and b.ammo == 0 and a.gun == 0 and a.ammo == 4, "Steal exact remaining rounds"
	)
	check(
		s.loot.size() == 1 and s.loot[0].gun == C.MAGNET and s.loot[0].ammo == 2, "Drop one magnet"
	)
	check(s.party.stats[0][2] == 1 and s.party.stats[0][0] == 1, "Credit one attack and steal")
	s = arena(C.MAGNET)
	a = s.players[0]
	b = s.players[1]
	b.gun = 2
	var bomb = s.combat.projectile(s, b, Vector2.ZERO, 0.5)
	bomb.pos.x = 320
	b.gun = 0
	s.tick([Sim.FIRE, 0], DT)
	check(
		(
			a.gun == C.MAGNET
			and b.gun == 0
			and bomb.pos.x < 320
			and bomb.owner == 1
			and bomb.life < 0.5
		),
		"Bomb intercept keeps fuse and owner"
	)
	s = arena(C.MAGNET)
	b = s.players[1]
	b.pos.x = 310
	b.guard = 0.1
	s.tick([Sim.FIRE, 0], DT)
	check(b.gun == 0 and s.players[0].ammo == 3, "Guard prevents theft without spending ammo")
	s = arena(C.MAGNET)
	b = s.players[1]
	s.tick([Sim.FIRE, 0], DT)
	check(b.gun == 0, "No long range theft")
	b.pos.x = 120
	for gun in [C.BAT, 1, C.TUNA]:
		b.gun = gun
		C.Gear.magnet(s, s.players[0])
		check(b.gun == gun, "Nonmetal gear stays in hand")
	b.gun = 0
	C.Gear.magnet(s, s.players[0], C.Gear.LATCH_TIME)
	check(b.gun == -1, "Close theft behind shooter")
	s = arena(C.MAGNET)
	a = s.players[0]
	b = s.players[1]
	b.pos.x = 305
	b.gun = 2
	var tossed = s.combat.projectile(s, b, Vector2.RIGHT * 750, 1.25)
	tossed.thrown = true
	tossed.ammo = 2
	tossed.pos.x = 135
	b.gun = C.STICKY
	var sticky = s.combat.projectile(s, b, Vector2.RIGHT * 400, 0.7)
	var attached = s.combat.projectile(s, b, Vector2.ZERO, 0.4)
	attached.stuck = 1
	C.Gear.magnet(s, a)
	check(
		tossed.has("reel") and tossed.v.x > 0 and tossed.ammo == 2 and tossed.thrown,
		"Thrown bomb drawn from behind"
	)
	check(
		sticky.has("reel") and sticky.v.x < 0 and sticky.owner == 1 and not attached.has("reel"),
		"Free sticky drawn, attached sticky stays"
	)
	check(b.gun == C.STICKY and a.gun == C.MAGNET, "Nearby bombs prevent theft")
	s = arena(C.MAGNET)
	s.move_player(s.players[0], Sim.FIRE, DT, true)
	check(s.players[1].gun == 0 and s.loot.is_empty(), "Prediction cannot disarm another seat")


func gravity():
	var s = arena(C.GRAVITY)
	var a = s.players[0]
	var b = s.players[1]
	b.pos.x = 463
	var initial = b.pos.x
	var bullet = s.combat.projectile(s, b, Vector2.LEFT * 1100, 0.5)
	s.combat.loose(s, Vector2(350, 616), 3, 2)
	var station = {pos = Vector2(360, 616), fixed = true, ammo = 8, gun = 0, wait = 0.0}
	s.loot.append(station)
	for i in 35:
		s.tick([Sim.FIRE, 0], DT)
	check(
		b.pos.x < initial and bullet.get("field", -1) == 0 and bullet.owner == 1,
		"Pull rival and suspend incoming fire"
	)
	check(s.loot[0].pos.x < 335 and station.pos.x == 360, "Only loose gear moves")
	b.pos.x = 860
	b.v = Vector2.ZERO
	s.tick([0, 0], DT)
	check(
		bullet.owner == 0 and bullet.v.x > 0 and not bullet.has("field"),
		"Transfer bullet on release"
	)
	check(
		s.shots.size() == 2 and s.shots[1].thrown and s.shots[1].ammo == 2 and s.loot.size() == 1,
		"Throw gear once"
	)
	check(a.ammo == 0 and a.wind == 0, "One charge spent")
	s = arena(C.GRAVITY)
	bullet = s.combat.projectile(s, s.players[1], Vector2.LEFT * 800, 1)
	bullet.pos.x = 380
	s.tick([Sim.FIRE, 0], DT)
	s.toggle_combat("Gravity")
	s.tick([0, 0], DT)
	check(
		not bullet.has("field") and bullet.owner == 1 and bullet.v.x < 0,
		"Cancelled charge releases original shot"
	)
	s = arena(C.GRAVITY)
	b = s.players[1]
	b.pos = Vector2(148, 632)
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	check(b.v.x == 0 and b.slam == 0, "Rear flank stays open")


func _initialize():
	charge()
	magnet()
	gravity()
	for name in Clips.TICKS:
		var s = Sim.new()
		Clips.stage(s, name)
		var seen = []
		for i in Clips.TICKS[name]:
			if s.done:
				break
			s.tick(Clips.controls(name, i), DT)
			for event in s.events:
				seen.append(event[0] + str(event[2]))
		check(Clips.expected(s, name, seen), name)
	print("Stolen gear: ", failures, " failures")
	quit(failures)
