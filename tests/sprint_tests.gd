extends SceneTree

const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Routes = preload("res://tests/fixtures/sprint.gd")
const S = Routes.S
const Room = Attempt.Room
const DT = 1.0 / Room.HZ
var failures = 0
var checks = 0
var g


func _initialize():
	run.call_deferred()


func check(ok, label):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func key(code, pressed = true):
	var e = InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = pressed
	g._input(e)


func click(x, y):
	var e = InputEventMouseButton.new()
	e.position = Vector2(x, y)
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	g._input(e)


func pad(code):
	var e = InputEventJoypadButton.new()
	e.device = 10
	e.button_index = code
	e.pressed = true
	g._input(e)


func hold(code, pressed, controller = false):
	var e
	if controller:
		e = InputEventJoypadButton.new()
		e.device = 10
		e.button_index = code
	else:
		e = InputEventKey.new()
		e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func timing():
	var a = Attempt.new()
	var s = S.new()
	check(Room.valid(), "Route metadata")
	check(Attempt.time_text(1) == "0.01" and Attempt.time_text(7) == "0.06", "Ceiling")
	for i in 3:
		var t = Room.TARGETS[i]
		check(Attempt.medal(t) == Room.MEDALS[i], "Inclusive medal")
		check(Attempt.medal(t + 1) != Room.MEDALS[i], "No rounding into medal")
	check(Attempt.medal(Routes.WALL_TICKS) == "Gold", "Fast line earns gold")
	check(Attempt.medal(Routes.SAFE_TICKS) == "Silver", "Safe line earns silver")
	check(Attempt.medal(Room.TARGETS.back() + 1) == "Clear", "Unmedalled clear")
	for hz in [30, 60, 120]:
		for sample in [
			[Routes.SAFE, Routes.SAFE_TICKS], [Routes.WALL, Routes.WALL_TICKS],
			[Routes.RECOVER, Routes.RECOVER_TICKS], [Routes.FALL, 56]
		]:
			a.reset(s, 0)
			var masks = Routes.inputs(sample[0])
			@warning_ignore("integer_division")
			var batch = Room.HZ / hz
			for i in range(0, masks.size(), batch):
				for j in range(i, mini(i + batch, masks.size())):
					a.step(s, masks[j])
			check(a.ticks == sample[1], "Tick %d at %d Hz, got %d" % [sample[1], hz, a.ticks])
			if sample[0] == Routes.FALL:
				check(a.verdict == "Fell off", "Drop through the lowest floor")
			else:
				check(a.passed == Room.GATES.size() + 1 and a.verdict == "Clear", "Complete route")
		for target in Room.TARGETS + [Room.LIMIT]:
			a.reset(s, 0)
			for i in target - Routes.WALL_TICKS:
				a.step(s, S.UP)
			for mask in Routes.inputs(Routes.WALL):
				a.step(s, mask)
			check(a.verdict == "Clear" and a.ticks == target, "Finish exactly at %d" % target)
	a.reset(s, 0)
	for i in Room.LIMIT + 10:
		a.step(s, S.UP)
	check(a.ticks == Room.LIMIT and a.verdict == "Time up", "Timeout once")
	a.reset(s, S.JUMP | S.FIRE)
	a.step(s, S.JUMP | S.FIRE)
	check(a.ticks == 0 and s.elapsed == 0, "Held actions blocked")
	a.step(s, 0)
	a.step(s, S.JUMP)
	check(a.ticks == 1 and s.players[0].v.y < 0, "First jump applied on tick one")
	check(not s.done and s.loot.is_empty() and not s.machines.enabled and s.scenery.props.is_empty(), "Empty practice room")


func switchback():
	var a = Attempt.new()
	var s = S.new()
	a.reset(s, 0)
	# The original straight run passes gate five and the bell early.
	for mask in Routes.inputs([[Routes.RJ,65], [S.RIGHT,12], [Routes.RJ,55], [S.RIGHT,148], [Routes.LJ,36]]):
		a.step(s, mask)
	check(a.passed == 2 and not a.verdict, "The upper balcony cannot skip the lower gates")
	a.reset(s, 0)
	for mask in Routes.inputs(Routes.WALL):
		a.step(s, mask)
	check(a.crossings == [51,118,216,287,380,436], "Drop, turn, climb and ring in order")


