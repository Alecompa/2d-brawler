extends SceneTree

var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, message):
	if not ok:
		failures += 1
		push_error(message)


func key(code):
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = code
	g._input(e)


func pad(button):
	var e = InputEventJoypadButton.new()
	e.device = 5
	e.button_index = button
	e.pressed = true
	g._input(e)


func click(x, y):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(x, y)
	g._input(e)


func finish(winner):
	g.step_game(2)
	check(g.mode == "play", "Ready to play")
	for p in g.sim.players:
		if p.id != winner:
			g.sim.kill(p)
	g.step_game(1.0 / 120)
	check(g.mode == "result" and g.sim.winner == winner, "Round result")
	g.step_game(2)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://rules-test-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	var s = g.sim
	var party = s.party
	g.connection(5, true)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_Y)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_B)
	for i in 2:
		pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_A)
	check(g.ui.page == "Rules" and s.goal_label() == "FIRST TO 5", "Open default rules")
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_DPAD_LEFT)
	pad(JOY_BUTTON_DPAD_LEFT)
	check(
		(
			party.fixed_rounds
			and s.goal_label() == "3 ROUNDS"
			and party.variant == party.Variant.ARMS_RACE
		),
		"Controller match settings"
	)
	pad(JOY_BUTTON_B)
	pad(JOY_BUTTON_START)
	key(KEY_ESCAPE)
	key(KEY_L)
	check(g.paused and g.mode == "ready", "P2 dash leaves Pause open")
	pad(JOY_BUTTON_B)
	check(not g.paused and g.mode == "ready", "Cancel resumes the match")
	check(s.players[0].gun == 0 and s.players[1].gun == 0, "Arms Race starts with blasters")
	finish(0)
	check(s.players[0].gun == 1 and s.players[1].gun == 0, "Only the winner advances")
	finish(0)
	finish(1)
	check(
		g.mode == "over" and s.winner == 1 and s.champion() == 0,
		"Most wins beats final round winner"
	)
	key(KEY_SPACE)
	check(g.mode == "over", "Jump key leaves the podium alone")
	key(KEY_L)
	check(g.mode == "over", "P2 dash leaves results open")
	pad(JOY_BUTTON_B)
	check(g.mode == "over", "Meow leaves results open")
	key(KEY_ENTER)
	check(
		s.scores == [0, 0] and s.round_no == 1 and s.players[0].gun == 0 and party.fixed_rounds,
		"Rematch keeps rules and resets scores"
	)
	finish(0)
	finish(1)
	finish(-1)
	check(s.round_no == 4 and g.mode == "ready", "Draw at tied limit goes to overtime")
	finish(-1)
	check(s.round_no == 5 and g.mode == "ready", "Overtime continues through draws")
	finish(1)
	check(g.mode == "over" and s.champion() == 1, "Overtime winner")
	key(KEY_LEFT)
	key(KEY_ENTER)
	check(g.mode == "lobby", "Select Lobby explicitly from the podium")
	click(200, 132)
	check(g.ui.page == "Rules", "Pointer opens Rules")
	key(KEY_RIGHT)
	check(party.variant == party.Variant.CHAOS, "Keyboard selects Chaos")
	for i in 3:
		key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(s.starter == 0 and not party.rules.Overcharge, "Kit and party toggle")
	for i in 5:
		key(KEY_DOWN)
	key(KEY_ENTER)
	check(g.ui.page == "Glitch pool", "Glitch selection")
	key(KEY_ESCAPE)
	check(g.ui.page == "Rules", "Glitch pool returns to rules")
	key(KEY_ESCAPE)
	party.pool = [2]
	key(KEY_SPACE)
	check(party.glitch == 2, "Chaos on opening round")
	finish(1)
	check(party.glitch == 2, "Chaos repeats each round")
	g.lobby()
	g.train()
	check(
		party.glitch == 0 and s.players[0].gun == 0 and s.champion() == -1,
		"Training ignores competitive rules"
	)
	g.lobby()
	check(s.combat.preview and s.combat.gun_count() == 18, "Expanded game by default")
	g.ui.open("Rules")
	g.ui.index = g.ui.choices(g, "Rules").find("Game set")
	s.starter = s.Combat.MAGNET
	pad(JOY_BUTTON_DPAD_RIGHT)
	check(not s.combat.preview and s.starter == -1, "Original set clears expanded kit")
	key(KEY_ESCAPE)
	party.variant = party.Variant.ARMS_RACE
	s.scores = [4, 9]
	s.combat.toggle("Double")
	s.next()
	check(
		s.players[0].gun == 5 and s.players[1].gun == 0, "Disabled gear is skipped and ladder wraps"
	)
	g.lobby()
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_DPAD_UP)
	pad(JOY_BUTTON_A)
	check(g.roster.title and g.devices == [5, g.BOT], "Controller Back keeps seats")
	click(200, 145)
	check(g.ui.page == "Exit game?" and g.roster.title, "Exit from title")
	key(KEY_ENTER)
	check(g.ui.page == "" and g.roster.title, "Cancel by default")
	key(KEY_UP)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	click(290, 10)
	check(g.ui.page == "Exit game?" and g.devices == [5, g.BOT], "Lobby exit prompt")
	pad(JOY_BUTTON_B)
	check(g.ui.page == "" and g.devices == [5, g.BOT], "Exit cancellation preserves seat")
	key(KEY_ESCAPE)
	check(g.roster.title and g.devices == [5, g.BOT], "Escape to Home")
	print("Match rules and navigation: ", failures, " failures")
	if failures:
		quit(1)
		return
	# Exercise the actual quit path. Fail if another frame runs beyond shutdown.
	key(KEY_ESCAPE)
	key(KEY_DOWN)
	key(KEY_ENTER)
	await create_timer(0.25).timeout
	push_error("Confirm exit failed to quit")
	quit(1)
