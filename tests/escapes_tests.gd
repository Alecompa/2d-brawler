extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const DT = 1.0 / 120
const Clips = preload("res://tests/fixtures/escape_clips.gd")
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
		p.pos = Vector2(382 + p.id * 480, 632)
		p.home = p.pos
		p.last_pos = p.pos
		p.gun = gun if p.id == 0 else -1
		p.ammo = Sim.LOAD[gun] if p.id == 0 else 0
	return s


func launcher():
	var s = arena(C.ROCKET)
	var p = s.players[0]
	p.pos.y = 382
	p.ground = false
	p.v.y = 600
	s.tick([Sim.DOWN | Sim.FIRE, 0], DT)
	check(p.v.y < -900 and s.shots[0].v.y > 0 and p.ammo == 2, "Downward boost")
	for i in 35:
		s.tick([0, 0], DT)
	check(p.pos.y < 200 and p.alive, "Recoil saves a fall")
	s = arena(C.ROCKET)
	p = s.players[0]
	p.ammo = 1
	s.movement.toggle("Recoil")
	s.tick([Sim.FIRE, 0], DT)
	check(p.v.x == 0 and p.gun == C.ROCKET and p.ammo == 0, "Dry launcher stays equipped")
	s.tick([Sim.THROW, 0], DT)
	check(p.gun == -1 and s.shots.back().thrown, "Toss dry launcher")
	s = arena(C.ROCKET)
	p = s.players[0]
	s.move_player(p, Sim.FIRE, DT, true)
	check(p.v.x < 0 and p.ammo == 2 and s.shots.is_empty(), "Prediction only applies recoil")
	s.tick([0, 0], DT)
	p.cd = 0
	s.tick([Sim.FIRE, 0], DT)
	s.toggle_combat("Rocket")
	check(p.gun == -1 and s.shots.is_empty(), "Disable rocket mid-flight")


func ball():
	var s = arena(C.BALL)
	var p = s.players[0]
	var origin = p.pos
	s.tick([Sim.FIRE, 0], DT)
	s.tick([0, 0], DT)
	check(
		p.gun == -1 and s.shots[0].target == origin + Vector2(360, -22), "Target shown on release"
	)
	for i in 65:
		s.tick([0, 0], DT)
	check(s.shots[0].v == Vector2.ZERO and p.pos == origin, "Hold at marker")
	for i in 45:
		s.tick([0, 0], DT)
	check(p.pos == origin + Vector2(360, 0) and p.last_pos == p.pos, "Swap without smearing")
	check(
		s.loot.size() == 1 and s.loot[0].gun == C.BALL and s.loot[0].pos.x == origin.x,
		"One recoverable ball"
	)
	s = arena(C.BALL)
	p = s.players[0]
	s.tick([Sim.THROW, 0], DT)
	s.tick([0, 0], DT)
	s.kill(p)
	for i in 140:
		s.tick([0, 0], DT)
	check(
		p.pos == p.home and s.shots.is_empty() and s.loot.is_empty(), "No delayed swap on respawn"
	)
	s = arena(C.BALL)
	p = s.players[0]
	p.pos = Vector2(1260, 140)
	s.tick([Sim.RIGHT | Sim.UP | Sim.FIRE, 0], DT)
	s.tick([Sim.RIGHT | Sim.UP, 0], DT)
	check(s.shots[0].target == Vector2(1264, 100), "Marker clamps to playable bounds")
	s.toggle_combat("Ball")
	check(s.shots.is_empty(), "Disable ball mid-flight")
	s = arena(C.BALL)
	s.players[1].gun = C.BLADE
	s.players[1].ammo = 1
	s.players[1].pos.x = 800
	s.tick([Sim.FIRE, 0], DT)
	for i in 65:
		s.tick([0, 0], DT)
	s.tick([0, Sim.FIRE], DT)
	check(s.shots.is_empty() and s.players[0].pos == origin, "Katana cancels the destination")


func _initialize():
	launcher()
	ball()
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
		check(Clips.expected(s, name, seen), "Escape exchange " + name)
	print("Escape weapons: ", failures, " failures")
	quit(failures)