func sensors():
	var a = Attempt.new()
	var s = S.new()
	a.reset(s, 0)
	var p = s.players[0]
	p.last_pos = Vector2(0, 100)
	p.pos = Vector2(400, 100)
	var early = Rect2(80, 60, 1, 60)
	var late = Rect2(160, 60, 1, 60)
	a.sensors = [late, early, early, late]
	a.resolve(p, 720)
	check(a.passed == 1, "Cannot collect an out-of-order gate on the same sweep")
	p.last_pos = p.pos
	p.pos = Vector2(0, 100)
	a.resolve(p, 720)
	check(a.passed == 3, "Double back through coincident sensors in gate order")
	p.last_pos = p.pos
	p.pos = Vector2(400, 100)
	p.alive = false
	a.resolve(p, 720)
	check(a.verdict == "Knocked out" and a.passed == 3, "KO beats finish")
	a.verdict = ""
	p.alive = true
	a.resolve(p, 99)
	check(a.verdict == "Fell off" and a.passed == 3, "Bounds beat finish")


func play(route):
	for mask in Routes.inputs(route):
		g.sprint.step(g, mask)


func couch():
	var home = g.roster.home
	g.bots(1, 2)
	g.toggle_device(-1)
	g.bots(1, 0)
	g.toggle_device(-2)
	g.collection.bind_seat(g, 1, 3)
	g.collection.looks[1] = [1,0,0,0,0,0,0]
	g.sim.party.skins[1] = 5
	g.sim.party.colors = [2,3,1,0]
	g.sim.party.variant = 2
	g.sim.tune.Speed = 300
	g.sim.scores[2] = 7
	g.roster.rotation = [4,2,1]
	g.series.games = 3
	var couch_sim = g.sim
	var roster = [g.devices, g.collection.seats, g.collection.looks, g.sim.party.skins,
		g.sim.party.colors, g.sim.party.bot_levels, g.collection.profiles].duplicate(true)
	click(260, 100)
	click(47, 110)
	check(home.screen == "challenges", "Solo card")
	var hover = InputEventMouseMotion.new()
	hover.position = home.RETURN.get_center()
	g._input(hover)
	check(home.back_hover and home.cursor_index == 0, "Hover Back without moving focus")
	click(292, 12)
	check(home.screen == "solo" and home.cursor_index == 2, "Top Back returns to Challenges in Solo")
	click(292, 12)
	check(home.screen == "home" and home.cursor_index == 2, "Top Back returns from Solo to Home")
	click(260, 100)
	click(47, 110)
	g.crt.visible = true
	click(312, 6)
	check(home.screen == "solo", "CRT Back at the edge")
	g.crt.visible = false
	key(KEY_ENTER)
	for role in ["host", "client"]:
		g.net.role = role
		g.sprint.enter(g)
		check(g.mode == "lobby" and home.reserved.is_empty(), "Local only")
	g.net.role = "local"
	click(160, 146)
	check(g.mode == "sprint" and g.devices == [-1] and g.sprint.profile == 3, "First human identity")
	check(g.sim.party.skins[0] == 5 and g.collection.looks[0][0] == 1 and g.COLORS[0] == g.PALETTE[3], "Borrow look")
	check(g.sim.tune.Speed == 470 and not g.camera.dynamic and g.sim.party.glitch == 0, "Fixed settings")
	for i in 120:
		g.step_game(DT)
	var a = g.sprint.run
	check(a.ticks == 0, "Idle pad")
	key(KEY_F5)
	check(not g.debug and not g.movement_panel.opened, "No tuning")
	g.bindings.bind(1, 4, KEY_R)
	hold(KEY_R, true)
	g.step_game(DT)
	check(a.ticks == 1 and g.sim.players[0].v.y < 0, "Remap wins over retry shortcut")
	hold(KEY_R, false)
	check(g.sprint.shortcut(g) == "F8", "Always show a dedicated reset")
	key(KEY_F8)
	check(not a.ticks, "Fallback instant reset")
	g.sprint.step(g, S.RIGHT)
	key(KEY_ESCAPE)
	key(KEY_F8)
	check(not g.paused and not a.ticks, "Restart from pause")
	g.sprint.step(g, S.RIGHT)
	click(300, 8)
	var at = g.sim.players[0].pos
	for i in 60:
		g.step_game(DT)
	check(g.paused and a.ticks == 1 and g.sim.players[0].pos == at, "Pause freezes world and clock")
	key(KEY_ESCAPE)
	g.step_game(DT)
	check(not g.paused and a.ticks == 2, "Resume")
	key(KEY_ESCAPE)
	click(141, 110)
	check(not g.paused and a.ticks == 0, "Pause retry")
	play(Routes.SAFE)
	check(g.sprint.records.best(3) == Routes.SAFE_TICKS and g.sprint.previous == 0, "First best")
	check(g.sprint.tab == 0 and g.sprint.prior_splits.is_empty(), "Splits open on first clear")
	click(225, 15)
	check(g.sprint.tab == 1 and g.sprint.focus == 0, "Click My times keeps restart selected")
	click(90, 14)
	check(g.sprint.tab == 0, "Click Splits")
	click(294, 10)
	check(g.sprint.tab == 1, "Right tab badge")
	key(KEY_BRACKETLEFT)
	check(g.sprint.tab == 0, "Previous tab")
	key(KEY_TAB)
	check(g.sprint.tab == 1, "Tab key")
	for i in 20:
		g.step_game(DT)
	check(a.ticks == Routes.SAFE_TICKS and g.sprint.previous == 0, "Record once")
	key(KEY_F8)
	check(not a.ticks and g.sprint.rival.ticks == Routes.SAFE_TICKS, "Restart from clear picks up ghost")
	play(Routes.SAFE)
	check(g.sprint.previous == Routes.SAFE_TICKS and g.sprint.records.best(3) == Routes.SAFE_TICKS, "Tie")
	check(g.sprint.tab == 0 and g.sprint.prior_splits == a.crossings, "Reset to Splits on tie")
	click(85, 110)
	play(Routes.WALL)
	check(g.sprint.previous == Routes.SAFE_TICKS and g.sprint.records.best(3) == Routes.WALL_TICKS, "New best")
	check(g.sprint.prior_splits == [51, 133, 245, 360, 493, 556], "New best still compares to old splits")
	key(KEY_RIGHT)
	check(g.sprint.tab == 1 and g.sprint.records.times(3) == [436, 556], "Right opens leaderboard")
	key(KEY_ENTER)
	var recovery = Routes.inputs(Routes.RECOVER)
	for i in recovery.size():
		g.sprint.step(g, recovery[i])
		if i == 136:
			check(g.sprint.art.split(a, g.sprint.rival) == "+0.72", "Behind on gate one")
		if i == 208:
			check(g.sprint.art.split(a, g.sprint.rival) == "", "Split fades after 0.6 seconds")
	check(g.sprint.records.best(3) == Routes.WALL_TICKS, "Slow clear leaves best")
	check(g.sprint.records.times(3) == [436, 556, 675], "Slower time ranks below best")
	var count = Performance.get_monitor(Performance.OBJECT_COUNT)
	for i in 100:
		key(KEY_ENTER)
		check(a.ticks == 0 and a.passed == 0 and not a.verdict and g.sim.rng.seed == Room.SEED
			and g.sim.players.size() == 1 and g.sim.players[0].prev == 0
			and g.sparks.is_empty() and g.rings.is_empty() and g.sim.events.is_empty()
			and g.sim.shots.is_empty() and g.sim.players[0].pos == Room.SPAWN * 4, "Clean retry %d" % i)
		play(Routes.FALL)
	check(Performance.get_monitor(Performance.OBJECT_COUNT) <= count + 2, "No live object growth")
	check(g.sprint.records.best(3) == Routes.WALL_TICKS and g.collection.ticks == 0 and g.series.games == 3, "No match credit")
	key(KEY_ESCAPE)
	check(home.screen == "challenges" and g.sim == couch_sim and g.camera.dynamic, "Rooms restores camera")
	check([g.devices, g.collection.seats, g.collection.looks, g.sim.party.skins, g.sim.party.colors,
		g.sim.party.bot_levels, g.collection.profiles] == roster, "Couch intact")
	check(g.sim.scores[2] == 7 and g.sim.tune.Speed == 300 and g.sim.party.variant == 2 and g.roster.rotation == [4,2,1], "Rules and scores intact")
	check(g.sprint.card_buttons(g).size() == 2, "Ghost available for borrowed profile")
	click(251, 145)
	check(g.sprint.hidden.get(3, false), "Click toggles borrowed ghost")
	click(160, 145)
	check(g.mode == "sprint" and g.sprint.rival.is_empty(), "Hidden ghost")
	play(Routes.SAFE)
	check(g.sprint.prior_splits.back() == Routes.WALL_TICKS and g.sprint.tab == 0, "Splits with ghost hidden")
	click(225, 14)
	click(89, 130)
	check(home.screen == "challenges" and g.mode == "lobby", "Rooms from My times")
	key(KEY_RIGHT)
	key(KEY_ENTER)
	check(not g.sprint.hidden[3], "Keyboard toggle")
	click(292, 12)
	check(home.screen == "solo" and home.cursor_index == 2, "Back after ghost toggle")
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(g.arcade != null and g.mode == "ticket", "Arcade still opens")
	key(KEY_ESCAPE)
	check(g.arcade == null and g.mode == "lobby" and g.roster.home.screen == "solo" and g.roster.home.cursor_index == 3, "Arcade returns to Solo")
	click(50, 50)
	check(g.sim.dojo.active and g.devices == [-1], "Claw Lab")
	g.lobby()
	click(50, 72)
	key(KEY_ENTER)
	check(g.sim.lab and g.devices == [-1], "Map Lab")
	g.lobby()
	check(g.devices == roster[0], "Both labs restore seats")
	key(KEY_ESCAPE)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	g.launch()
	check(g.mode == "ready" and g.sim.players.size() == 4, "Four-seat Versus starts")


