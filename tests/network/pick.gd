extends SceneTree

var game
var net
var host
var count
var start
var joined = false
var dealt = 0
var moved = false
var locked = false
var applied = false
var finished = 0
var departure_at = 0


func _initialize():
	setup.call_deferred()


func setup():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://pick-%s.cfg" % OS.get_process_id()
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
	game.roster.home.game_type = 1
	game.roster.home.go(game, "lobby")
	game.roster.rotation = [0]
	game.sim.tune.Wins = 2 if count == 2 else 3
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


func key(code):
	var event = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	game._input(event)


func end(ok):
	print("Pick ", count, " ", net.role, " ", net.own, " joined ", joined, " dealt ", dealt,
		" moved ", moved, " locked ", locked, " applied ", applied, " finish ", finished, " peak ", net.peak)
	if not ok:
		push_error("Pick session failed %s %s %s" % [game.mode, game.sim.pick.snapshot(), net.notice])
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
	if now - start > 15000:
		end(false)
		return false
	var s = game.sim
	var h = s.pick
	if game.mode == "lobby":
		joined = joined or (game.roster.picking(game) and (host or net.own > 0))
		if host and net.links.size() == count - 1 and net.links.values().all(func(link): return link.latest > 22):
			game.launch()
		return false
	if host and game.mode == "play" and s.elapsed > 0.15 and not finished:
		for i in range(1, count):
			s.kill(s.players[i])
	if game.mode == "pick" and s.round_no == 1:
		if h.cards != [1, 4, 5] or h.picker != 1 or h.ticks <= 0 or h.ticks > h.LIMIT:
			end(false)
			return false
		if not dealt:
			dealt = now
			key(KEY_D)
			if net.own != 1:
				key(KEY_SPACE)
				if game.cards.command:
					end(false)
					return false
		if h.cursor == 1 and not h.chosen:
			moved = true
		if net.own == 1 and moved and now - dealt > 450:
			key(KEY_SPACE)
		if h.chosen == 4:
			locked = true
	if game.mode == "ready" and s.round_no == 2:
		applied = s.party.glitch == 4 and s.loot.is_empty() and h.picker == -1
	var ok = joined and dealt and moved and locked and applied
	if count == 2:
		if game.mode == "over" and not finished and s.scores[0] == 2:
			finished = now
		if host and finished and game.mode == "over" and now - finished > 500:
			game.launch()
		if finished and game.mode == "ready" and h.active and s.party.glitch == 0 and s.scores[0] == 0:
			if ok:
				departure_at = now
			else:
				end(false)
	elif game.mode == "pick" and s.round_no == 2 and net.own == 1:
		end(ok and h.picker == 1)
	elif game.mode == "ready" and s.round_no == 3 and game.devices[1] == game.BOT:
		if ok and s.party.glitch == 0 and h.cards.is_empty() and h.picker == -1:
			departure_at = now
		else:
			end(false)
	return false
