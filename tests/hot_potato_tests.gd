extends "res://tests/fixtures/suite.gd"

const Sim = preload("res://code/gameplay/match.gd")
const Cues = preload("res://code/party_night/cues.gd")
const Scenario = preload("res://tests/fixtures/scenario.gd")


func start(count = 4, stage = 0):
	var s = Sim.new()
	s.potato.active = true
	s.combat.preview = true
	s.party.variant = s.party.Variant.CHAOS
	s.party.rules.Glitches = 1
	s.starter = 3
	s.start(count, 67, stage)
	return s


func place(p, x, to = -1):
	p.last_pos = Vector2(x, 500)
	p.pos = Vector2(to if to >= 0 else x, 500)


func contacts():
	var s = start()
	var h = s.potato
	var cats = s.players
	place(cats[0], 100, 440)
	place(cats[1], 350)
	place(cats[2], 290, 130)
	place(cats[3], 290, 130)
	h.advance(s)
	check(h.carrier == 2 and h.passes == 1 and h.ticks == 839, "Earliest sweep, tie by seat")
	place(cats[0], 300)
	place(cats[1], 800)
	place(cats[2], 300)
	place(cats[3], 900)
	for i in 55:
		h.advance(s)
	check(h.carrier == 2, "Overlapping pair stays locked")
	place(cats[0], 500)
	h.advance(s)
	place(cats[0], 300)
	h.advance(s)
	check(h.carrier == 0 and h.passes == 2, "Separate to return")
	for i in 47:
		place(cats[2], 500)
		h.advance(s)
	place(cats[2], 300)
	h.advance(s)
	check(h.carrier == 0, "48 tick return lock")
	place(cats[1], 300)
	h.ticks = 1
	h.advance(s)
	check(h.out == [0] and h.carrier == 1 and h.ticks == 840, "Expiry beats a tag")
	check(h.passes == 2 and h.locks.is_empty() and h.bursts == 1, "Only carrier bursts")
	h.ticks = 1
	s.kill(cats[1])
	h.advance(s)
	check(h.out == [0, 1] and h.carrier == 2 and h.ticks == 840, "Hazard before expiry")
	h.departed = 1 << 2
	s.tick([0, 0, 0, 0], DT)
	check(s.done and s.winner == 3 and h.out == [0, 1, 2], "Departure and winner")
	s.next()
	check(h.carrier == 1 and h.out.is_empty() and h.passes == 0, "Opening rotates")
	h.departed = 1 << 1
	s.tick([0, 0, 0, 0], DT)
	check(h.carrier == 2 and h.ticks == 840, "Dropped carrier resets fuse")
	for p in s.players:
		s.kill(p)
	s.tick([0, 0, 0, 0], DT)
	check(s.done and s.winner == -1 and s.scores == [0, 0, 0, 1], "Draw scores nothing")


func sounds():
	var h = start(2).potato
	var cues = Cues.new()
	var counts = {"wick":0, "last_tick":0, "handoff":0, "potato_pop":0}
	for tick in range(840, -1, -1):
		h.ticks = tick
		h.passes = int(tick <= 113)
		h.bursts = int(tick == 0)
		for sound in cues.sample(h):
			counts[sound] += 1
		check(cues.sample(h).is_empty(), "Duplicate sample")
	check(counts == {"wick":9, "last_tick":15, "handoff":1, "potato_pop":1}, "Accelerating ticks")
	h.ticks = 113
	h.passes = 0
	h.bursts = 0
	cues.sample(h)
	h.passes = 1
	h.bursts = 1
	check(cues.sample(h).is_empty(), "Old corrections cannot replay a chirp or burst")


func run():
	contacts()
	sounds()
	var s = start(2)
	for i in 839:
		s.tick([s.FIRE | s.GRAB | s.THROW, 0], DT)
	check(not s.done and s.potato.ticks == 1 and s.loot.is_empty(), "Full seven seconds")
	s.tick([0, 0], DT)
	check(s.done and s.scores == [0, 1], "Score once at zero")
	s.potato.active = false
	s.start(2, 1, 0)
	check(s.party.glitch != 0 and s.starter == 3, "Restore Chaos and starting gear")
	for level in 3:
		for stage in Scenario.stages(Sim.TRAINING):
			s = start(4, stage)
			var bots = Scenario.bots(4, stage * 10, level)
			for i in 2520:
				Scenario.step(s, bots)
				if s.done:
					break
			check(s.done and s.potato.out.size() >= 3, "Bounded chase %d/%d" % [stage, level])
			check(s.loot.is_empty() and s.shots.is_empty() and s.party.glitch == 0, "No weapons")
			check(s.players.all(func(p): return p.gun == -1 and p.charge == 0), "No kits or charge")
	print("Hot Potato checks ", checks)
	return failures