func controller():
	g.free()
	fresh()
	g.connection(10, true)
	var stick = InputEventJoypadMotion.new()
	stick.device = 10
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = -0.9
	g._input(stick)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_A)
	check(g.roster.home.screen == "challenges", "Stick and D-pad navigation")
	pad(JOY_BUTTON_BACK)
	check(g.roster.home.screen == "solo", "Pad Back returns from selection")
	pad(JOY_BUTTON_A)
	g.collection.bind_seat(g, 0, -1)
	hold(JOY_BUTTON_A, true, true)
	if g.mode != "sprint":
		# Headless input may only update the polled state.
		pad(JOY_BUTTON_A)
	g.step_game(DT)
	check(g.mode == "sprint" and g.sprint.run.ticks == 0, "Held confirm cannot start attempt")
	hold(JOY_BUTTON_A, false, true)
	g.step_game(DT)
	hold(JOY_BUTTON_A, true, true)
	g.step_game(DT)
	hold(JOY_BUTTON_A, false, true)
	check(g.sim.players[0].v.y < 0, "Fresh pad jump")
	pad(JOY_BUTTON_BACK)
	check(g.sprint.run.ticks == 0, "Instant pad retry")
	g.bindings.bind(2, 4, JOY_BUTTON_Y)
	hold(JOY_BUTTON_Y, true, true)
	g.step_game(DT)
	check(g.sim.players[0].v.y < 0, "Remapped pad jump")
	hold(JOY_BUTTON_Y, false, true)
	pad(JOY_BUTTON_BACK)
	g.connection(10, false)
	check(g.paused and g.sprint.options(g) == ["Rooms"], "Lost pad")
	g.connection(10, true)
	pad(JOY_BUTTON_START)
	check(not g.paused and g.sprint.profile == -1, "Guest reconnect")
	play(Routes.WALL)
	check(g.sprint.records.best(-1) == Routes.WALL_TICKS, "Guest session best")
	pad(JOY_BUTTON_RIGHT_SHOULDER)
	check(g.sprint.tab == 1 and g.sprint.records.times(-1) == [436], "Guest pad leaderboard")
	pad(JOY_BUTTON_LEFT_SHOULDER)
	check(g.sprint.tab == 0, "LB opens Splits")
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_A)
	check(g.sprint.run.ticks == 0, "One press after clear")
	g.sprint.rooms(g)
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_A)
	check(g.sprint.hidden.get(-1, false), "Pad toggles Guest ghost")
	pad(JOY_BUTTON_DPAD_LEFT)
	pad(JOY_BUTTON_A)
	g.connection(10, false)
	click(156, 132)
	check(g.mode == "lobby" and g.devices.is_empty() and g.roster.home.screen == "challenges", "Exit disconnected")


