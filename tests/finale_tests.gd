extends "res://tests/fixtures/scene_suite.gd"

var g


func match_end(map):
	g.ui.open("")
	g.mode = "play"
	g.sim.start(2, 87, map)
	g.sim.tune.Wins = 1
	g.reset_view()
	g.ui.sync(g)
	for i in 12:
		g.sim.tick([0, 0], 1.0 / 120)
		g._process(1.0 / 30)
	g.sim.kill(g.sim.players[1])
	g.effect(g.sim.events.back())
	g.sim.tick([0, 0], 1.0 / 120)
	g.mode = "result"
	g.timer = 1.45
	g._process(0.02)
	g._process(0.02)
	check(g.impact.hold == g.bindings.impacts, "Hold only a decided knockout")
	for i in 14:
		g.step_game(0.04)
		g._process(0.04)
	g.step_game(2)
	g._process(0.01)
	check(g.mode == "over" and g.sim.scores == [1, 0], "Replay does not delay a score")


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://finish-test-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	quick_rounds(g.sim)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.roster.title = false
	g.devices = [-2, -1]
	var key = InputEventKey.new()
	key.keycode = KEY_TAB
	key.pressed = true
	var mouse = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	var pad = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_BACK
	pad.pressed = true
	var mash = InputEventJoypadButton.new()
	mash.button_index = JOY_BUTTON_A
	mash.pressed = true
	for map in g.sim.TRAINING:
		match_end(map)
		check(g.highlights.automatic and not g.ui.podium.active, "Watch before the fanfare")
		var before = var_to_bytes(
			[
				g.sim.players,
				g.sim.shots,
				g.sim.floors,
				g.sim.scores,
				g.sim.machines.snapshot(),
				g.sim.rng.state
			]
		)
		check(g.highlights.view.sim.players[1].alive, "Frame holds independent player state")
		for i in 18:
			g._process(0.04)
		check(g.highlights.view.sim.map == map, "Use the recorded arena")
		if map == 0:
			for i in 35:
				g._process(0.04)
		else:
			g._input(mouse)
			g._input(mash)
			g._process(0.01)
			check(g.highlights.automatic, "Buttons mashed during the fight do not skip it")
			g._input([key, pad][map % 2])
			g._process(0.01)
		check(
			g.ui.podium.active and not g.highlights.showing and g.world.game == g,
			"Restore podium after skip or full playback"
		)
		check(
			(
				before
				== var_to_bytes(
					[
						g.sim.players,
						g.sim.shots,
						g.sim.floors,
						g.sim.scores,
						g.sim.machines.snapshot(),
						g.sim.rng.state
					]
				)
			),
			"Playback leaves host state intact"
		)
		g._process(0.05)
		check(not g.highlights.automatic, "Only once per finish")
	g.bindings.impacts = false
	g.bindings.auto_replay = false
	match_end(0)
	check(
		not g.highlights.showing and not g.highlights.best.is_empty(),
		"Manual replay survives opt-out"
	)
	g.ui.sync(g)
	g.ui.act(g, "Replay", 1, -2)
	g._process(0.03)
	check(g.highlights.showing and g.world.game != g, "Manual replay uses the recorded world")
	g._input(mouse)
	g._process(0.03)
	check(not g.highlights.showing, "Pointer dismissal")
	g.devices = [3, g.BOT, -1, -2]
	check(
		g.Impact.controller(g, 0) == 3 and g.Impact.controller(g, 1) < 0,
		"Rumble routes by local seat"
	)
	g.net.role = "client"
	g.net.own = 3
	g.net.pad = 7
	check(
		g.Impact.controller(g, 0) < 0 and g.Impact.controller(g, 3) == 7,
		"Guest never vibrates for other players"
	)
	g.net.role = "local"
	g.free()
	print("Finish checks: ", failures, " failures")
	quit(failures)
