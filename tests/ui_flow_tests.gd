extends SceneTree

var g
var failures = 0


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


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://ui-flow-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = "user://ui-flow-mix-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	var ui = g.ui
	var roster = g.roster
	var net = g.net
	g.connection(2, true)
	g.connection(5, true)
	pad(2, ui.OKAY)
	pad(5, ui.OKAY)
	key(KEY_1)
	key(KEY_2)
	pad(2, ui.OKAY)
	pad(2, ui.RIGHT)
	pad(5, ui.DOWN)
	key(KEY_S)
	key(KEY_RIGHT)
	check(g.devices == [2, 5, -2, -1], "All four inputs have a seat")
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
	g.mode = "over"
	ui.sync(g)
	ui.open("Replay")
	click(Vector2(280, 10))
	check(not ui.page, "Pointer closes manual replay")
	g.free()
	print("UI flow: ", failures, " failures")
	quit(failures)
