extends "res://tests/fixtures/combat_drills.gd"

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	setup_match()
	run.call_deferred()


func run():
	game.set_physics_process(false)
	check(game.devices.is_empty(), "Title waits for input")
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_SPACE
	game._input(e)
	game.roster.rotation = [0, 7, Sim.LARGE]
	for level in 3:
		game.bots(1, level)
	game.sim.tune.Wins = 3
	game.launch()
	await process_frame
	await process_frame
	var s = game.sim
	check(game.devices == [-2, -3, -3, -3] and s.combat.preview, "Three preview bots")
	check(game.sim.tune.Wins == 3 and s.rotation == [0, 7, Sim.LARGE], "Quick match")
	game.lobby()
	while game.devices.size() > 1:
		game.bots(-1)
	for gun in DRILLS:
		drill(gun)
		var a = s.players[0]
		var b = s.players[1]
		check(s.map == Sim.TRAINING and a.gun == gun and s.practice, "Drill kit")
		var seen = []
		for i in 610:
			var bits = game.brains[1].controls(s, b, 1.0 / 120)
			var action = 0
			if gun == Sim.Combat.BOOMERANG:
				if i in [20, 200]:
					action = Sim.FIRE
				if i == 143:
					action = Sim.GRAB
			elif gun == Sim.Combat.ROCKET:
				if i in [20, 150, 300]:
					action = Sim.FIRE
			elif gun == Sim.Combat.BALL:
				if i == 20:
					action = Sim.FIRE
				if i == 255:
					action = Sim.LEFT | Sim.FIRE
			elif gun == Sim.Combat.MAGNET:
				if i < 26:
					action = Sim.RIGHT
				elif i == 100:
					action = Sim.FIRE
				elif i >= 112 and i < 151:
					action = Sim.LEFT
			elif gun == Sim.Combat.GRAVITY and i >= 82 and i < 177:
				action = Sim.FIRE
			elif gun == Sim.Combat.TUNA:
				if i == 20:
					action = Sim.FIRE
				if i == 144:
					action = Sim.JUMP
			elif gun == Sim.Combat.BUBBLE and i == 20:
				action = Sim.FIRE
			elif gun == Sim.Combat.LID and i == 190:
				action = Sim.FIRE
			s.tick([action, bits], 1.0 / 120)
			for event in s.events:
				seen.append(event[0])
		var checks = {
			Sim.Combat.BOOMERANG: "catch" in seen and seen.count("return") == 2,
			Sim.Combat.LID: "block" in seen,
			Sim.Combat.TUNA: "shock" in seen and "ko" in seen and a.alive,
			Sim.Combat.BUBBLE: seen.count("trap") >= 2 and "blop" in seen,
			Sim.Combat.ROCKET: "bonk" in seen and "detonate" in seen,
			Sim.Combat.MAGNET: "snatch" in seen and "fire" in seen,
			Sim.Combat.GRAVITY: "burst" in seen and "ko" in seen,
			Sim.Combat.BALL: seen.count("swap") == 2 and "bonk" in seen,
		}
		check(checks[gun], "Partner exchange %s" % str(seen))
		check(
			(
				(a.gun == gun and a.ammo > 0)
				if (
					gun
					in [Sim.Combat.MAGNET, Sim.Combat.GRAVITY, Sim.Combat.BUBBLE, Sim.Combat.TUNA]
				)
				else (a.gun == gun and a.ammo == Sim.LOAD[gun] and s.loot.is_empty())
			),
			"Drill rearm %d, got %d x %d. Events %s" % [gun, a.gun, a.ammo, str(seen)]
		)
		game.lobby()
		game.bots(-1)
		check(not s.practice and s.starter == -1, "Drill exits cleanly")
	for name in TRICKS:
		trick_drill(name)
		var seen = []
		for i in 310:
			var keys = 0
			if name == "catch" and i == 139:
				keys = Sim.GRAB
			if name == "catch" and i == 180:
				keys = Sim.THROW
			if name == "stomp":
				keys = Sim.JUMP if i < 50 else Sim.DOWN
			if name == "flop" and i >= 90 and i < 170:
				keys = Sim.DOWN | Sim.MEOW
			var partner = game.brains[1].controls(s, s.players[1], 1.0 / 120)
			s.tick([keys, partner], 1.0 / 120)
			for event in s.events:
				seen.append(event[0])
		var target = {"catch": "riposte", "stomp": "stomp", "flop": "spring", "lift": "crush"}
		check(target[name] in seen, "Trick partner %s %s" % [name, seen])
		if name == "flop":
			check("ko" not in seen and "fire" in seen, "Flop clears partner shot")
		s.elapsed = 3.5
		_physics_process(1.0 / 120)
		check(s.elapsed == 0 and s.players[0].alive and s.shots.is_empty(), "Drill resets")
		game.lobby()
		_physics_process(1.0 / 120)
		check(trick.is_empty() and not s.practice, "Trick cleanup")
		game.bots(-1)
	duel(Sim.Combat.MAGNET, Sim.Combat.GRAVITY)
	check(s.players[1].gun == Sim.Combat.GRAVITY and game.devices.size() == 2, "Custom duel starts")
	s.kill(s.players[0])
	_physics_process(1.0 / 120)
	check(
		s.players[0].alive and s.players[0].gun == Sim.Combat.MAGNET and s.shots.is_empty(),
		"KO restores selected pair"
	)
	game.lobby()
	_physics_process(1.0 / 120)
	check(pairing.is_empty() and not s.practice, "Duel cannot leak into lobby")
	game.bots(-1)
	game.roster.rotation = [0, 4, 8, 2, 9, 6, 12, 1, 17, 11, 7, Sim.Arenas.FREIGHT]
	game.sim.party.fixed_rounds = true
	for level in 3:
		game.bots(1, level)
	game.sim.tune.Wins = game.roster.rotation.size()
	game.launch()
	check(game.devices.size() == 4 and s.party.fixed_rounds and s.tune.Wins == 12, "Rotation settings")
	var stock = {}
	check(s.rotation.size() == 12, "Twelve weapon rotation stops")
	for i in s.rotation.size():
		for item in s.loot:
			if item.gun != Sim.Combat.BOX:
				stock[item.gun] = true
		check(s.map == s.rotation[i] and s.rotation.count(s.map) == 1, "Rotation map %d" % i)
		s.next()
	check(stock.size() == Sim.GUNS.size(), "All weapons appear on rotation %s" % [stock.keys()])
	game.lobby()
	while game.devices.size() > 1:
		game.bots(-1)
	game.toggle_device(-1)
	game.bots(1, 1)
	game.bots(1, 2)
	game.roster.rotation = [0]
	s.starter = 0
	game.launch()
	game.mode = "play"
	for down in [true, false]:
		for code in [KEY_S, KEY_E, KEY_APOSTROPHE]:
			var key = InputEventKey.new()
			key.physical_keycode = code
			key.keycode = code
			key.pressed = down
			Input.parse_input_event(key)
		Input.flush_buffered_events()
		game.step_game(1.0 / 120)
		if down:
			check(
				(
					game.devices == [-2, -1, -3, -3]
					and s.players[0].flop > 0
					and s.players[1].ammo == Sim.LOAD[0] - 1
				),
				"Two keyboards and two bots"
			)
	for sound in game.mixer.sounds.values():
		sound.stop()
	await create_timer(0.3).timeout
	print("Combat drill checks: ", failures, " failures")
	quit(1 if failures else 0)
