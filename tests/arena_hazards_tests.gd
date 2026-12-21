extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const Clips = preload("res://tests/fixtures/hazard_clips.gd")
const DT = 1.0 / 120
var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func clips():
	for name in Clips.TICKS:
		var s = Sim.new()
		Clips.stage(s, name)
		var seen = []
		for i in Clips.TICKS[name]:
			if s.done:
				break
			s.tick(Clips.controls(name, i), DT)
			for e in s.events:
				seen.append(e[0] + str(e[2]))
				if e[0] == "blop" and name == "bubble-risk":
					check(i < 120, "Shot frees a third cat before timeout")
				if e[0] == "blop" and name == "bubble-counter":
					check(i == 145, "Burst on third press")
				if e[0] == "blop" and name == "bubble-action":
					check(i > 245, "Full duration without taps")
				if name == "magnet-wood" and e[0] == "boom":
					check(absf(e[1].x - 480) < 10, "Rear bomb drawn in")
		check(Clips.expected(s, name, seen), name)


func circuits():
	var s = Sim.new()
	Clips.stage(s, "tuna-action")
	var p = s.players[0]
	var shot = s.combat.projectile(s, p, Vector2.DOWN * 400, 1)
	shot.pos = Vector2(490, 309)
	s.tick([0, 0], DT)
	check(shot.banks == 3 and C.Hazards.circuit(s, shot).size() == 1, "Only struck deck is live")
	s.machines.timers[3] = 0.5
	s.machines.rebuild(s)
	check(C.Hazards.circuit(s, shot).size() == 1, "Broken branch disconnected")
	s.machines.timers[2] = 0.5
	s.machines.rebuild(s)
	check(C.Hazards.conduct(s, shot), "Lost anchor cancels charge")
	s.next(Sim.Arenas.SHRINE)
	p = s.players[0]
	p.gun = C.TUNA
	shot = s.combat.projectile(s, p, Vector2.DOWN * 400, 1)
	shot.pos = Vector2(544, 222)
	check(s.projectile(shot, DT) and shot.banks == 0, "Wood insulates")


func bubble():
	var s = Sim.new()
	Clips.stage(s, "bubble-action")
	var p = s.players[1]
	var start = p.pos.y
	C.Hazards.trap(s, p)
	for i in 45:
		s.tick([0, Sim.JUMP | Sim.FIRE | Sim.THROW], DT)
	check(
		p.wiggles == 1 and p.pos.y < start and s.shots.is_empty() and p.gun == 0,
		"Held jump counts once, no shooting or throwing"
	)
	s.toggle_combat("Bubble")
	check(
		p.bubble == 0 and p.wiggles == 0 and s.players[0].gun == -1, "Disable frees trapped seats"
	)
	s.toggle_combat("Bubble")
	C.Hazards.trap(s, p)
	s.kill(p)
	check(not p.alive and p.bubble == 0, "KO clears bubble")
	Clips.stage(s, "bubble-action")
	p = s.players[1]
	p.gun = C.LID
	for i in 100:
		s.tick([Sim.FIRE if i == 0 else 0, 0], DT)
	check(p.bubble == 0 and s.shots.is_empty(), "Lid blocks a bubble")


func expansion():
	var s = Sim.new()
	s.practice = true
	s.combat.preview = true
	s.start(1, 73, Sim.Arenas.FLOOD)
	s.machines.time = 3.2
	var p = s.players[0]
	p.pos = Vector2(640, 648)
	p.gun = C.TUNA
	var shot = s.combat.projectile(s, p, Vector2.ZERO, 1)
	s.projectile(shot, DT)
	check(is_equal_approx(shot.v.y, 1250 * DT * 0.43), "Submerged Tuna uses canal gravity")
	C.Hazards.trap(s, p)
	p.submerged = 2.49
	s.tick([0], DT)
	s.tick([0], DT)
	check(not p.alive and p.bubble == 0, "A bubble does not pause drowning")
	s.next(Sim.Arenas.FLOOD)
	s.machines.time = 3.2
	p = s.players[0]
	p.pos = Vector2(640, 466)
	p.submerged = 1.0
	C.Hazards.trap(s, p)
	for i in 3:
		s.tick([0], DT)
	check(p.alive and p.bubble > 0 and p.submerged == 0, "Surfacing in a bubble restores air")
	s.next(Sim.Arenas.ERUPTION)
	s.machines.time = 3.6
	p = s.players[0]
	p.pos = Vector2(480, 308)
	C.Hazards.trap(s, p)
	s.tick([0], DT)
	check(not p.alive and p.bubble == 0, "A lava splash burns through a bubble")
	s.next(Sim.Arenas.CONCERT)
	s.machines.time = 5.0
	p = s.players[0]
	p.pos = Vector2(280, 620)
	C.Hazards.trap(s, p)
	s.tick([0], DT)
	check(not p.alive and p.bubble == 0, "DJ flames burn through a bubble")


func crowns():
	for map in Sim.TRAINING:
		var s = Sim.new()
		s.combat.preview = true
		s.start(2, 73, map)
		for round_index in 6:
			if round_index > 0:
				s.next(map)
			var crown = s.stations[Sim.Arenas.EXTRA[map][0]]
			var expected = round_index % 3 == 1 and map in [Sim.Arenas.SHRINE, Sim.Arenas.ORBIT, Sim.Arenas.DARK]
			var cannons = s.loot.filter(func(item): return item.gun == C.GRAVITY)
			check(cannons.size() == int(expected), "No extra cannons")
			if expected:
				check(crown.gun == C.GRAVITY and crown.ammo == 1, "High crown only, one shot")
				s.refill(crown)
				check(crown.gun != C.GRAVITY, "Normal prize returns")


func _initialize():
	clips()
	circuits()
	bubble()
	expansion()
	crowns()
	print("Arena hazards: ", failures, " failures")
	quit(failures)
