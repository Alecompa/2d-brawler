extends SceneTree

var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, msg):
	if not ok:
		failures += 1
		push_error(msg)


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	g._input(e)


func pad(id, button, down = true):
	var e = InputEventJoypadButton.new()
	e.device = id
	e.button_index = button
	e.pressed = down
	g._input(e)


func click(x, y):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(x, y)
	g._input(e)


func fresh():
	if is_instance_valid(g):
		g.free()
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://lobby-test-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true


func run():
	fresh()
	g.connection(5, true)
	g.connection(7, true)
	var drift = InputEventJoypadMotion.new()
	drift.axis_value = 0.9
	drift.device = 5
	g._input(drift)
	pad(7, JOY_BUTTON_A, false)
	check(
		g.roster.title and g.devices.is_empty() and g.sim.players.is_empty(),
		"No seat on connection, drift or release"
	)
	pad(7, JOY_BUTTON_START)
	check(
		g.devices == [7] and not g.roster.title and g.mode == "lobby", "Only initiating pad joins"
	)
	pad(5, JOY_BUTTON_A)
	pad(5, JOY_BUTTON_DPAD_RIGHT)
	pad(7, JOY_BUTTON_DPAD_DOWN)
	check(
		g.devices == [7, 5] and g.sim.party.skins[1] == 2 and g.sim.party.colors[0] == 2,
		"Independent cards, skip claimed tint"
	)
	key(KEY_1)
	key(KEY_2)
	key(KEY_W)
	key(KEY_D)
	key(KEY_LEFT)
	key(KEY_DOWN)
	check(
		g.sim.party.skins == [0, 2, 3, 2] and g.sim.party.colors == [2, 1, 7, 4],
		"Two keyboard layouts plus pads"
	)
	g.connection(8, true)
	pad(8, JOY_BUTTON_A)
	check(g.devices == [7, 5, -2, -1], "No silent replacement")
	pad(7, JOY_BUTTON_B)
	check(
		g.devices == [5, -2, -1] and g.sim.party.colors[1] == 7 and g.sim.party.skins[0] == 2,
		"Remove only departing card"
	)
	g.connection(5, false)
	check(
		g.devices == [-2, -1] and g.COLORS[0] == g.PALETTE[7],
		"Hot unplug preserves remaining cards"
	)
	click(54, 34)
	check(g.devices[0] >= 0 and g.devices[1] == -1, "Cycle to unused input")
	click(56, 105)
	check(
		g.COLORS[0] == g.PALETTE[5] and g.world.COLORS[0] == g.PALETTE[5],
		"Click swatch in HUD and world"
	)
	var id = g.devices[0]
	pad(id, JOY_BUTTON_A)
	for i in 3:
		pad(id, JOY_BUTTON_DPAD_RIGHT)
	pad(id, JOY_BUTTON_A)
	check(g.ui.page == "Arena", "Open arena rotation")
	pad(id, JOY_BUTTON_DPAD_UP)
	pad(id, JOY_BUTTON_A)
	pad(id, JOY_BUTTON_B)
	pad(id, JOY_BUTTON_START)
	check(g.mode == "ready" and g.sim.map == g.sim.Arenas.CONCERT, "Start on chosen map")
	for i in g.sim.TRAINING - 1:
		g.sim.next()
		check(g.sim.map == g.sim.Arenas.CONCERT, "Single map loops")
	fresh()
	click(120, 130)
	check(not g.roster.title and g.devices.is_empty(), "Mouse enters empty lobby")
	key(KEY_2)
	key(KEY_B)
	key(KEY_B)
	key(KEY_MINUS)
	check(g.devices == [-1, g.BOT], "Keyboard two and bot without WASD")
	g.roster.activate(g, "Arena", 1)
	for code in [KEY_DOWN, KEY_ENTER, KEY_DOWN, KEY_ENTER, KEY_ESCAPE, KEY_SPACE]:
		key(code)
	check(g.sim.map == 0 and g.sim.rotation == [0, 1], "Keyboard rotation")
	g.sim.next()
	check(g.sim.map == 1, "Second pick")
	g.launch()
	check(g.sim.map == 0 and g.sim.rotation == [0, 1], "Rematch reuses the rotation")
	fresh()
	key(KEY_SPACE)
	key(KEY_T)
	check(g.devices == [-2] and g.sim.map == g.sim.TRAINING, "Solo training")
	var s = g.sim
	for map in s.Arenas.POOLS:
		var guns = s.Arenas.POOLS[map]
		s.start(2, 42, map)
		for item in s.loot:
			check(item.gun in guns, "Themed initial gear")
			item.wait = 0.001
		var first = s.loot[0].gun
		s.tick([0, 0], 1.0 / 120)
		check(first != s.loot[0].gun and s.loot[0].gun in guns, "Themed refill")
		s.toggle_combat(s.GUNS[guns[1]])
		for item in s.loot:
			check(item.gun == guns[0], "Disabled gun excluded")
		if map == s.Arenas.ORBIT:
			s.toggle_combat("Ricochet")
			check(s.loot[0].gun == 0, "Safe fallback")
		s.combat.reset()
	g.free()
	print("Lobby and weapon pools: ", failures, " failures")
	quit(failures)
