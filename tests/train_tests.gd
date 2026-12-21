extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const Framing = preload("res://code/rendering/framing.gd")
const Clip = preload("res://tests/fixtures/train_clip.gd")
const DT = 1.0 / 120
var s = Sim.new()
var failures = 0


func check(ok, msg):
	if not ok:
		failures += 1
		push_error(msg)


func stage(t):
	s.start(1, 773, Sim.Arenas.TRAIN)
	s.machines.time = t
	var p = s.players[0]
	p.pos = Vector2(960, 736)
	p.last_pos = p.pos
	p.ground = true
	return p


func step(n, keys = 0):
	for i in n:
		s.tick([keys], DT)


func _initialize():
	s.lab = true
	s.practice = true
	for toys in [false, true]:
		s.party.rules["Arena toys"] = toys
		for seat in 4:
			var runner = stage(0)
			var floor_data = s.floors[seat]
			runner.pos = Vector2((floor_data[0] + floor_data[2]) / 2, floor_data[1])
			var run = Sim.RIGHT if seat % 2 == 0 else Sim.LEFT
			if seat >= 2:
				step(1, run | Sim.DOWN | Sim.JUMP)
			# Run until the cat reaches the crown, allowing for the run-up.
			for frame in 140:
				step(1, run)
				if runner.ground and absf(runner.pos.x - 960) < 12:
					break
			check(runner.ground and runner.pos.distance_to(Vector2(960, 736)) < 18,
				"Train crown from seat %d, toys %s, at %s" % [seat, toys, runner.pos])
		for direction in [-1, 1]:
			var rider = stage(0)
			rider.pos.x = 960 + direction * 690
			for i in 75:
				step(1, Sim.LEFT if direction < 0 else Sim.RIGHT)
				if not rider.alive:
					break
			check(not rider.alive and rider.pos.y >= 948 and rider.pos.y < 961,
				"Rail knockout at either end, toys %s, at %s" % [toys, rider.pos])
	for d in [1, -1]:
		var crossing = 4.0 if d == 1 else 10.0
		var p = stage(crossing - DT)
		step(1)
		check(p.warp > 0 and p.v.x * d > 800, "Standing rider knocked in sweep direction")
		p.pos = Vector2(960, 736)
		p.v = Vector2.ZERO
		step(1)
		check(p.v.x == 0, "One contact per sweep")
		p = stage(crossing - 0.18)
		p.v.x = -470 * d
		step(30, (Sim.LEFT if d > 0 else Sim.RIGHT) | Sim.DOWN)
		check(p.warp == 0 and p.pos.y == 736, "Slide under the sign")
		p = stage(crossing - 0.30)
		var brain = Brain.new(232)
		var keys = brain.controls(s, p, DT)
		check(keys == (Sim.DOWN | Sim.JUMP), "Bot sees approaching sign")
		step(40, keys)
		check(p.warp == 0 and p.pos.y == 884, "Drop to walkway")
	s.party.rules["Arena toys"] = false
	var rider = stage(4.0)
	step(1)
	check(rider.warp == 0 and rider.v.x == 0, "Disabled signs cannot hit")
	s.lab = false
	s.practice = false
	s.party.rules["Arena toys"] = true
	s.start(2, 707, Sim.Arenas.TRAIN)
	s.loot.clear()
	s.stations.clear()
	s.fixed_count = 0
	Clip.setup(s)
	var cam = Framing.new()
	cam.update(s, DT, 4, false)
	var initial = cam.zoom
	var left = cam.center.x
	var right = cam.center.x
	var wide = initial
	var avoided = true
	var knocked = false
	var slid = false
	for i in 720:
		s.tick(Clip.controls(s, i), DT)
		if not s.done:
			cam.update(s, DT, 4, false)
			left = minf(left, cam.center.x)
			right = maxf(right, cam.center.x)
			wide = minf(wide, cam.zoom)
		avoided = avoided and s.players[1].warp <= 0
		knocked = knocked or s.players[0].warp > 0
		slid = slid or s.players[1].slide > 0
	print("Train follow x ", left, " to ", right, " zoom ", initial, " to ", wide)
	check(initial > 1 and initial - wide > 0.2, "Close start opens up on separation")
	check(left < 190 and right > 300, "Camera follows chase in both directions")
	cam.dynamic = false
	cam.update(s, DT, 4, false)
	check(cam.offset == Vector2.ZERO and is_equal_approx(cam.zoom, 2.0 / 3), "Full train option")
	check(knocked and slid and avoided and Clip.passed(s), "Clip demonstrates a slide and rail knockout")
	print("Midnight Express: ", failures, " failures")
	quit(failures)
