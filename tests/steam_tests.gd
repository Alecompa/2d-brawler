extends "res://tests/fixtures/scene_suite.gd"


func run():
	var g = load("res://scenes/arena.tscn").instantiate()
	var s = preload("res://tests/fixtures/steam.gd").new()
	g.net.steam = s
	g.bindings.path = "user://steam-test.cfg"
	root.add_child(g)
	g.muted = true
	var traffic = g.net.Traffic.new()
	check(traffic.loss_percent() == -1, "Unknown loss before samples")
	for i in 18:
		traffic.record(2 if i == 0 else 0, 60 if i % 2 == 0 else 80)
	check(traffic.loss_percent() == 10 and traffic.jitter > 0, "Sequence gaps and RTT variation")
	check(traffic.bars(Vector3i(45, 10, 0)) == 1, "High uplink loss reduces bars")
	for i in 120:
		traffic.record(0, 42)
	check(traffic.loss_percent() == 0 and traffic.ping == 42, "Window recovers after loss")
	check(traffic.bars(Vector3i(42, 0, 0)) == 4, "Healthy link")
	check(traffic.bars(Vector3i(-2, 0, 0)) == 0, "Stale connection")
	var ui = g.ui
	g.pads = []
	var initial = s.api.data
	s.owner = s.HOST_ID
	check(s.read_room(initial) == "", "Compatible room accepted")
	for data in [
		initial.replace("fuse-cats", "spacewar"), initial.replace("test", "other"),
		initial.replace("|%d|" % s.Wire.VERSION, "|0|"), initial.replace(str(s.HOST_ID), str(s.GUEST_ID)),
		initial.replace(s.TOKEN, "stale"), initial.replace("lobby", "play"), initial.left(-1) + "0"
	]:
		check(s.read_room(data) != "", "Reject incompatible, full or playing room")
	s.clear()
	s.requested(s.ROOM, s.HOST_ID)
	check(ui.page == "Steam invite" and g.devices.is_empty(), "No seat until confirmation")
	check(ui.choices(g, ui.page)[0] == "Join with WASD", "Keyboard first without a pad")
	var cancel = InputEventJoypadButton.new()
	cancel.button_index = JOY_BUTTON_B
	cancel.pressed = true
	g._input(cancel)
	check(not s.invitation and ui.page.is_empty(), "Controller decline")
	# A connected pad adds a row above WASD, independent of the confirming key.
	g.pads = [3]
	s.requested(s.ROOM, s.HOST_ID)
	check(ui.choices(g, ui.page)[0] == "Join with pad", "Offer connected controller")
	var down = InputEventKey.new()
	down.keycode = KEY_DOWN
	down.pressed = true
	g._input(down)
	check(ui.choices(g, ui.page)[ui.index] == "Join with WASD", "Select keyboard seat")
	var enter = InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	g._input(enter)
	check(s.busy() and ui.page == "Connecting", "Keyboard confirm")
	g._input(cancel)
	s.joined(s.ROOM, 0, true, 1)
	check(s.api.left == [s.ROOM] and not s.busy() and not s.lobby, "Late join cleaned up")
	check(g.devices == [-2] and g.net.role == "local", "Cancel preserves local input")
	s.requested(s.ROOM, s.HOST_ID)
	s.accept(-2)
	s.api.host = s.GUEST_ID
	s.joined(s.ROOM, 0, true, 1)
	check(not s.lobby and not s.busy(), "Refuse ownership transfer")
	s.api.host = s.HOST_ID
	s.requested(s.ROOM, s.HOST_ID)
	s.accept(-2)
	s.joined(s.ROOM, 0, true, 4)
	check(g.net.role == "local" and not s.busy(), "Unavailable lobby")
	s.account = s.HOST_ID
	s.owner = s.HOST_ID
	g.net.role = "host"
	check(s.allowed(2, s.GUEST_ID), "Member with free seat")
	check(not s.allowed(1, s.GUEST_ID) and not s.allowed(2, s.HOST_ID), "Reserved host identity")
	check(not s.allowed(2, s.GUEST_ID + 1), "Non-member")
	s.identities[2] = s.GUEST_ID
	check(not s.allowed(3, s.GUEST_ID), "Duplicate account")
	s.identities.clear()
	g.devices = [-2, -1, g.BOT, g.BOT]
	check(not s.allowed(2, s.GUEST_ID), "Couch players and bots count toward capacity")
	g.mode = "play"
	g.net.role = "local"
	s.requested(s.ROOM, s.HOST_ID)
	check(not s.invitation and ui.page == "", "No invite interrupts active play")
	g.mode = "lobby"
	check(ui.choices(g, "Network").has("Host LAN"), "LAN remains selectable")
	var home = g.roster.home
	var before = [home.party, home.game_type]
	var versus = ui.choices(g, "Network")
	home.party = true
	for kind in 3:
		home.game_type = kind
		check(g.roster.playable(g) and ui.choices(g, "Network") == versus, "Party Night offers the same network choices, game %d" % kind)
	home.party = before[0]
	home.game_type = before[1]
	s.api = null
	check(ui.choices(g, "Network") == ["Host", "Join", "Diagnostics", "Back"], "Portable menu")
	print("Steam admission and invitation failures: ", failures)
	quit(1 if failures else 0)
