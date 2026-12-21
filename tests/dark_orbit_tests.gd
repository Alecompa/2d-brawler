extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const Orbit = preload("res://code/gameplay/dark_orbit.gd")
const Clip = preload("res://tests/fixtures/dark_clip.gd")
const DT = 1.0 / 120
var s = Sim.new()
var failures = 0


func check(ok, label):
	if not ok:
		failures += 1
		push_error(label)


func place(side, time):
	s.start(1, 707, Maps.DARK)
	s.machines.time = time
	var p = s.players[0]
	p.pos = Orbit.target(side)
	p.last_pos = p.pos
	return p


func _initialize():
	s.practice = true
	var m = s.machines
	for side in 2:
		var id = 9 + side
		var second = side * 9.0
		var p = place(side, second + 3.0 - DT)
		var data = m.snapshot().duplicate(true)
		m.advance(s, DT, true)
		check(p.alive and m.missing(id), "Guest predicts collapse, host owns KO")
		m.restore(s, data)
		p.ground = true
		s.tick([0], DT)
		check(not p.alive and m.missing(id), "Restored impact knocks rider out")
		check(not m.surfaces.has(s.floors[id]) and not m.missing(19 - id), "Only struck deck falls")
		p = place(side, second + 2.7 - DT)
		p.pos = Orbit.position(side, 0.3) + Vector2(0, 20)
		p.ground = false
		s.tick([0], DT)
		check(not p.alive and not m.missing(id), "Airborne cat hit before touchdown")
		p = place(side, second + 1.5)
		for tick in 195:
			s.tick([Orbit.evade(s, p)], DT)
		check(p.alive and p.ground and m.on_floor(p.pos, s.floors[side]), "Bot reaches fixed pad")
	# Fast machinery can cross an impact between ticks.
	var rider = place(0, 2.991)
	s.party.glitch = 5
	s.tick([0], DT)
	check(not rider.alive and m.missing(9), "Overclocked impact")
	s.party.glitch = 0
	s.start(2, 707, Maps.DARK)
	Clip.setup(s)
	for tick in 1080:
		s.tick(Clip.controls(s, tick), DT)
		if tick == 358:
			check(s.players[0].alive and not m.missing(9), "Deck safe through warning")
		if tick == 359:
			check(not s.players[0].alive and m.missing(9), "First impact at three seconds")
		if tick == 509:
			check(m.missing(9) and m.missing(10) and s.players[1].alive, "Both bridges gone")
		if tick == 850:
			check(not m.missing(9) and m.missing(10), "West bridge repaired first")
	check(Clip.passed(s), "Clip demonstrates escape and both repairs")
	s.party.rules["Arena toys"] = false
	var cat = place(0, 0)
	for tick in 1080:
		s.tick([0], DT)
	check(cat.alive and m.timers.is_empty() and m.surfaces.size() == 11, "Disabled toys")
	print("Dark Orbit: ", failures, " failures")
	quit(failures)
