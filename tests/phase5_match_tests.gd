extends "res://tools/phase5_match.gd"

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	super()
	run.call_deferred()


func run():
	game.set_physics_process(false)
	check(game.devices.is_empty() and waiting, "Title waits for input")
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_SPACE
	game._input(e)
	await process_frame
	await process_frame
	var s = game.sim
	check(game.devices == [-2, -3, -3, -3] and s.combat.preview, "Three preview bots")
	check(game.sim.tune.Wins == 3 and s.rotation == [0, 7, Sim.LARGE], "Quick match")
	game.lobby()
	while game.devices.size() > 1:
		game.bots(-1)
	for gun in [Sim.Combat.BOOMERANG, Sim.Combat.LID]:
		drill(gun)
		var a = s.players[0]
		var b = s.players[1]
		check(s.map == Sim.TRAINING and a.gun == gun and s.practice, "Drill kit")
		var seen = []
		for i in 480:
			var bits = game.brains[1].controls(s, b, 1.0 / 120)
			var action = 0
			if gun == Sim.Combat.BOOMERANG:
				if i in [20, 200]:
					action = Sim.FIRE
				if i == 143:
					action = Sim.GRAB
			elif i == 190:
				action = Sim.FIRE
			s.tick([action, bits], 1.0 / 120)
			for event in s.events:
				seen.append(event[0])
		check(
			(
				("catch" in seen and seen.count("return") == 2)
				if gun == Sim.Combat.BOOMERANG
				else "block" in seen
			),
			"Partner exchange %s" % str(seen)
		)
		check(a.gun == gun and a.ammo == 1 and s.loot.is_empty(), "Drill rearm")
		game.lobby()
		game.bots(-1)
		check(not s.practice and s.starter == -1, "Drill exits cleanly")
	for sound in game.mixer.sounds.values():
		sound.stop()
	await create_timer(0.3).timeout
	print("Phase 5 launch checks: ", failures, " failures")
	quit(1 if failures else 0)
