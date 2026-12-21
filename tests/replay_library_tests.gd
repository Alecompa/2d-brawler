extends SceneTree

var failures = 0


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func _initialize():
	run.call_deferred()


func eliminate(g):
	g.mode = "play"
	for i in 12:
		g._process(0.04)
	g.sim.kill(g.sim.players[1])
	g.sim.tick([0, 0], 1.0 / 120)
	g.mode = "result"
	g.timer = 1.45
	for i in 15:
		g._process(0.04)
	g.step_game(2)
	g._process(0.01)


func run():
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://replays-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.roster.title = false
	g.devices = [-2, -1]
	g.bindings.auto_replay = false
	g.sim.tune.Wins = 2
	g.roster.rotation = [0, 6]
	g.launch()
	eliminate(g)
	eliminate(g)
	g.ui.sync(g)
	var lib = g.highlights.library
	check(lib.clips.size() == 2, "Two round highlights")
	g.ui.act(g, "Replay", 1, -2)
	g._process(0.01)
	var e = InputEventKey.new()
	e.keycode = KEY_LEFT
	e.pressed = true
	g._input(e)
	g._process(0.22)
	e.pressed = false
	g._input(e)
	g._process(0.3)
	check(lib.index == 1, "Short presses cancel")
	e.pressed = true
	g._input(e)
	g._process(0.46)
	check(lib.index == 0 and g.highlights.view.sim.map == 0, "Previous map and replay")
	g._process(0.65)
	check(lib.index == 0, "One change per hold")
	e.pressed = false
	g._input(e)
	var j = InputEventJoypadButton.new()
	j.button_index = JOY_BUTTON_RIGHT_SHOULDER
	j.pressed = true
	g._input(j)
	g._process(0.48)
	check(lib.index == 1 and g.highlights.view.sim.map == 6, "Shoulder button advances")
	j.pressed = false
	g._input(j)
	var m = InputEventMouseButton.new()
	m.position = lib.NEXT.get_center()
	m.button_index = MOUSE_BUTTON_LEFT
	m.pressed = true
	g._input(m)
	g._process(0.51)
	check(lib.index == 0 and g.ui.page == "Replay", "Mouse hold wraps")
	m.pressed = false
	g._input(m)
	g.ui.back(g)
	g.launch()
	g._process(0.04)
	g.sim.tune.Wins = 1
	eliminate(g)
	check(lib.clips.size() == 3 and lib.clips.back().game == 2, "Keep rematches")
	g.lobby()
	check(lib.clips.is_empty(), "Lobby clears series clips")
	g.sim.combat.preview = true
	g.sim.start(2, 73, 3)
	g.sim.combat.values["Magnet dist"] = 144
	g.sim.combat.values["Shock ms"] = 600
	g.sim.players[0].gun = g.sim.Combat.MAGNET
	g.sim.Combat.Hazards.trap(g.sim, g.sim.players[1])
	var recorded = g.highlights.record(g)
	g.sim.combat.reset()
	g.sim.next(0)
	g.highlights.view.load_frame(g, recorded, Vector2.ZERO, 0)
	var playback = g.highlights.view.sim
	check(
		(
			playback.players[1].bubble > 0
			and playback.players[0].gun == g.sim.Combat.MAGNET
			and playback.combat.values["Magnet dist"] == 144
			and playback.combat.values["Shock ms"] == 600
		),
		"Recorded tuning and gear survive reset"
	)
	g.free()
	print("Replay library: ", failures, " failures")
	quit(failures)
