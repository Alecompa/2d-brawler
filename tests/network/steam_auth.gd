extends SceneTree

var game
var net
var s
var server
var started
var stage = 0


func _initialize():
	start.call_deferred()


func start():
	server = OS.get_cmdline_user_args()[0] == "host"
	game = load("res://scenes/arena.tscn").instantiate()
	net = game.net
	s = preload("res://tests/fixtures/steam.gd").new()
	net.steam = s
	root.add_child(game)
	game.muted = true
	started = Time.get_ticks_msec()
	if server:
		game.roster.home.go(game, "lobby")
		game.toggle_device(-2)
		s.account = s.HOST_ID
		s.wait_for("CREATING LOBBY")
		s.created(1, s.ROOM)
		s.session = s.TOKEN
		s.publish()
	else:
		join(true)


func join(mismatch):
	s.requested(s.ROOM, s.HOST_ID)
	game.ui.act(game, "Join with WASD" if game.devices.is_empty() else "Join game", 1, -2)
	s.joined(s.ROOM, 0, true, 1)
	if mismatch:
		s.session = "bad session"


func _process(_dt):
	if not game:
		return false
	var elapsed = Time.get_ticks_msec() - started
	if elapsed > 13000:
		push_error("Steam auth timeout stage %d, %s %s" % [stage, net.role, net.notice])
		quit(1)
		return false
	if server:
		if elapsed < 1000 and not net.links.is_empty():
			push_error("Wrong session was admitted")
			quit(1)
		if stage == 0 and not net.links.is_empty() and net.received > 3:
			game.launch()
			s.publish()
			stage = 1
		elif stage == 1 and game.mode == "play" and net.links.is_empty():
			if s.api.joinable or game.devices != [-2, game.BOT]:
				push_error("Join lock or bot takeover failed")
				quit(1)
				return false
			game.lobby()
			s.publish()
			net.leave()
			print("HOST PASS admission, lobby lock and bot takeover")
			quit()
	elif stage == 0 and net.role == "local" and elapsed > 1100:
		if not net.links.is_empty() or game.devices != [-2] or net.own != -1:
			push_error("Failed auth leaked a seat")
			quit(1)
			return false
		stage = 1
		join(false)
	elif stage == 1 and game.mode == "play" and net.own == 1 and net.received > 3:
		if s.identities.get(1) != s.HOST_ID or game.ui.page != "":
			push_error("Incorrect host identity or stale modal")
			quit(1)
			return false
		var button = InputEventJoypadButton.new()
		button.button_index = JOY_BUTTON_BACK
		button.pressed = true
		game._input(button)
		if not net.show_players or net.panel or game.debug or net.reading(net.own).x <= 0:
			push_error("Select must show live ping without opening a blocking menu")
			quit(1)
			return false
		var tab = InputEventKey.new()
		tab.keycode = KEY_TAB
		tab.pressed = true
		game._input(tab)
		if net.show_players:
			push_error("Tab should hide players")
			quit(1)
			return false
		net.leave()
		if game.devices != [-2] or not s.identities.is_empty() or net.multiplayer.auth_callback.is_valid():
			push_error("Client cleanup failed")
			quit(1)
			return false
		print("CLIENT PASS reject stale session, retry, seat, input, snapshot, cleanup")
		quit()
	return false
