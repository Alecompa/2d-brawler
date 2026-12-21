extends SceneTree

const Maps = preload("res://assets/maps/arenas.gd")
var game

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	game = load("res://scenes/arena.tscn").instantiate()
	root.add_child.call_deferred(game)
	run.call_deferred()


func run():
	game.set_physics_process(false)
	game.muted = true
	var join = InputEventKey.new()
	join.pressed = true
	join.keycode = KEY_SPACE
	game._input(join)
	game.roster.rotation = range(Maps.TRAIN, Maps.TRAINING)
	for level in 3:
		game.bots(1, level)
	game.sim.party.fixed_rounds = true
	game.sim.tune.Wins = game.roster.rotation.size()
	game.camera.dynamic = true
	seed(707)
	game.launch()
	await process_frame
	await process_frame
	var s = game.sim
	check(game.devices == [-2, -3, -3, -3], "Rotation has one human and three bots")
	check(s.party.fixed_rounds and s.tune.Wins == Maps.TRAINING - Maps.TRAIN, "Rotation covers every new layout")
	check(s.map == Maps.TRAIN and game.camera.dynamic, "Follow the train fighters")
	for stage in range(Maps.TRAIN, Maps.TRAINING):
		check(s.map == stage, "Rotation visits layout %d" % stage)
		s.next()
	game.lobby()
	while game.devices.size() > 1:
		game.bots(-1)
	for stage in range(Maps.TRAIN, Maps.TRAINING):
		game.open_lab(stage)
		if stage == Maps.FREIGHT:
			game.lab_equip(s.Combat.BOOMERANG)
		await process_frame
		check(s.map == stage and s.lab and s.machines.enabled, "Solo lab %d" % stage)
		var home = s.players[0].pos
		s.tick([s.RIGHT], 1.0 / 120)
		game.restart_round(stage)
		check(s.players[0].pos == home and s.machines.time == 0, "Lab reset %d" % stage)
		if stage == Maps.FREIGHT:
			check(s.players[0].gun == s.Combat.BOOMERANG, "Freight drill starts with a blade")
			check(s.stations[4].gun == s.Combat.BOX and s.stations[5].gun == s.Combat.BOX, "Both bays ready")
		game.lobby()
	print("Arena rotation checks: ", failures, " failures")
	quit(failures)
