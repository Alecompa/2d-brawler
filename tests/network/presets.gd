extends SceneTree

var game
var net
var host
var start
var initial = false
var applied = 0
var synced = false
var launched = 0


func _initialize():
	setup.call_deferred()


func setup():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://presets-%s.cfg" % OS.get_process_id()
	root.add_child(game)
	game.muted = true
	host = OS.get_cmdline_user_args()[0] == "host"
	game.toggle_device(-2)
	game.roster.home.party = true
	game.roster.home.go(game, "lobby")
	var p = game.ui.presets
	p.store.prefix = "user://net-%s-" % OS.get_process_id()
	var s = game.sim
	if host:
		game.roster.home.game_type = 2
		game.roster.lineup.cycle(1)
		game.roster.lineup.friendly = true
		game.roster.rotation = [8,2,1]
		s.tune.Wins = 7
		s.party.rules["Ghost cats"] = false
		s.toggle_combat("Katana")
		s.starter = 17
		p.store.save_slot(game, 0, "SUNDAY", false)
		game.roster.home.game_type = 0
		game.roster.lineup.cycle(-1)
		game.roster.lineup.friendly = false
		game.roster.rotation = []
		s.tune.Wins = 2
		s.party.rules["Ghost cats"] = true
		s.toggle_combat("Katana")
		s.starter = -1
	else:
		game.roster.rotation = [5]
	net = game.net
	net.address = "127.0.0.1"
	net.lag = 50
	net.loss = 10
	net.open_session(host)
	net.panel = false
	start = Time.get_ticks_msec()


func end(ok):
	print("Preset host ", host, " initial ", initial, " synced ", synced, " launch ", game.mode)
	net.leave()
	if not host:
		ok = ok and game.roster.rotation == [5] and game.sim.combat.enabled("Katana")
	if not ok:
		push_error("Preset sync or guest restoration failed")
	quit(int(not ok))


func _process(_dt):
	if not net:
		return false
	var now = Time.get_ticks_msec()
	if host and launched:
		if now - launched > 900:
			end(true)
		return false
	if now - start > 10000:
		end(false)
		return false
	var s = game.sim
	var r = game.roster
	var p = game.ui.presets
	if game.mode == "lobby":
		if game.devices.size() == 2 and r.hot(game) and s.tune.Wins == 2:
			initial = true
			if not host:
				p.begin(game)
				if game.ui.page == "Presets" or p.store.save_slot(game, 0, "GUEST", true):
					end(false)
					return false
		if host and initial and not applied and net.links.size() == 1 and net.links.values()[0].latest > 85:
			p.begin(game)
			p.activate(game)
			applied = now
		if r.teams(game):
			var t = r.setup(game)
			synced = t.sides == [0,0,1,1] and t.friendly and r.rotation == [8,2,1] and s.tune.Wins == 7
			synced = synced and s.combat.preview and not s.combat.enabled("Katana") and s.starter == 17
			synced = synced and not s.party.rules["Ghost cats"] and not r.hot(game)
		if host and applied and now - applied > 800:
			game.launch()
	elif game.mode == "ready":
		var ok = initial and synced and s.teams.active and s.map == 8 and game.devices.count(game.BOT) == 2
		if host and ok:
			# Leave the host alive long enough to deliver Ready. Guest departure
			# then takes a Teams host back to Cat Select.
			launched = now
		else:
			end(ok)
	return false
