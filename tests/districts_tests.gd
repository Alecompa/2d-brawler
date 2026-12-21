extends SceneTree

const FloodClip = preload("res://tests/fixtures/flood_clip.gd")
const Sim = preload("res://code/gameplay/match.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const Rules = preload("res://code/gameplay/districts.gd")
const DT = 1.0 / 120
var s = Sim.new()
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func begin(id, a, b):
	s.start(2, 707, id)
	s.players[0].pos = a
	s.players[1].pos = b
	return s.players[0]


func step(frames, a = 0, b = 0):
	for i in frames:
		s.tick([a, b, 0, 0], DT)


# Follow the permanent stairways using only run and jump. Walk towards
# the lip before takeoff, then brake over the middle of the next ledge.
func jump_to(target, mirror):
	var p = s.players[0]
	var x = 1280 - target if mirror else target
	for tick in 135:
		var dx = x - p.pos.x
		var stick = dx - p.v.x * absf(p.v.x) / 7800
		var keys = (Sim.RIGHT if stick > 0 else Sim.LEFT) if absf(stick) > 4 else 0
		if tick >= 12:
			keys |= Sim.JUMP
		step(1, keys)
		if tick > 12 and p.ground:
			return


func crown_routes():
	for toys in [false, true]:
		s.party.rules["Arena toys"] = toys
		for id in range(Maps.SKYHOOK, Maps.TRAINING):
			for seat in 4:
				s.start(4, 707, id)
				var p = s.players[0]
				p.pos = s.players[seat].home
				var mirror = seat % 2 == 1
				if id == Maps.SKYHOOK and seat >= 2:
					jump_to(140, mirror)
				if id == Maps.SKYHOOK or seat < 2:
					jump_to(420 if id in [Maps.RAIN, Maps.ERUPTION, Maps.DARK] else 342, mirror)
				jump_to(640, mirror)
				check(absf(p.pos.x - 640) < 70 and p.ground and p.pos.y == s.floors[Maps.EXTRA[id][0]][1],
					"Crown map %d seat %d toys %s landing %s" % [id, seat, toys, p.pos])


func drowning():
	s.party.rules["Arena toys"] = true
	var p = begin(Maps.FLOOD, Vector2(380, 648), Vector2(1180, 428))
	s.machines.time = 3.0
	check(is_equal_approx(s.machines.gravity(s, 380, 600), 0.43), "Canal buoyancy")
	check(s.machines.gravity(s, 380, 380) == 1, "Normal gravity above water")
	step(299)
	check(p.alive and p.submerged > 2.48, "One tick of breath left")
	step(1)
	check(not p.alive, "Drown after 300 uninterrupted ticks")
	step(100)
	check(p.alive and p.submerged == 0, "Respawn with full air")
	p.pos = Vector2(380, 648)
	s.machines.time = 3.0
	step(1)
	for i in 55:
		step(1, Rules.evade(s, p))
	check(p.pos.y < 443 and p.submerged == 0, "Bot holds jump to clear water")
	p.pos = Vector2(380, 648)
	p.submerged = 2.49
	Rules.breathe(s, p, 0.02, true)
	check(p.alive, "Client predicts air loss without a speculative KO")
	s.party.rules["Arena toys"] = false
	step(1)
	check(p.alive and p.submerged == 0, "Static layout clears air debt")
	s.party.rules["Arena toys"] = true
	s.start(2, 707, Maps.FLOOD)
	FloodClip.setup(s)
	var drowned = false
	for i in 720:
		s.tick(FloodClip.controls(s, i), DT)
		drowned = drowned or not s.players[0].alive
	check(drowned and FloodClip.passed(s), "Clip demonstrates escape and KO")


func _initialize():
	s.practice = true
	var m = s.machines
	var p = begin(Maps.SKYHOOK, Vector2(364, 392), Vector2(1040, 392))
	step(218)
	var data = m.snapshot().duplicate(true)
	var x = p.pos.x
	step(142)
	check(absf(p.pos.x - 916) < 0.1 and p.ground, "Girder carries to east dock")
	step(360)
	check(absf(p.pos.x - 364) < 0.1 and p.ground, "Girder returns to west dock")
	m.restore(s, data)
	check(absf(s.floors[5][0] + 88 - x) < 0.1, "Restore girder in transit")

	p = begin(Maps.HARBOUR, Vector2(640, 540), Vector2(600, 540))
	step(75)
	check(m.timers.size() == 1 and Rules.evade(s, p) & Sim.JUMP, "Shared floe warning")
	step(80)
	check(m.missing(6) and p.pos.y == 656, "Floe drops to ice shelf")
	data = m.snapshot().duplicate(true)
	step(500)
	check(not m.missing(6), "Ice refreezes")
	m.restore(s, data)
	check(not m.surfaces.has(s.floors[6]), "Restored floe stays broken")

	p = begin(Maps.STORM, Vector2(460, 448), Vector2(810, 448))
	step(328)
	step(40, 0, Sim.JUMP)
	check(p.warp > 0 and p.v.x < 0 and s.players[1].warp <= 0, "Rod shocks only grounded cats")
	p = begin(Maps.STORM, Vector2(290, 448), Vector2(990, 448))
	step(365)
	check(p.warp <= 0 and s.players[1].warp <= 0, "Ceramic edges insulated")

	p = begin(Maps.FLOOD, Vector2(640, 468), Vector2(380, 568))
	step(270)
	check(m.missing(5) and m.missing(7) and not m.missing(6), "Rising tide removes lower tier")
	step(150)
	check(m.missing(6) and p.pos.y == 648 and p.ground, "High tide leaves recovery route")
	step(240)
	check(m.missing(5) and not m.missing(6), "Ebb restores upper tier first")
	step(140)
	check(m.timers.is_empty() and m.surfaces.size() == s.floors.size(), "Ebb clears all grates")

	s.party.rules["Arena toys"] = false
	for id in range(Maps.SKYHOOK, Maps.FLOOD + 1):
		s.start(2, 707, id)
		step(420)
		check(s.floors == Maps.MAPS[id] and m.timers.is_empty(), "Static stage %d" % id)
	drowning()
	crown_routes()
	print("Skyhook, Harbour, Storm and Flood: ", failures, " failures")
	quit(failures)
