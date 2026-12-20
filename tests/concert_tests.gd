extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Score = preload("res://assets/maps/concert.gd")
const DT = 1.0 / 120
var s = Sim.new()
var failures = 0


func check(ok, msg):
	if not ok:
		failures += 1
		push_error(msg)


func start(toys, x, y):
	s.party.rules["Arena toys"] = toys
	s.start(1, 765, Sim.Arenas.CONCERT)
	var p = s.players[0]
	p.pos = Vector2(x, y)
	p.last_pos = p.pos
	p.ground = true
	return p


func step(n, keys = 0):
	for frame in n:
		s.tick([keys], DT)


func _initialize():
	s.lab = true
	s.practice = true
	var m = s.machines
	var p = start(true, 416, 480)
	step(180)
	check(p.pos.y == 480, "First three concert pulses must hold the speaker")
	step(30)
	check(p.ground and p.pos.y == 370 and s.floors[8][1] == 370, "Speaker crossover")
	var state = m.snapshot()
	for alpha in [0.0, 0.5, 1.0]:
		var y = p.last_pos.lerp(p.pos, alpha).y
		check(is_equal_approx(y, m.drawn_floor(s, 7, alpha)[1]), "Concert interpolation")
	step(30)
	check(p.ground and p.pos.y == 260 and s.floors[8][1] == 480, "First lift")
	step(240)
	check(p.ground and p.pos.y == 480 and s.floors[8][1] == 260, "Second lift")
	m.restore(s, state)
	check(s.floors[7][1] == 370 and s.floors[8][1] == 370, "Mid-stroke restore")
	for frame in 30:
		m.advance(s, DT, true)
	check(s.floors[7][1] == 260 and s.floors[8][1] == 480, "Guest prediction")
	p = start(false, 416, 480)
	step(240)
	check(p.pos.y == 480 and m.movers.is_empty(), "Static speaker with toys disabled")
	check(s.floors == Score.MAP, "Static geometry survives an active cycle")
	for frame in range(180, 240):
		p = start(true, 864, 260)
		step(frame)
		step(1, Sim.DOWN | Sim.JUMP)
		step(90)
		check(p.ground and p.pos.y == 620, "Descending speaker drop at tick %d" % frame)
	for toys in [false, true]:
		for seat in 4:
			var spawn = Score.MAP[seat]
			p = start(toys, (spawn[0] + spawn[2]) / 2, spawn[1])
			var keys = Sim.RIGHT if seat % 2 == 0 else Sim.LEFT
			step(32, keys)
			step(85, keys | Sim.JUMP)
			check(p.ground and p.pos.y == 348, "Crown from seat %d, toys %s, at %s" % [seat, toys, p.pos])
	print("Neon Concert: ", failures, " failures")
	quit(failures)
