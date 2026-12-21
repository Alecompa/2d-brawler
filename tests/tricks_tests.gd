extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Clips = preload("res://tests/fixtures/trick_clips.gd")
const DT = 1.0 / 120
var failures = 0
var checks = 0


func check(ok, label):
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func scenario(name, disabled = ""):
	var s = Sim.new()
	Clips.stage(s, name)
	if disabled == "preview":
		s.combat.preview = false
	elif disabled:
		s.movement.toggle(disabled)
	var seen = []
	var coil = false
	for i in Clips.TICKS[name]:
		if s.done:
			break
		s.tick(Clips.controls(name, i), DT)
		coil = coil or s.players[0].wind > 0
		for e in s.events:
			seen.append(e[0] + str(e[2]))
			if e[0] == "stomp":
				check(s.players[1].stun > 0 and s.players[0].v.y < -600, "Stomp launch and stun")
			if e[0] == "riposte":
				check(
					(
						abs(s.shots[0].v.x) > s.combat.values["Throw speed"] * 1.4
						and not s.players[0].perfect
					),
					"Spend one faster throw"
				)
	if disabled == "":
		check(Clips.expected(s, name, seen), name)
		if name.begins_with("coil"):
			check(coil, "Coil winds in " + name)
	return seen


func restrictions():
	var s = Sim.new()
	Clips.stage(s, "fake-out")
	var p = s.players[0]
	p.v.x = 390
	var start = p.pos.x
	for i in 30:
		s.tick([Sim.DOWN | Sim.MEOW | Sim.FIRE | Sim.THROW, 0], DT)
	check(
		p.flop > 0 and s.shots.is_empty() and p.voice == 0 and p.pos.x > start,
		"Slide silently without firing"
	)
	check(s.hurtbox(p).size.y == 18, "Low profile")
	s.tick([Sim.JUMP | Sim.FIRE, 0], DT)
	check(
		p.flop == 0 and p.rise > 0 and p.v.y < 0 and s.shots.is_empty(),
		"Spring recovery blocks shot"
	)
	for i in 25:
		s.tick([Sim.FIRE, 0], DT)
	check(s.shots.size() == 1, "Fire after recovery")
	Clips.stage(s, "head-stomp")
	p = s.players[0]
	var q = s.players[1]
	q.gun = 0
	q.ammo = 3
	for i in 2:
		p.ground = false
		p.pos = q.pos - Vector2(0, 51)
		p.v = Vector2(0, 600)
		s.tick([Sim.DOWN, 0], DT)
		check((p.v.y < 0) == (i == 0), "No chain stun")
	s.tick([0, Sim.JUMP | Sim.FIRE], DT)
	check(q.stun > 0 and q.ground and q.ammo == 3, "Stun locks inputs")
	s.next(0)
	for cat in s.players:
		check(
			(
				cat.stun == 0
				and cat.rise == 0
				and cat.flop == 0
				and not cat.perfect
				and cat.magnet_target == -1
			),
			"Round reset"
		)
	Clips.stage(s, "lift-press")
	p = s.players[0]
	p.pos.x = 120
	p.pos.y = 622
	s.machines.restore(s, [0.0, [0.0, 0.0], 0.0, {}])
	for i in 410:
		s.tick([0, 0], DT)
	check(p.alive and p.pos.y == 222 and s.machines.operators[0] == 0, "Safe ascent and operator")


func _initialize():
	for name in Clips.TICKS:
		scenario(name)
	for spec in [
		["late-catch", "Perfect", "perfect0"],
		["head-stomp", "Stomp", "stomp0"],
		["fake-out", "Flop", "flop0"],
		["lift-press", "Crush", "crush1"]
	]:
		for mode in [spec[1], "preview"]:
			check(spec[2] not in scenario(spec[0], mode), "Disabled " + spec[0] + " " + mode)
	restrictions()
	print("Cat trick checks: ", checks, ", ", failures, " failures")
	quit(int(failures > 0))
