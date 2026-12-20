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
var saw_motion = false
var saw_return = false
var saw_field = false
var saw_ball = false
var saw_rocket = false
var saw_gap = false
var saw_podium = false
const MIXED = [2, 0, 0, 1, 1, 0, 0]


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
		a.sim.combat.preview = true
		a.sim.party.variant = a.sim.party.Variant.CHAOS
		a.sim.party.fixed_rounds = true
		a.sim.tune.Wins = 7
		a.sim.party.pool = [1]
		a.roster.rotation = [a.sim.LARGE, 3]
	else:
		a.roster.rotation = [7, 0]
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
			and a.collection.looks.count(MIXED) == 3
			and n.links.values().all(func(link): return link.latest >= 12)
		):
			tested = true
			a.sim.practice = true
			a.sim.starter = 3
			a.launch()
			a.reset_view()
			a.camera.dynamic = false
			ready_at = t
		if tested and a.sim.map == a.sim.LARGE and t - ready_at > 500 and a.sim.scenery.intact(0):
			a.sim.scenery.smash(a.sim, 0, 0)
		if tested and t - ready_at > 1950 and a.sim.map == a.sim.LARGE:
			a.sim.next()
			a.reset_view()
			# Send one unobstructed blade across the sky and back.
			var thrower = {id = 0, pos = Vector2(260, 62), slide = 0, gun = a.sim.Combat.BOOMERANG}
			var blade = a.sim.combat.projectile(a.sim, thrower, Vector2(1100, 0), 1.25)
			blade.thrown = true
			blade.ammo = 1
			a.sim.combat.ReturnFire.cast(a.sim, blade)
			var shooter = a.sim.players[0]
			shooter.gun = a.sim.Combat.GRAVITY
			shooter.ammo = 2
			var key = InputEventKey.new()
			key.physical_keycode = KEY_F
			key.pressed = true
			Input.parse_input_event(key)
			thrower.pos = Vector2(220, 152)
			thrower.gun = a.sim.Combat.BALL
			var ball = a.sim.combat.projectile(a.sim, thrower, Vector2.RIGHT, 1)
			a.sim.Combat.Escapes.aim_ball(a.sim, ball, Vector2.RIGHT, 1.0)
			thrower.pos = Vector2(320, 82)
			thrower.gun = a.sim.Combat.ROCKET
			a.sim.combat.projectile(a.sim, thrower, Vector2.RIGHT * 940, 1.65)
		if tested and a.sim.map == 3 and t - ready_at > 2400 and not a.sim.machines.missing(7):
			a.sim.scenery.blast(a.sim, Vector2(44, 190), 0)
		if tested and t - ready_at > 3200 and a.mode != "over":
			a.sim.practice = false
			a.sim.scores = [1, 2, 4, 0]
			a.series.record([0, 2, 5, 0], 2)
			a.series.record(a.sim.scores, 2)
			a.collection.finish(a)
			a.mode = "over"
		if tested and t - ready_at > 3900:
			print("HOST peak ", n.peak, " bytes, clients ", n.links.size())
			var ok = n.links.size() == 3 and n.peak > 0 and n.peak <= 1320
			n.leave()
			quit(0 if ok else 1)
	elif n.own > 0 and a.mode == "lobby" and not saw_rules:
		a.ui.open("Arena")
		a.ui.act(a, "All arenas", 1, -2)
		a.ui.open("Rules")
		a.ui.act(a, "Mode", 1, -2)
		a.ui.act(a, "Target", 1, -2)
		saw_rules = (
			a.sim.party.variant == a.sim.party.Variant.CHAOS
			and a.sim.party.fixed_rounds
			and a.sim.tune.Wins == 7
			and a.roster.rotation == [a.sim.LARGE, 3]
			and a.sim.party.pool == [1]
			and a.sim.combat.preview
		)
		a.ui.open("")
		# Each guest mixes Night Market fur into Big Break through their own card.
		if a.wardrobe.open(a, 0):
			push_error("Guest opened host wardrobe")
		for code in [KEY_C, KEY_D, KEY_S, KEY_D, KEY_C]:
			var event = InputEventKey.new()
			event.keycode = code
			event.pressed = true
			a._input(event)
		# Leave a different preview open. Its contents must never reach the host.
		a.wardrobe.open(a, n.own)
		a.wardrobe.cycle(a, n.own, 1)
	elif n.own > 0 and a.mode == "play":
		if a.sim.map == a.sim.LARGE and not a.sim.scenery.intact(0):
			saw_break = true
		if a.sim.map == 3:
			if a.sim.players[0].gun == a.sim.Combat.GRAVITY and a.sim.players[0].wind > 0.1:
				saw_field = true
			for shot in a.sim.shots:
				if shot.gun == a.sim.Combat.BOOMERANG and shot.banks == 1:
					saw_return = true
				if (
					shot.gun == a.sim.Combat.BALL
					and shot.target == Vector2(940, 130)
					and shot.life > 0
				):
					saw_ball = true
				if shot.gun == a.sim.Combat.ROCKET and shot.life > 0:
					saw_rocket = true
			var deck = a.sim.floors[6]
			if deck[0] > 600 and abs(a.sim.stations[6].pos.x - deck[0] - 120) < 1:
				saw_motion = true
			if (
				a.sim.machines.missing(7)
				and a.sim.land_y(Vector2(100, 200), Vector2(100, 230)) > 210
			):
				saw_gap = true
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
	elif n.own > 0 and a.mode == "over":
		# Switching inputs must not change which local seat receives the equipped look on return.
		if n.pad == -2:
			var change = InputEventKey.new()
			change.keycode = KEY_2
			change.pressed = true
			n.handle(change)
		saw_podium = (
			n.pad == -1
			and a.series.streak == 2 and a.series.wins[2] == 2 and a.series.points[2] == 9
			and a.collection.profiles[0].counts[8] == 1
			and a.collection.looks[n.own] == MIXED
			and a.wardrobe.cards.count(null) == 4
		)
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
			" motion ",
			saw_motion,
			" field ",
			saw_field,
			" escapes ",
			saw_rocket and saw_ball,
			" return ",
			saw_return,
			" gap ",
			saw_gap,
			" ",
			n.notice
		)
		quit(
			(
				0
				if (
					ready_at
					and saw_break
					and saw_motion
					and saw_gap
					and saw_podium
					and saw_return
					and saw_field
					and saw_rocket
					and saw_ball
					and not a.sim.combat.preview
					and a.sim.machines.timers.is_empty()
					and a.devices == [-2]
					and a.collection.looks[0] == MIXED
					and a.sim.tune.Wins == 5
					and not a.sim.party.fixed_rounds
					and a.roster.rotation == [7, 0]
					and a.sim.starter == -1
					and a.sim.scenery.broken == 0
				)
				else 1
			)
		)
	return false
