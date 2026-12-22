extends SceneTree

var game
var net
var host
var count
var start


func _initialize():
	call_deferred("setup")


func open_party(mode, configure: Callable):
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://party-%s.cfg" % OS.get_process_id()
	var via_steam = "--steam" in OS.get_cmdline_user_args()
	if via_steam:
		game.net.steam = preload("res://tests/fixtures/steam.gd").new()
	root.add_child(game)
	game.muted = true
	var role = OS.get_cmdline_user_args()[0]
	host = role.begins_with("host")
	count = role.right(1).to_int()
	game.toggle_device(-2)
	game.roster.home.party = host or via_steam
	game.roster.home.game_type = mode
	game.roster.home.go(game, "lobby")
	configure.call()
	net = game.net
	net.address = "127.0.0.1"
	net.lag = 50
	net.loss = 10
	if via_steam:
		net.steam.party_room(role)
	else:
		net.open_session(host)
	net.panel = false
	start = Time.get_ticks_msec()
