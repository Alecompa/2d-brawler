extends SceneTree

var game
var net
var host
var count
var start
var joined = false
var ready = false
var passed = false
var finished = 0
var relit = false
var rematch = false
var departure_at = 0


func _initialize():
	setup.call_deferred()


func setup():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://chase-%s.cfg" % OS.get_process_id()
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
	game.roster.home.go(game, "lobby")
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
	print("Potato ", count, " ", net.role, " ", net.own, " ready ", ready, " pass ", passed,
		" relit ", relit, " result ", finished, " rematch ", rematch, " peak ", net.peak)
	if not ok:
		push_error("Party session failed %s %s" % [game.mode, net.notice])
	net.leave()
	quit(int(not ok))


func _process(_dt):
	if not net:
		return false
	var now = Time.get_ticks_msec()
	if departure_at:
		if now - departure_at > (550 if host else 280):
			end(true)
		return false
	if now - start > 14000:
		end(false)
		return false
	var s = game.sim
	var h = s.potato
	if game.mode == "lobby":
		joined = joined or (game.roster.hot(game) and (host or net.own > 0))
		if host and net.links.size() == count - 1 and net.links.values().all(func(link): return link.latest > 22):
			game.launch()
		return false
	if game.mode == "ready" and h.carrier == 0 and h.ticks == 840:
		ready = true
		if finished:
			rematch = true
	if game.mode == "play":
		if host and not finished:
			if s.elapsed > 0.1 and h.passes == 0:
				s.players[1].pos = s.players[0].pos
			if s.elapsed > 0.8 and h.passes == 1 and h.bursts == 0:
				h.ticks = 1
			if s.elapsed > 1.6 and h.bursts == 1 and count == 4:
				s.kill(s.players[3])
				h.ticks = 1
		if h.carrier == 1 and h.passes == 1 and h.ticks < 840 and h.locks.has(1):
			passed = true
		if h.carrier == 2 and h.bursts == 1 and h.out == [1] and h.ticks > 730:
			relit = true
	if game.mode == "over" and not finished and s.scores[0] == 1 and h.carrier == -1:
		if h.out == ([1] if count == 2 else [1, 3, 2]) and game.series.games == 1:
			finished = now
	if host and finished and game.mode == "over" and now - finished > 500:
		game.launch()
	var ok = joined and ready and passed and (relit or count == 2) and s.scores[0] == 0
	if rematch and count == 2 and (not host or now - finished > 1100):
		end(ok)
	elif rematch and count == 4 and game.mode == "play":
		if host and s.elapsed > 0.15 and h.passes == 0:
			s.players[1].pos = s.players[0].pos
		if net.own == 1 and h.carrier == 1:
			end(ok)
		elif game.devices[1] == game.BOT and h.out == [1] and h.carrier == 2:
			if ok and h.ticks > 730:
				departure_at = now
			else:
				end(false)
	return false
