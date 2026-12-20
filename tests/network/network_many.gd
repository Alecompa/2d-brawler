extends SceneTree
# Three independent clients must receive the right seat and share one lobby.
var a
var n
var start
var server
var tested = false
var ready_at = 0
var expected = 0
var saw_rules = false
var saw_break = false


func _initialize():
	run.call_deferred()


func run():
	a = load("res://scenes/arena.tscn").instantiate()
	root.add_child(a)
	a.roster.title = false
	a.toggle_device(-2)
	n = a.net
	a.muted = true
	start = Time.get_ticks_msec()
	server = OS.get_cmdline_user_args()[0] == "host"
	n.address = "127.0.0.1"
	if server:
		a.sim.party.variant = a.sim.party.Variant.CHAOS
		a.sim.party.fixed_rounds = true
		a.sim.tune.Wins = 7
		a.sim.party.pool = [1]
		a.roster.stage = a.sim.LARGE
	n.open_session(server)
	n.panel = false


func _process(dt):
	if not n:
		return false
	var t = Time.get_ticks_msec()
	if t - start > 9000:
		print("FAIL ", n.role, " ", n.notice, " ", n.received)
		quit(1)
		return false
	if server:
		# A join resets all links. Wait for every guest to receive the new lobby.
		if (
			not tested
			and n.links.size() == 3
			and n.links.values().all(func(link): return link.latest >= 12)
		):
			tested = true
			a.sim.practice = true
			a.sim.starter = 3
			a.launch()
			a.sim.next(a.sim.LARGE)
			a.reset_view()
			a.camera.dynamic = false
			ready_at = t
		if tested and t - ready_at > 500 and a.sim.scenery.intact(0):
			a.sim.scenery.smash(a.sim, 0, 0)
		if tested and t - ready_at > 3600:
			print("HOST peak ", n.peak, " bytes, clients ", n.links.size())
			var ok = n.links.size() == 3 and n.peak > 0 and n.peak <= 1320
			n.leave()
			quit(0 if ok else 1)
	elif n.own > 0 and a.mode == "lobby" and not saw_rules:
		a.ui.open("Rules")
		a.ui.act(a, "Mode", 1, -2)
		a.ui.act(a, "Target", 1, -2)
		saw_rules = (
			a.sim.party.variant == a.sim.party.Variant.CHAOS
			and a.sim.party.fixed_rounds
			and a.sim.tune.Wins == 7
			and a.roster.stage == a.sim.LARGE
			and a.sim.party.pool == [1]
		)
		a.ui.open("")
	elif n.own > 0 and a.mode == "play":
		if a.sim.map == a.sim.LARGE and not a.sim.scenery.intact(0):
			saw_break = true
		if not tested:
			var e = InputEventKey.new()
			e.physical_keycode = KEY_F
			e.pressed = true
			Input.parse_input_event(e)
			tested = true
			expected = n.own
		if (
			a.sim.shots.size() > 0
			and a.devices.size() == 4
			and a.sim.players[expected].ammo < 4
			and a.sim.map == a.sim.LARGE
			and a.sim.bounds.x == 2560
			and a.camera.dynamic
			and a.sim.party.glitch == 1
			and saw_rules
		):
			ready_at = 1
	elif n.role == "local":
		print(
			"CLIENT ",
			expected,
			" synchronized ",
			ready_at,
			" rules ",
			saw_rules,
			" break ",
			saw_break,
			" ",
			n.notice
		)
		quit(
			(
				0
				if (
					ready_at
					and saw_break
					and a.devices == [-2]
					and a.sim.tune.Wins == 5
					and not a.sim.party.fixed_rounds
					and a.roster.stage == -1
					and a.sim.starter == -1
					and a.sim.scenery.broken == 0
				)
				else 1
			)
		)
	return false
