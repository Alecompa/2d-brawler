extends SceneTree

# Optional single-account integration check. Never lists or invites friends.
func _initialize():
	run.call_deferred()


func run():
	if not "--private-host-test" in OS.get_cmdline_user_args():
		quit(1)
		return
	var game = load("res://scenes/arena.tscn").instantiate()
	root.add_child(game)
	var s = game.net.steam
	if not s.available:
		print("SKIP ", s.status)
		quit(2)
		return
	game.roster.home.go(game, "lobby")
	game.toggle_device(-2)
	for variant in ["Classic", "Hot Potato", "Losers Pick", "Teams"]:
		game.roster.home.party = variant != "Classic"
		game.roster.home.game_type = ["Hot Potato", "Losers Pick", "Teams"].find(variant)
		game.roster.home.go(game, "lobby")
		game.ui.open("Network")
		game.ui.act(game, "Host on Steam", 1, -2)
		var expires = Time.get_ticks_msec() + 18000
		while s.busy() and Time.get_ticks_msec() < expires:
			await process_frame
		if not s.active() or game.net.role != "host":
			print("FAIL host ", game.net.notice)
			quit(1)
			return
		await create_timer(0.7).timeout
		if not s.active() or s.api.getLobbyData(s.lobby, s.KEY) != s.advertised or not s.member(s.account):
			print("FAIL metadata")
			quit(1)
			return
		game.bots(1)
		game.launch()
		await create_timer(1.7).timeout
		if not s.active() or game.mode != "play" or "|play|" not in s.advertised:
			print("FAIL start")
			quit(1)
			return
		var flags = [game.sim.potato.active, game.sim.pick.active, game.sim.teams.active]
		if flags != [variant == "Hot Potato", variant == "Losers Pick", variant == "Teams"]:
			print("FAIL wrong mode ", variant)
			quit(1)
			return
		game.lobby()
		while game.devices.size() > 2:
			game.bots(-1)
		await create_timer(0.6).timeout
		if "|lobby|2" not in s.advertised:
			print("FAIL reopen")
			quit(1)
			return
		game.net.leave()
		game.bots(-1)
		if game.devices != [-2] or s.active() or game.net.role != "local":
			print("FAIL teardown")
			quit(1)
			return
		print("PASS Steam private room ", variant, " / play / lobby / leave")
		await create_timer(0.6).timeout
	quit()
