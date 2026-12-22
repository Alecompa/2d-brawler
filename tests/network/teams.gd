extends SceneTree

var game
var net
var host
var count
var start
var joined = false
var ready = false
var wiped = false
var scored = false
var finished = 0
var rematch = false
var returned = 0


func _initialize():
	setup.call_deferred()


func setup():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://teams-%s.cfg" % OS.get_process_id()
	var via_steam = "--steam" in OS.get_cmdline_user_args()
	if via_steam:
		game.net.steam = preload("res://tests/fixtures/steam.gd").new()
	root.add_child(game)
	game.muted = true
	game.bindings.auto_replay = false
	var role = OS.get_cmdline_user_args()[0]
	host = role.begins_with("host")
	count = role.right(1).to_int()
	game.toggle_device(-2)
	game.roster.home.party = host or via_steam
	game.roster.home.game_type = 2
	game.roster.home.go(game, "lobby")
	if host:
		game.roster.lineup.cycle(1)
		game.roster.lineup.friendly = true
	game.sim.tune.Wins = 1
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


func end(ok):
	print("Teams ", count, " seat ", net.own, " joined ", joined, " ready ", ready,
		" draw ", wiped, " point ", scored, " over ", finished, " rematch ", rematch, " setup ", returned)
	if not ok:
		push_error("Teams failed %s %s %s" % [game.mode, game.sim.scores, net.notice])
	net.leave()
	quit(int(not ok))


func _process(_dt):
	if not net:
		return false
	var now = Time.get_ticks_msec()
	if returned:
		if now - returned > (500 if host else 260):
			end(true)
		return false
	if now - start > 16000:
		end(false)
		return false
	var s = game.sim
	var t = s.teams
	if game.mode == "lobby":
		var setup = game.roster.setup(game)
		if rematch:
			if game.devices.size() == 3 and setup.sides == [0,1,1,0] and not t.active:
				returned = now
			return false
		if game.roster.teams(game) and setup.sides == [0,0,1,1] and setup.friendly:
			joined = true
		if host and net.links.size() == count - 1 and net.links.values().all(func(link): return link.latest > 36):
			game.launch()
		return false
	if not t.active or t.sides != [0,0,1,1] or not t.friendly or game.devices.size() != 4:
		end(false)
		return false
	if game.mode == "ready" and s.round_no == 1 and s.scores == [0,0,0,0]:
		ready = game.devices.count(game.BOT) == 4 - count
		if finished:
			rematch = true
	if host and game.mode == "play" and s.elapsed > 0.06 and not finished:
		for i in ([0,1,2,3] if s.round_no == 1 else [0,2,3]):
			s.kill(s.players[i])
	if game.mode == "result":
		if s.round_no == 1 and s.scores == [0,0,0,0] and s.winner == -1:
			wiped = true
		if s.round_no == 2 and s.scores == [1,1,0,0] and s.winner == 1:
			scored = true
	if game.mode == "over" and not finished and game.series.wins == [1,0,0,0]:
		var expected = int(host or net.own == 1)
		if game.collection.profiles[0].counts[7] == expected and s.champion() == 0:
			finished = now
	if host and finished and game.mode == "over" and now - finished > 650:
		game.launch()
	if rematch and game.mode == "play":
		if not (joined and ready and wiped and scored):
			end(false)
		elif net.own == 1:
			end(true)
	return false
