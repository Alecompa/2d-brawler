extends SceneTree

const Wire = preload("res://code/network/snapshot.gd")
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
	e.pressed = true
	e.keycode = code
	g._input(e)


func button(code, id):
	var e = InputEventJoypadButton.new()
	e.device = id
	e.pressed = true
	e.button_index = code
	g._input(e)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	var s = g.sim
	s.party.variant = s.party.Variant.ARMS_RACE
	key(KEY_RIGHT)
	key(KEY_ENTER)
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(g.roster.teams(g) and not g.roster.title, "Teams through Party Night")
	check("Friendly fire" in g.ui.choices(g, "Rules") and not g.roster.lineup.friendly, "Default off")
	key(KEY_SPACE)
	check(s.teams.active and g.devices == [-2, g.BOT, g.BOT, g.BOT], "Solo instant 2v2")
	check(s.players[0].gun == -1 and s.map == 1, "Classic on Split Summit")
	g.lobby()
	for i in 3:
		key(KEY_MINUS)
	g.pads = [8, 9]
	button(JOY_BUTTON_A, 8)
	key(KEY_2)
	button(JOY_BUTTON_A, 9)
	check(g.devices == [-2,8,-1,9], "Mixed keyboard and controllers")
	key(KEY_T)
	check(g.roster.lineup.sides == [0,0,1,1], "Keyboard pairs")
	button(JOY_BUTTON_X, 9)
	check(g.roster.lineup.sides == [0,1,1,0], "Pad cycles pairs")
	var click = InputEventMouseButton.new()
	click.position = Vector2(60,137)
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	g._input(click)
	check(g.roster.lineup.sides == [0,0,1,1], "Pointer cycles back")
	g.ui.open("Rules")
	g.ui.index = 2
	key(KEY_ENTER)
	check(g.roster.lineup.friendly, "Friendly fire toggle")
	g.ui.open("")
	s.tune.Wins = 1
	button(JOY_BUTTON_START, 8)
	check(s.teams.friendly and g.mode == "ready", "Start from a pad")
	var packet = Wire.pack(g, 1, 1, [])
	check(Wire.compatible(packet) and packet.size() == Wire.COUNT + 1, "Tagged wire")
	var bad = packet.duplicate(true)
	bad.back()[1][0] = [1,0,0,0]
	check(not Wire.compatible(bad), "Unbalanced wire")
	bad = packet.duplicate(true)
	bad[Wire.SCORES][2] = 4
	check(not Wire.compatible(bad), "Reject inconsistent mirrored points")
	bad = packet.duplicate(true)
	bad[Wire.DEVICES].pop_back()
	check(not Wire.compatible(bad), "Four seats mandatory in play")
	var frame = g.highlights.record(g)
	g.highlights.view.load_frame(g, frame, Vector2.ZERO, 0.0)
	check(g.highlights.view.seat_tag(0) == "P1", "Replay keeps human seats")
	check(g.highlights.view.sim.teams.sides == [0,0,1,1], "Replay pairing")
	for attempt in 2:
		g.mode = "play"
		for i in [0,2,3]:
			s.kill(s.players[i])
		for i in 185:
			g.step_game(1.0 / 120)
		check(g.mode == "over" and g.series.wins[0] == attempt + 1, "One series win")
		check(g.series.points == [attempt+1,0,0,0] and g.series.streak == attempt+1, "Team streak")
		for i in 4:
			var profile = g.collection.profiles[g.collection.seats[i]]
			check(profile.counts[7] == (attempt + 1 if i < 2 else 0), "Pair profile credit")
		key(KEY_ENTER)
		check(g.mode == "ready" and s.teams.sides == [0,0,1,1] and s.scores.max() == 0, "Rematch")
	g.connection(8, false)
	check(g.mode == "lobby" and g.devices == [-2,-1,9], "Seat loss returns to setup")
	check(g.roster.lineup.sides == [0,1,1,0], "Survivors keep sides")
	g.roster.home.go(g,"home")
	g.roster.home.go(g,"lobby")
	g.launch()
	check(not s.teams.active and s.players[0].gun == 0, "Versus restored")
	print("Team lobby ", failures, " failures")
	quit(int(failures > 0))
