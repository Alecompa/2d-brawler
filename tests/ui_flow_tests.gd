extends SceneTree

var g
var failures = 0


# Record the actual button/action pairs drawn next to the controller.
class GuideLabels extends "res://code/rendering/pixels.gd":
	var pads = []
	var bindings
	var labels = []

	func plate(_x, _y, _w, _h, _edge, _fill = INK):
		pass

	func label(s, _x, _y, _c = MILK, _z = 1, _center = false):
		labels.append(s)


func _initialize():
	run.call_deferred()


func check(ok, description):
	if not ok:
		push_error(description)
		failures += 1


func key(code, repeat = false):
	var input = InputEventKey.new()
	input.keycode = code
	input.pressed = true
	input.echo = repeat
	g._input(input)


func pad(id, code):
	var input = InputEventJoypadButton.new()
	input.device = id
	input.button_index = code
	input.pressed = true
	g._input(input)


func click(pt, button = MOUSE_BUTTON_LEFT):
	var input = InputEventMouseButton.new()
	input.position = pt
	input.button_index = button
	input.pressed = true
	g._input(input)


func stick(id, axis, strength):
	var input = InputEventJoypadMotion.new()
	input.device = id
	input.axis = axis
	input.axis_value = strength
	g._input(input)


func tuning_panels():
	var ui = g.ui
	var panel = g.movement_panel
	ui.open("Settings")
	ui.index = ui.choices(g, ui.page).find("Tuning")
	key(KEY_ENTER)
	check(g.debug and ui.tuning_index(g) == 0, "Settings opens tuning")
	for kind in [0, 1, 2, 3]:
		check(ui.tuning_index(g) == kind, "Tuning sheet %d" % kind)
		if kind in [1, 2]:
			var model = g.sim.combat if kind == 1 else g.sim.movement
			var count = model.ROWS.size()
			var bounds = panel.rows_area(count)
			for i in count:
				var name = model.ROWS.keys()[i]
				var spec = model.ROWS[name]
				var y = bounds.position.y + (i + 0.5) * bounds.size.y / count + 3
				click(Vector2(g.menu_x + 12, y))
				check(panel.selected == i and not model.enabled(spec[4]), "Mouse toggle " + name)
				key(KEY_ENTER)
				check(model.enabled(spec[4]), "Keyboard toggle " + name)
				click(Vector2(g.menu_x + 126, y))
				check(model.values[name] == spec[2], "Maximum " + name)
				pad(2, ui.LEFT)
				check(model.values[name] == spec[2] - spec[3], "Pad slider " + name)
			model.reset()
		else:
			var settings = g.camera.tuning if kind else g.sim.tune
			var limits = g.camera.RANGES if kind else g.LIMITS
			for i in settings.size():
				var name = settings.keys()[i]
				click(Vector2(g.menu_x + 126, 21 + i * 9))
				check(settings[name] == limits[i][1], "Maximum " + name)
				key(KEY_LEFT)
				check(settings[name] == limits[i][1] - limits[i][2], "Keyboard slider " + name)
				pad(2, ui.DOWN)
			if kind:
				g.camera_button(2)
			else:
				g.tuning_button(4)
		key(KEY_BRACKETRIGHT)
	click(Vector2(g.menu_x + 50, 11))
	stick(5, JOY_AXIS_LEFT_Y, 0.9)
	stick(5, JOY_AXIS_LEFT_Y, 0)
	pad(2, ui.DOWN)
	check(panel.controller == 5 and panel.selected == 1, "The editing stick owns the panel")
	pad(5, ui.CANCEL)
	key(KEY_UP)
	check(
		ui.page == "Settings" and ui.choices(g, ui.page)[ui.index] == "Party",
		"Return to Settings from tuning"
	)
	key(KEY_ENTER)
	ui.index = ui.choices(g, ui.page).find("Glitch pool")
	pad(2, ui.OKAY)
	pad(2, ui.CANCEL)
	check(
		ui.page == "Party" and ui.choices(g, ui.page)[ui.index] == "Glitch pool", "Party hierarchy"
	)
	key(KEY_ESCAPE)
	ui.index = 0
	key(KEY_ENTER)
	var old = g.bindings.adaptive
	pad(2, JOY_BUTTON_Y)
	check(g.audio_panel.opened and g.bindings.adaptive != old, "Pad adaptive music")
	click(g.audio_panel.WINDOW.position + g.audio_panel.ADAPT.get_center())
	check(g.bindings.adaptive == old, "Mouse adaptive music")
	pad(2, ui.CANCEL)
	key(KEY_DOWN)
	key(KEY_ENTER)
	ui.index = ui.choices(g, ui.page).find("Debug text")
	key(KEY_ENTER)
	for i in g.diagnostics.flags.size():
		pad(2, ui.OKAY)
		check(g.diagnostics.flags.values()[i], "Diagnostic toggle %d" % i)
		key(KEY_ENTER)
		pad(2, ui.DOWN)
	key(KEY_ESCAPE)
	check(
		ui.page == "Display" and ui.choices(g, ui.page)[ui.index] == "Debug text",
		"Return to display"
	)
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://ui-flow-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = "user://ui-flow-mix-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	check(g.letters.has("A") and g.letters.size() == g.FONT.size(), "Menu glyphs initialized")
	g.muted = true
	var ui = g.ui
	var roster = g.roster
	var net = g.net
	g.connection(2, true)
	g.connection(5, true)
	pad(2, ui.OKAY)
	check(roster.card_hints(g, true) == [["←→", "CAT"], ["↑↓", "COLOR"]], "Pad card hints")
	pad(2, JOY_BUTTON_LEFT_STICK)
	for button in [JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_START]:
		pad(2, button)
		check(
			g.wardrobe.cards[0] != null and not roster.focus and not ui.page and g.mode == "lobby",
			"Wardrobe retains pad focus"
		)
	pad(2, ui.CANCEL)
	pad(2, ui.OKAY)
	check(roster.card_hints(g, true).is_empty(), "Menu directions belong to the menu owner")
	pad(2, ui.CANCEL)
	pad(5, ui.OKAY)
	key(KEY_1)
	key(KEY_2)
	check(roster.card_hints(g, false)[1] == ["WS/↑↓", "COLOR"], "Both keyboard layouts")
	pad(2, ui.OKAY)
	pad(2, ui.RIGHT)
	pad(5, ui.DOWN)
	key(KEY_S)
	key(KEY_RIGHT)
	check(g.devices == [2, 5, -2, -1], "All four inputs have a seat")
	check(roster.card_hints(g, true)[1] == ["↑↓", "COLOR"], "Other seats can edit colours")
	check(roster.cursor(g, 0) == "menu" and roster.action == 1, "Seat one steers the menu")
	check(
		roster.cursor(g, 1) == "color" and roster.cursor(g, 2) == "color",
		"Independent tint pointers"
	)
	check(
		roster.cursor(g, 3) == "cat" and g.sim.party.skins[3] == 4, "Arrows change only their cat"
	)
	pad(5, ui.OKAY)
	check(roster.driver == 2 and roster.action == 1 and not ui.page, "No focus theft")
	pad(5, ui.CANCEL)
	check(
		roster.cursor(g, 0) == "menu" and roster.cursor(g, 1) == "color",
		"Markers follow devices after removal"
	)
	pad(2, ui.CANCEL)
	key(KEY_BRACKETRIGHT)
	check(roster.focus and roster.action == 2, "Keyboard lobby tabs")
	key(KEY_ENTER)
	check(ui.page == "Bots", "Keyboard opens Bots")
	key(KEY_ENTER, true)
	check(g.devices.size() == 3, "Holding confirm cannot add a bot")
	click(Vector2(294, 12))
	check(ui.page == "Arena", "Right shoulder glyph is clickable")
	click(Vector2(29, 12))
	check(ui.page == "Bots", "Left shoulder glyph is clickable")
	key(KEY_ESCAPE)
	check(
		roster.focus and roster.actions(g)[roster.action] == "Bots" and roster.driver == -1,
		"Keyboard returns to current lobby sheet"
	)
	key(KEY_ESCAPE)
	click(Vector2(150, 126))
	check(not ui.page, "Gap below player cards is clear")
	click(Vector2(150, 142))
	check(ui.page == "Arena", "Lower edge of the arena button responds")
	key(KEY_ESCAPE)
	net.role = "client"
	net.pad = -2
	check(roster.card_hints(g, false)[1] == ["WS", "COLOR"], "Guest sees only local keys")
	net.pad = null
	net.role = "local"
	ui.open("Rules")
	# Model a draw pass in headless mode. The arrows at both ends of a
	# selector appear in the right half of the same button.
	ui.layout_page = ui.page
	ui.pointer = [Rect2(59, 31, 202, 9)]
	click(Vector2(211, 35))
	check(g.sim.party.variant == 2, "Left arrow on right-aligned selector")
	click(Vector2(250, 35))
	check(g.sim.party.variant == 0, "Right arrow on right-aligned selector")
	click(Vector2.ZERO, MOUSE_BUTTON_RIGHT)
	check(ui.page.is_empty(), "Right click returns")
	ui.open("Display")
	check(
		g.bindings.auto_replay and g.bindings.impacts and not g.bindings.rumble, "Feedback defaults"
	)
	for row in ui.FEEDBACK:
		ui.index = ui.choices(g, ui.page).find(row)
		pad(2, ui.OKAY)
	var restored = preload("res://code/ui/bindings.gd").new()
	restored.path = g.bindings.path
	restored.setup(g.KEYS)
	check(
		not restored.auto_replay and not restored.impacts and restored.rumble,
		"Feedback persistence"
	)
	ui.open("Controller guide")
	var diagram = ui.guide_art.assignments(g.bindings)
	var guide = GuideLabels.new()
	guide.bindings = g.bindings
	ui.guide_art.wing(guide, ui.guide_art.RIGHT_WING, diagram, 232)
	check(
		guide.labels == ["RT", "Fire", "RB", "Throw", "Y", "Grab", "X", "Fire", "B", "Meow", "A", "Jump"],
		"Guide displays both fire buttons separately from Throw"
	)
	guide.free()
	g.bindings.bind(2, 4, JOY_BUTTON_Y)
	g.bindings.bind(2, 6, JOY_BUTTON_RIGHT_STICK)
	g.bindings.bind(2, 2, 100)
	diagram = ui.guide_art.assignments(g.bindings)
	check(diagram.Y == "Jump" and diagram.A == "Grab", "Guide follows swapped buttons")
	check(diagram.RS == "Fire" and diagram.LT == "Aim up", "Guide shows stick clicks and LT")
	check(not diagram.has("RT") and not diagram.has("X"), "Guide drops unbound fire controls")
	g.bindings.reset(2)
	key(KEY_RIGHT)
	check(ui.index == 1, "Horizontal guide follows arrows")
	pad(2, ui.LEFT)
	pad(2, ui.OKAY)
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(ui.capturing, "Capturing button")
	click(ui.CANCEL_BIND.get_center())
	check(not ui.capturing, "Mouse cancels a binding")
	ui.open("Network")
	ui.act(g, "Join", 1, 0)
	click(ui.keypad_rect(1).get_center())
	click(ui.keypad_rect(10).get_center())
	check(net.address == "2.", "Mouse can enter IPv4 digits and separator")
	click(ui.KEYPAD_DELETE.get_center())
	check(net.address == "2", "Mouse backspace")
	click(ui.KEYPAD_BACK.get_center())
	check(not net.editing and ui.page == "Network" and ui.index == 1, "Back restores Join")
	ui.act(g, "Diagnostics", 1, 0)
	click(ui.net_rect(0).get_center() + Vector2(16, 0))
	click(ui.net_rect(1).get_center() + Vector2(16, 0))
	check(net.lag == 25 and net.loss == 5, "Mouse adjusts network delay and loss")
	click(ui.net_rect(2).get_center())
	check(net.lag == 0 and net.loss == 0, "Mouse resets diagnostic controls")
	click(ui.NET_CLOSE.get_center())
	check(not net.panel and ui.page == "Network" and ui.index == 2, "Close restores Diagnostics")
	tuning_panels()
	g.mode = "over"
	ui.sync(g)
	ui.open("Replay")
	click(Vector2(280, 10))
	check(not ui.page, "Pointer closes manual replay")
	g.free()
	print("UI flow: ", failures, " failures")
	quit(failures)
