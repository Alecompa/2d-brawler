extends "res://tools/phase7_match.gd"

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
	game.muted = true
	var join = InputEventKey.new()
	join.pressed = true
	join.keycode = KEY_SPACE
	game._input(join)
	await process_frame
	await process_frame
	var s = game.sim
	check(game.devices == [-2, -3, -3, -3], "Tour has one human and three bots")
	check(s.party.fixed_rounds and s.tune.Wins == Maps.TRAINING - Maps.TRAIN, "Tour covers every new layout")
	check(s.map == Maps.TRAIN and game.camera.dynamic, "Follow the train fighters")
	for stage in range(Maps.TRAIN, Maps.TRAINING):
		check(s.map == stage, "Tour visits layout %d" % stage)
		s.next()
	game.lobby()
	while game.devices.size() > 1:
		game.bots(-1)
	for arena in ARENAS:
		var flag = "--" + arena
		options = [flag]
		waiting = true
		await process_frame
		await process_frame
		var stage = ARENAS[arena]
		check(s.map == stage and s.lab and s.machines.enabled, "Solo shortcut " + flag)
		if stage == Maps.TRAIN:
			check(game.camera.dynamic, "Train shortcut starts in follow mode")
		var home = s.players[0].pos
		s.tick([s.RIGHT], 1.0 / 120)
		game.restart_round(stage)
		check(s.players[0].pos == home and s.machines.time == 0, "Lab reset " + flag)
		if stage == Maps.FREIGHT:
			check(s.players[0].gun == s.Combat.BOOMERANG, "Freight drill starts with a blade")
			check(s.stations[4].gun == s.Combat.BOX and s.stations[5].gun == s.Combat.BOX, "Both bays ready")
		game.lobby()
	print("Phase 7 launch checks: ", failures, " failures")
	quit(failures)
