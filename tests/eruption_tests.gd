extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Maps = preload("res://assets/maps/arenas.gd")
const Lava = preload("res://code/gameplay/eruption.gd")
const Clip = preload("res://tests/fixtures/eruption_clip.gd")
const DT = 1.0 / 120
var s = Sim.new()
var failures = 0


func check(ok, label):
	if not ok:
		failures += 1
		push_error(label)


func place(pos, toys = true):
	s.practice = true
	s.party.rules["Arena toys"] = toys
	s.start(1, 707, Maps.ERUPTION)
	var p = s.players[0]
	p.pos = pos
	p.last_pos = pos
	return p


func salvo(wave, side):
	var target = Lava.point(wave, wave.flight, side) + Vector2(0, Lava.RADIUS)
	var p = place(target)
	var m = s.machines
	m.time = (wave.start + wave.flight - 1) * DT
	var snapshot = m.snapshot().duplicate(true)
	Lava.interact(s, p, true)
	check(p.alive, "Client never confirms a lava kill")
	Lava.interact(s, p, false)
	check(not p.alive, "Descending blob burns a stationary cat")
	p = place(target)
	m.restore(s, snapshot)
	s.tick([0], DT)
	check(not p.alive, "Restored impact burns on the host")
	p = place(target)
	m.time = (wave.start + wave.flight + Lava.SPLASH - 1) * DT
	p.pos.x += 40
	Lava.interact(s, p, false)
	check(not p.alive, "Pool edges remain hot until the final tick")
	p = place(target)
	m.time = (wave.start + wave.flight + Lava.SPLASH) * DT
	Lava.interact(s, p, false)
	check(p.alive, "Cooled ledge is safe")
	p = place(target, false)
	m.time = (wave.start + wave.flight) * DT
	Lava.interact(s, p, false)
	check(p.alive, "Disabled toys never burn")
	p = place(target)
	for frame in 540:
		s.tick([Lava.evade(s, p)], DT)
		if not p.alive:
			check(false, "Bot failed to leave %s on frame %d" % [target, frame])
			break


func _initialize():
	for wave in Lava.WAVES:
		for side in 2:
			salvo(wave, side)
	s.start(2, 707, Maps.ERUPTION)
	Clip.setup(s)
	var hit = false
	for frame in 720:
		s.tick(Clip.controls(s, frame), DT)
		hit = hit or not s.players[1].alive
		if frame == 395:
			check(s.players[0].pos.y == 334, "Rider reaches the rim")
	check(hit and Clip.passed(s), "Eruption clip shows both the hit and safe ride")
	print("Eruption Pit: ", failures, " failures")
	quit(failures)