func keyboard():
	g.free()
	fresh()
	key(KEY_LEFT)
	key(KEY_ENTER)
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_ENTER)
	key(KEY_ENTER)
	check(g.mode == "sprint" and g.devices == [-2], "Keyboard from cold start")
	hold(KEY_D, true)
	g.step_game(DT)
	check(g.sim.players[0].v.x > 0, "First frame right")
	key(KEY_R)
	g.step_game(DT)
	check(not g.sprint.run.ticks, "R retries, held direction cannot start")
	hold(KEY_D, false)
	g.step_game(DT)
	g.muted = false
	play(Routes.SAFE)
	for cue in Room.CUES:
		check(g.mixer.sounds[cue].playing, "Cue played: " + cue)
	key(KEY_ENTER)
	for cue in Room.CUES:
		check(not g.mixer.sounds[cue].playing, "Cue stopped: " + cue)
	g.muted = true
	play(Routes.WALL)
	for cue in Room.CUES:
		check(not g.mixer.sounds[cue].playing, "Cue muted: " + cue)
	key(KEY_ESCAPE)
	g.collection.bind_seat(g, 0, 1)
	check(g.sprint.card_buttons(g).size() == 1, "No ghost button for a fresh profile")
	key(KEY_ENTER)
	play(Routes.SAFE)
	check(g.sprint.records.best(0) == Routes.WALL_TICKS and g.sprint.records.best(1) == Routes.SAFE_TICKS, "Separate session records")
	key(KEY_ENTER)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(g.paused, "Focus loss pauses")
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(g.mode == "lobby" and g.devices == [-2], "Keyboard pause exit")


func fresh():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://sprint-%d.cfg" % OS.get_process_id()
	g.sprint.records.folder = "user://sprint-%d" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true


func run():
	timing()
	switchback()
	sensors()
	fresh()
	couch()
	controller()
	keyboard()
	for sound in g.mixer.sounds.values():
		sound.stop()
	g.free()
	await create_timer(0.25).timeout
	print("Sprint: %d checks, %d failures" % [checks, failures])
	quit(failures)
