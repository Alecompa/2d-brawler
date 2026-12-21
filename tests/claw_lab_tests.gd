extends SceneTree

const DT = 1.0 / 120
const Sim = preload("res://code/gameplay/match.gd")
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, msg):
	if not ok:
		push_error(msg)
		failures += 1


func exercise():
	var s = Sim.new()
	s.practice = true
	s.combat.preview = true
	s.dojo.active = true
	s.start(1, 2026, Sim.TRAINING)
	var p = s.players[0]
	check(s.bounds == Vector2(3840, 2160) and s.dojo.targets.size() == 22, "Course dimensions")
	check(s.machines.surfaces == s.floors and s.machines.movers.size() == 3, "Carriers")
	check(s.loot.size() == 18, "Expanded arsenal")
	s.tick([Sim.FIRE], DT)
	for i in 65:
		s.tick([0], DT)
	check(s.dojo.hits[0] == 1 and s.dojo.targets[1].cooldown > 0, "Opening shot")
	for i in 150:
		s.tick([0], DT)
	check(s.dojo.targets[1].cooldown == 0, "Target resets")
	var moving = s.dojo.targets.filter(func(t): return t.travel != Vector2.ZERO)[0]
	check(moving.pos != moving.origin, "Target travels")
	var round_hit = s.combat.projectile(s, p, Vector2(22000, 0), 1.0)
	round_hit.pos = moving.pos - Vector2(90, 0)
	s.tick([0], DT)
	check(moving.cooldown > 0 and s.dojo.hits[0] == 2, "Fast shot crosses moving plate")
	var packet = s.dojo.snapshot()
	check(s.dojo.valid_snapshot(packet, true), "Plate state is valid")
	check(not s.dojo.valid_snapshot(packet, false), "Reject plate state outside training")
	check(not s.dojo.valid_snapshot(packet.slice(0, 5), true), "Reject incomplete plate state")
	s.dojo.reset(true)
	s.dojo.restore(packet, s.machines.time)
	moving = s.dojo.targets[4]
	check(moving.cooldown > 0 and moving.owner == 0, "Restored moving plate")
	s.scenery.blast(s, moving.pos, 0)
	check(s.dojo.hits[0] == 2, "No double award while rearming")
	s.next(s.TRAINING)
	p = s.players[0]
	s.tick([0], DT)
	s.tick([Sim.DOWN | Sim.JUMP], DT)
	for i in 72:
		s.tick([0], DT)
	check(p.ground and p.pos.y == 514 * 4, "Drop directly to firing lane")
	s.tick([Sim.FIRE], DT)
	for i in 235:
		s.tick([0], DT)
	check(s.dojo.targets[15].cooldown > 0, "Blaster reaches far plate from spawn column")
	p.pos = Vector2(355, 514) * 4
	p.v = Vector2.ZERO
	for y in [476, 438]:
		for i in 100:
			s.tick([Sim.JUMP if i < 50 else 0], DT)
		check(p.ground and p.pos.y == y * 4, "Jump out of range via return step")
	s.next(s.TRAINING)
	var slot = s.machines.movers[1]
	var f = s.floors[slot]
	p = s.players[0]
	p.pos = Vector2(f[0] + 52, f[1])
	var initial = p.pos
	for i in 60:
		s.tick([0], DT)
	check(p.pos != initial and p.ground and p.pos.y == f[1], "Moving carrier transports a rider")
	for gun in Sim.GUNS.size():
		s.next(s.TRAINING)
		p = s.players[0]
		var item = s.loot[gun]
		p.pos = item.pos + Vector2(0, 16)
		s.tick([Sim.GRAB], DT)
		check(p.gun == gun and item.wait > 0, "Collect " + Sim.GUNS[gun])
		for i in 195:
			s.tick([Sim.FIRE if i < 50 else 0], DT)
		check(item.wait <= 0 and item.gun == gun, "Same station refills " + Sim.GUNS[gun])
		check(not s.done and s.scores == [0], "No match points")
	s.combat.preview = false
	s.next(s.TRAINING)
	check(s.fixed_count == 10, "Original set")
	s.next(0)
	check(s.dojo.targets.is_empty() and s.bounds == s.Arenas.SIZES[0], "Exit clears lab")


func range_navigation():
	var s = Sim.new()
	s.practice = true
	s.combat.preview = true
	s.dojo.active = true
	for x in [80, 480, 880]:
		for level in 3:
			var bot = preload("res://code/gameplay/bot.gd").new(32 + level)
			bot.level = level
			s.start(2, 986, Sim.TRAINING)
			var p = s.players[1]
			p.pos = Vector2(x, 514) * 4
			for i in 1800:
				s.tick([0, bot.controls(s, p, DT)], DT)
				if p.gun >= 0:
					break
			check(p.gun >= 0, "Bot %d from %d at %s cannot reach armory" % [level, x, p.pos / 4])


func press(g, code, pad = false):
	var e
	if pad:
		e = InputEventJoypadButton.new()
		e.button_index = code
		e.device = 5
	else:
		e = InputEventKey.new()
		e.keycode = code
	e.pressed = true
	g._input(e)


func run():
	exercise()
	range_navigation()
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://claw-nav-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	g.quick_claw = true
	g.roster.home.go(g, "input")
	press(g, KEY_1)
	check(g.mode == "play" and g.devices == [-2], "Launch into the course with WASD")
	var s = g.sim
	press(g, KEY_ESCAPE)
	press(g, KEY_DOWN)
	press(g, KEY_RIGHT)
	press(g, JOY_BUTTON_DPAD_RIGHT, true)
	check(g.paused and s.players[0].gun == 2, "Pad cycles weapons")
	press(g, JOY_BUTTON_DPAD_LEFT, true)
	check(s.players[0].gun == 1, "Equip in place")
	press(g, KEY_DOWN)
	press(g, KEY_DOWN)
	press(g, KEY_RIGHT)
	check(g.paused and s.players.size() == 2 and s.players[0].gun == 1, "Solo dummy")
	var rival = s.players[1]
	var player = s.players[0]
	player.gun = s.Combat.MAGNET
	player.ammo = 3
	player.pos = rival.pos - Vector2(70, 0)
	for i in 32:
		s.tick([Sim.FIRE], DT)
	check(player.gun == 0 and rival.gun < 0, "Magnet steals from a dummy")
	press(g, KEY_RIGHT)
	press(g, KEY_ESCAPE)
	var thrown = false
	for i in 205:
		g.step_game(DT)
		thrown = thrown or s.shots.any(func(shot): return shot.thrown and shot.owner == 1)
	check(thrown, "Practice partner pitches a real weapon")
	press(g, KEY_F8)
	press(g, KEY_F9)
	check(s.players[0].gun == 1 and not s.elapsed, "Reset and cycle weapon")
	g.lobby()
	check(g.devices == [-2] and s.players.size() == 1 and not s.dojo.partner, "Restore solo")
	g.roster.home.go(g, "lobby")
	g.toggle_device(-1)
	g.bots(1)
	g.bots(1)
	g.train()
	for i in 720:
		g.step_game(DT)
	check(g.mode == "play" and s.players.size() == 4 and s.scores == [0, 0, 0, 0], "Four seats")
	g.lobby()
	g.net.role = "host"
	g.train()
	check(s.dojo.active and s.bounds == Vector2(3840, 2160), "Host geometry")
	g.net.role = "local"
	g.free()
	print("Claw Lab training: ", failures, " failures")
	quit(failures)
