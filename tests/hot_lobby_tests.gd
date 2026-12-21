extends SceneTree

var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	g._input(e)


func button(code):
	var e = InputEventJoypadButton.new()
	e.device = 8
	e.button_index = code
	e.pressed = true
	g._input(e)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	g.roster.rotation = [4, 6]
	g.sim.party.variant = 1
	g.sim.starter = 3
	key(KEY_RIGHT)
	key(KEY_ENTER)
	key(KEY_ENTER)
	check(g.roster.hot(g) and "Network" in g.roster.actions(g), "Party Night to LAN")
	key(KEY_2)
	key(KEY_SPACE)
	var s = g.sim
	check(g.devices == [-2, -1] and g.mode == "ready" and s.map == 0, "Two keyboards")
	check(s.potato.carrier == 0 and s.potato.ticks == 840, "Ready reveals carrier")
	for tick in 139:
		g.step_game(1.0 / 120)
	check(g.mode == "play" and s.potato.ticks >= 839, "Fuse starts on Go")
	g.paused = true
	var before = s.potato.ticks
	g.step_game(1.0 / 120)
	check(s.potato.ticks == before, "Pause freezes fuse")
	g.paused = false
	s.players[1].pos = s.players[0].pos
	g.step_game(1.0 / 120)
	var frame = g.highlights.record(g)
	var state = s.potato.snapshot()
	check(s.potato.passes == 1, "Body pass")
	s.tune.Wins = 1
	s.potato.ticks = 1
	g.step_game(1.0 / 120)
	g.devices[1] = g.BOT
	g.highlights.view.load_frame(g, frame, Vector2.ZERO, 0)
	check(g.highlights.view.seat_tag(1) == "P2" and g.seat_tag(1) == "B2", "Replay keeps the original runner")
	g.devices[1] = -1
	check(g.highlights.view.sim.potato.snapshot() == state, "Independent replay with lock")
	for tick in 180:
		g.step_game(1.0 / 120)
	check(g.mode == "over" and g.series.wins[0] == 1, "Podium credits once")
	for i in 2:
		g.ui.act(g, "Rematch", 1, -2)
		check(g.mode == "ready" and s.potato.ticks == 840 and s.scores == [0, 0], "Rematch")
		s.potato.ticks = 1
		for tick in 325:
			g.step_game(1.0 / 120)
	check(g.series.games == 3, "Consecutive rematches")
	g.lobby()
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(g.roster.rotation == [4, 6] and not s.potato.active, "Prior map picks restored")
	key(KEY_LEFT)
	key(KEY_ENTER)
	key(KEY_SPACE)
	check(s.map == 4 and s.players[0].gun == 0 and s.starter == 3, "Arms Race returned")
	g.lobby()
	key(KEY_ESCAPE)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(70, 55)
	g._input(click)
	key(KEY_B)
	key(KEY_B)
	click.position = Vector2(25, 136)
	g._input(click)
	check(g.mode == "ready" and s.map == 1 and s.players.size() == 4, "Four seats via pointer")
	g.lobby()
	g.roster.return_to_title(g)
	g.pads.append(8)
	var axis = InputEventJoypadMotion.new()
	axis.device = 8
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 1.0
	g._input(axis)
	button(JOY_BUTTON_A)
	button(JOY_BUTTON_DPAD_DOWN)
	button(JOY_BUTTON_DPAD_UP)
	button(JOY_BUTTON_A)
	button(JOY_BUTTON_RIGHT_SHOULDER)
	check(g.roster.focus and g.roster.actions(g)[g.roster.action] == "Bots", "Shoulder to Bots")
	button(JOY_BUTTON_A)
	button(JOY_BUTTON_RIGHT_SHOULDER)
	check(g.ui.page == "Arena", "Pad switches tabs")
	button(JOY_BUTTON_B)
	button(JOY_BUTTON_START)
	check(s.potato.active and g.devices == [8, g.BOT], "Controller starts VS Bot")
	print("Hot lobby ", failures, " failures")
	quit(int(failures > 0))
