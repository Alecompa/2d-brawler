extends SceneTree
const Sim = preload("res://code/gameplay/match.gd")
const DT = 1.0 / 120
var failures = 0
var g


func _initialize():
	run.call_deferred()


func check(ok, msg):
	if not ok:
		push_error(msg)
		failures += 1


func pad(button, n = 1):
	var e = InputEventJoypadButton.new()
	e.pressed = true
	e.button_index = button
	e.device = 12
	for i in n:
		g._input(e)


func key(k):
	var e = InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	g._input(e)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://ui-test-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = "user://party-audio-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.connection(12, true)
	var m = g.ui
	pad(m.OKAY)
	check(g.devices.has(12), "Join pad")
	pad(m.OKAY)
	pad(m.RIGHT, 5)
	pad(m.OKAY)
	check(m.page == "Settings", "Navigate settings")
	pad(m.DOWN, 2)
	pad(m.OKAY)
	check(m.page == "Button mapping", "Map page")
	pad(m.DOWN, 5)
	pad(m.OKAY)
	pad(JOY_BUTTON_X)
	check(
		g.bindings.maps[2][4] == JOY_BUTTON_X and g.bindings.maps[2][6] == JOY_BUTTON_A,
		"Swap pad actions"
	)
	pad(m.UP, 5)
	pad(m.RIGHT)
	pad(m.DOWN, 5)
	pad(m.OKAY)
	key(KEY_I)
	check(g.bindings.maps[0][4] == KEY_I, "Rebind jump")
	var readback = preload("res://code/ui/bindings.gd").new()
	readback.path = g.bindings.path
	readback.setup(g.KEYS)
	check(readback.maps == g.bindings.maps, "Saved layout")
	var legacy = preload("res://code/ui/bindings.gd").new()
	legacy.path = "user://legacy-%d.cfg" % OS.get_process_id()
	var cfg = ConfigFile.new()
	cfg.set_value("options", "maps", legacy.LEGACY.duplicate(true))
	cfg.save(legacy.path)
	legacy.setup(g.KEYS)
	check(
		legacy.maps[0] == g.KEYS[0] and legacy.maps[1] == g.KEYS[1] and legacy.maps[2] == legacy.PAD,
		"Untouched old layouts move to the new defaults"
	)
	var custom = legacy.LEGACY.duplicate(true)
	custom[0][4] = KEY_P
	cfg.set_value("options", "maps", custom)
	cfg.save(legacy.path)
	legacy.setup(g.KEYS)
	check(
		legacy.maps[0] == custom[0] and legacy.maps[1] == custom[1] and legacy.maps[2] == legacy.PAD,
		"Custom layouts stay and never share a key"
	)
	custom = readback.maps.duplicate(true)
	custom[0][7] = KEY_F5
	custom[1][9] = KEY_SHIFT
	cfg.set_value("options", "maps", custom)
	cfg.save(legacy.path)
	legacy.setup(g.KEYS)
	var replacement = legacy.maps[0][7]
	check(
		replacement not in legacy.RESERVED and replacement not in custom[0] + custom[1],
		"Old F5 dash receives an unused key when P2 already uses Shift"
	)
	custom[0][7] = replacement
	check(legacy.maps == custom, "F5 migration preserves other keys and swapped pad actions")
	legacy.save()
	legacy.setup(g.KEYS)
	check(legacy.maps == custom and not legacy.bind(0, 7, KEY_F5), "F5 stays reserved on reload")
	var jump = InputEventJoypadButton.new()
	jump.device = 12
	jump.button_index = JOY_BUTTON_X
	jump.pressed = true
	Input.parse_input_event(jump)
	Input.flush_buffered_events()
	check(readback.mask(12) == Sim.JUMP, "Remapped jump delivered")
	jump = jump.duplicate()
	jump.pressed = false
	Input.parse_input_event(jump)
	Input.flush_buffered_events()
	var held = []
	for value in [0.6, 0.45, 0.3, 0.45, 0.0]:
		var stick = InputEventJoypadMotion.new()
		stick.device = 12
		stick.axis = JOY_AXIS_LEFT_Y
		stick.axis_value = value
		Input.parse_input_event(stick)
		Input.flush_buffered_events()
		held.append(readback.mask(12) == Sim.DOWN)
	check(held == [true, true, false, false, false], "Stick hysteresis for Down")
	check(readback.bind(2, 7, 100) and readback.title(2, 7) == "LT", "Trigger assignment")
	readback.reset(2)
	check(readback.maps[2] == readback.PAD, "Restore pad")
	check(not readback.bind(0, 0, KEY_ESCAPE), "Reserve navigation")
	pad(m.CANCEL)
	pad(m.DOWN)
	pad(m.OKAY)
	check(m.page == "Controller guide", "Guide")
	pad(m.CANCEL)
	pad(m.UP, 3)
	pad(m.OKAY)
	var vol = g.mixer.levels.Music
	pad(m.RIGHT)
	check(g.mixer.levels.Music == vol + 5, "Controller audio")
	pad(m.CANCEL)
	pad(m.DOWN)
	pad(m.OKAY)
	check(m.page == "Display", "Return to settings")
	pad(m.CANCEL)
	pad(m.DOWN, 5)
	pad(m.OKAY)
	var zoom = g.camera.tuning["Max zoom %"]
	pad(m.RIGHT)
	check(g.camera.tuning["Max zoom %"] == zoom + 5, "Controller camera")
	pad(m.CANCEL)
	pad(m.UP)
	pad(m.OKAY)
	pad(m.RIGHT)
	check(g.sim.tune.Speed == 480, "Controller tuning")
	pad(m.CANCEL)
	pad(m.CANCEL)
	key(KEY_1)
	key(KEY_2)
	key(KEY_RIGHT)
	check(g.sim.party.skins[2] == 3, "Keyboard cat")
	g.launch()
	pad(JOY_BUTTON_START)
	pad(m.DOWN)
	pad(m.OKAY)
	check(g.paused and m.page == "Settings", "Pause settings")
	pad(m.CANCEL)
	pad(m.CANCEL)
	check(not g.paused, "Resume")
	var s = g.sim
	s.next(0)
	var p = s.players[0]
	p.pos = Vector2(640, 622)
	s.tick([Sim.MEOW, 0, 0], DT)
	check(p.v.y < -1000 and p.voice > 0, "Spring and meow")
	s.party.reward(s, p, 100)
	check(p.boost == 3, "Overcharge")
	s.tick([Sim.DASH, 0, 0], DT)
	check(p.v.x > s.movement.values["Dash speed"], "Boost dash")
	s.next(1)
	p = s.players[0]
	p.pos = Vector2(72, 622)
	s.tick([0, 0, 0], DT)
	check(p.pos.x == 1208 and p.warp > 0, "Portal")
	s.next(2)
	check(s.party.cabinet(s, Vector2(640, 590), 0) and not s.party.toy_ready, "Vending drop")
	p = s.players[0]
	var x = p.pos.x
	s.kill(p)
	s.tick([Sim.RIGHT | Sim.FIRE, 0, 0], DT)
	check(not p.alive and p.pos.x > x and not s.done, "Ghost flight")
	s.tick([Sim.GRAB, 0, 0], DT)
	check(p.watch == 1, "Spectate")
	s.party.rules.Glitches = 4
	s.round_no = 3
	s.next(0)
	check(s.party.glitch != 0, "Glitch schedule")
	for mode in range(1, 7):
		s.party.pool = [mode]
		s.round_no = 3
		s.next(0)
		check(s.party.glitch == mode, "Filtered glitch " + str(mode))
		if mode == 4:
			check(s.players[0].ammo == 1 and s.loot.is_empty(), "One shot")
		if mode == 3:
			check(s.players[1].gun == Sim.Combat.BLADE, "Sword night")
		if mode == 2:
			s.players[0].gun = 0
			s.players[0].ammo = 1
			s.tick([Sim.FIRE, 0, 0], DT)
			check(s.players[0].ammo == 1, "Infinite ammo")
		if mode == 5:
			s.tick([0, 0, 0], DT)
			check(s.elapsed > DT, "Hyperdrive")
		if mode == 6:
			check(s.players[0].gun >= 0, "Random kit")
	s.party.pool = []
	s.round_no = 3
	s.next(0)
	check(s.party.glitch == 0, "Empty glitch pool")
	s.next(Sim.TRAINING)
	check(s.party.glitch == 0, "Training stays classic")
	g.mode = "play"
	g.highlights.sample(g, 0.1)
	s.kill(s.players[1])
	g.highlights.sample(g, 0.1)
	check(g.highlights.best.size() == 2, "Highlight captures elimination")
	g.mode = "over"
	g.ui.sync(g)
	pad(m.DOWN)
	pad(m.OKAY)
	check(m.page == "Replay", "Open highlight")
	pad(m.CANCEL)
	check(m.page == "", "Close highlight")
	g.lobby()
	g.net.editing = true
	pad(m.RIGHT)
	pad(m.OKAY)
	check(g.net.address == "2", "IP keypad")
	pad(m.CANCEL)
	check(not g.net.editing, "Leave keypad")
	g.free()
	await create_timer(0.4).timeout
	print("Party and navigation checks: ", failures, " failures")
	quit(failures)
