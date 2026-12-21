extends SceneTree

var g
var failures = 0
const DT = 1.0 / 120


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g._input(event)


func button(code, id):
	var event = InputEventJoypadButton.new()
	event.device = id
	event.button_index = code
	event.pressed = true
	g._input(event)


func deal(picker):
	g.mode = "play"
	g.sim.kill(g.sim.players[picker])
	for i in 140:
		g.step_game(DT)
		if g.mode == "pick":
			return
	check(false, "Deal missing")


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	var s = g.sim
	s.party.variant = 1
	key(KEY_RIGHT)
	key(KEY_ENTER)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(g.roster.picking(g) and "Network" in g.roster.actions(g), "Party entry")
	check("Mode" not in g.ui.choices(g, "Rules"), "Classic rules only")
	key(KEY_2)
	key(KEY_SPACE)
	check(s.pick.active and s.players[0].gun == -1, "Classic on both keyboards")
	g.net.show_players = true
	deal(0)
	g.net.begin_tick()
	check(not g.net.show_players, "The network player list clears before the deal")
	key(KEY_RIGHT)
	key(KEY_CTRL)
	check(g.cards.command == 0, "Ignore other keyboard")
	key(KEY_D)
	key(KEY_SPACE)
	g.step_game(DT)
	check(s.pick.chosen == 4, "WASD confirms One Shot")
	for i in 36:
		g.step_game(DT)
	check(g.mode == "ready" and s.party.glitch == 4, "Fast reveal to next round")
	var sample = g.highlights.record(g)
	deal(1)
	var e = InputEventMouseButton.new()
	e.pressed = true
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = g.cards.rect(s.pick, 2).get_center()
	g._input(e)
	g.step_game(DT)
	check(s.pick.chosen == s.pick.cards[2], "Pointer picks displayed card")
	g.highlights.view.load_frame(g, sample, Vector2.ZERO, 0)
	check(g.highlights.view.sim.party.glitch == 4, "Replay uses recorded rule")
	g.lobby()
	g.devices = [8, 0]
	g.pads = [8, 0]
	g.launch()
	deal(1)
	button(JOY_BUTTON_A, 8)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	check(g.cards.command == 0, "Only the picking pad")
	var axis = InputEventJoypadMotion.new()
	axis.device = 0
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = -0.9
	g._input(axis)
	button(JOY_BUTTON_DPAD_RIGHT, 0)
	button(JOY_BUTTON_A, 0)
	g.step_game(DT)
	check(s.pick.chosen == 1, "Stick wraps, D-pad moves, A confirms")
	g.lobby()
	g.devices = [-2, g.BOT]
	g.launch()
	deal(1)
	key(KEY_SPACE)
	for i in 121:
		g.step_game(DT)
	check(g.mode == "ready" and s.party.glitch in [1, 4, 5], "Bot auto-picks in one second")
	g.lobby()
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	key(KEY_LEFT)
	key(KEY_ENTER)
	key(KEY_SPACE)
	check(not s.pick.active and s.players[0].gun == 0, "Back to previous Versus rules")
	print("Pick lobby ", failures, " failures")
	quit(int(failures > 0))
