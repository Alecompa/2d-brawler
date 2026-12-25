extends SceneTree

# Launch in separate headless processes with -- host and -- client.
var a
var net
var server
var start_time
var phase = 0
var started = 0
var jumped = false
var moved = false
var picked = false
var fired = false
var synced = false
var saw_pause = false
var saw_round = false
var picked_cat = false
var lab = false
var thrown = false
var burned = false


func _initialize():
	start.call_deferred()


func key(code, unicode = 0):
	var e = InputEventKey.new()
	e.keycode = code
	e.unicode = unicode
	e.pressed = true
	a._input(e)


func start():
	a = load("res://scenes/arena.tscn").instantiate()
	a.bindings.path = "user://network_tests-%d.cfg" % OS.get_process_id()
	root.add_child(a)
	a.roster.title = false
	a.toggle_device(-2)
	a.muted = true
	net = a.net
	server = OS.get_cmdline_user_args()[0] == "host"
	a.sim.combat.preview = not server
	if server:
		key(KEY_H)
		key(KEY_N)
	else:
		key(KEY_J)
		for ch in "127.0.0.1":
			key(ch.unicode_at(0), ch.unicode_at(0))
		key(KEY_ENTER)
	if server:
		a.toggle_device(-1)
		a.bots(1, 0)
		a.roster.selecting_color[-1] = true
	key(KEY_N)
	key(KEY_BRACKETRIGHT)
	key(KEY_BRACKETRIGHT)
	key(KEY_EQUAL)
	key(KEY_EQUAL)
	key(KEY_N)
	if net.loss != 10 or net.lag != 50 or net.panel:
		push_error("Network panel controls failed")
		quit(1)
		return
	start_time = Time.get_ticks_msec()
	print("START ", net.role, " ", net.notice)


func press(key, down):
	var e = InputEventKey.new()
	e.physical_keycode = key
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _process(_dt):
	if net == null:
		return false
	var now = Time.get_ticks_msec()
	if now - start_time > 14000 or net.role == "local":
		print(
			"FAIL phase ",
			phase,
			" ",
			net.notice,
			" ",
			[jumped, moved, picked, fired, synced, saw_pause, saw_round, lab, thrown, burned]
		)
		quit(1)
		return false
	if server:
		if (
			phase == 0
			and a.devices.size() == 4
			and net.received > 5
			and a.sim.party.skins[3] == 7
			and a.sim.party.colors[3] == 4
			and a.roster.cursor(a, 3) == "color"
		):
			phase = 1
			a.sim.practice = true
			a.launch()
			a.sim.round_no = 0
			a.sim.next(a.sim.MEDIUM)
			# Weapons start far away and rounds rest for seconds. Neither fits the script.
			a.sim.duel.toggle("Long rest")
			a.sim.combat.loose(a.sim, a.sim.players[3].pos, 0, a.sim.LOAD[0])
			a.reset_view()
			a.brains[2].delay = 100
			started = now
		if phase == 1:
			var p = a.sim.players[3]
			moved = moved or p.pos.x < p.home.x - 35
			jumped = jumped or p.pos.y < p.home.y - 45
			picked = picked or p.gun >= 0
			fired = fired or (p.gun >= 0 and p.ammo < a.sim.LOAD[p.gun])
			if now - started > 3400 and moved and jumped and picked and fired:
				phase = 2
				a.paused = true
				started = now
		elif phase == 2 and now - started > 400:
			phase = 4
			a.sim.movement.values["Dash speed"] = 1750
			a.sim.movement.toggle("Cling")
			a.sim.starter = 5
			a.sim.combat.values["Throw speed"] = 1300
			a.sim.party.rules.Glitches = 5
			a.sim.combat.preview = true
			a.train()
			a.sim.dojo.hit(a.sim, a.sim.dojo.targets[0], 3)
			a.sim.events.clear()
			a.brains[2].delay = 100
		elif phase == 4 and a.sim.players[3].strafe and a.sim.players[3].gun == -1:
			phase = 5
			started = now
			print("HOST PASS guest throw")
		elif phase == 5 and now - started > 350:
			phase = 3
			print("HOST PASS guest walks backwards")
			a.sim.next(a.sim.MEDIUM)
			a.sim.round_no = 1
			a.reset_view()
			a.paused = false
			a.sim.practice = false
			for i in [1, 2, 3]:
				a.sim.kill(a.sim.players[i])
		elif phase == 3 and a.sim.round_no == 2 and a.devices[3] == a.BOT:
			print("HOST PASS input, jump, grab, fire, score, disconnect bot ", net.received)
			quit()
	else:
		if net.own == 3 and a.mode == "lobby" and not picked_cat:
			if a.roster.cursor(a, 1) != "color" or a.roster.cursor(a, 2) != "":
				push_error("Remote host cursor or bot marker")
				quit(1)
				return false
			for j in 4:
				key(KEY_D)
			key(KEY_S)
			picked_cat = true
		if phase == 0 and net.own == 3 and a.mode == "play":
			if (
				a.sim.combat.preview
				or a.bot_level(2) != 0
				or a.sim.map != a.sim.MEDIUM
				or a.sim.bounds.x != 1920
				or a.COLORS[3] != a.PALETTE[4]
			):
				push_error("Remote medium map mismatch")
				quit(1)
				return false
			key(KEY_F3)
			if a.ui.tuning.visible_buttons(a).has(6) or a.ui.tuning.visible_buttons(a).has(7):
				push_error("Client has host map controls")
				quit(1)
				return false
			a.ui.tuning.activate(a, 5)
			key(KEY_F3)
			phase = 1
			press(KEY_G, true)
			started = now
		if phase == 1 and now - started > 160:
			phase = 2
			press(KEY_G, false)
			press(KEY_A, true)
			press(KEY_SPACE, true)
			press(KEY_H, true)
		if phase == 2:
			var p = a.sim.players[3]
			if now - started < 225 and p.pos.y < p.home.y:
				jumped = true
			if now - started > 520:
				press(KEY_A, false)
				press(KEY_SPACE, false)
				press(KEY_H, false)
				phase = 3
		if phase == 3:
			if a.sim.map == a.sim.TRAINING and not lab:
				if (
					not a.sim.practice
					or not a.sim.dojo.active
					or a.sim.bounds != Vector2(3840, 2160)
					or a.sim.machines.movers.size() != 3
					or a.sim.fixed_count != 18
					or a.sim.dojo.targets.size() != 22
					or a.sim.dojo.hits[3] != 1
					or a.sim.dojo.targets[0].owner != 3
					or a.sim.dojo.targets[0].cooldown <= 0
					or a.sim.dojo.targets[4].pos == a.sim.dojo.targets[4].origin
					or a.sim.movement.values["Dash speed"] != 1750
					or a.sim.movement.enabled("Cling")
					or a.sim.combat.values["Throw speed"] != 1300
					or not a.sim.duel.active
					or a.sim.duel.on("Long rest")
					or a.sim.party.rules.Glitches != 5
					or a.sim.party.skins[3] != 7
				):
					push_error("Training settings mismatch")
					quit(1)
					return false
				key(KEY_F5)
				if a.movement_panel.opened:
					quit(1)
					return false
				lab = true
				press(KEY_SPACE, true)
				press(KEY_SHIFT, true)
				press(KEY_F, true)
			for shot in a.sim.shots:
				if shot.thrown and shot.gun == 5:
					thrown = true
			burned = burned or a.sim.fuse > 0
			saw_pause = saw_pause or a.paused
			synced = synced or (a.sim.scores[0] == 1 and a.mode == "result")
			saw_round = saw_round or a.sim.round_no == 2
			if (
				saw_pause
				and synced
				and saw_round
				and not a.sim.dojo.active and a.sim.dojo.targets.is_empty()
				and lab
				and thrown
				and burned
				and jumped
				and net.rtt >= 90
				and net.skipped > 0
				and not a.camera.dynamic
			):
				print(
					"CLIENT PASS prediction, pause, round, score, RTT ",
					net.rtt,
					" gaps ",
					net.skipped,
					" RX ",
					net.rate
				)
				net.leave()
				quit()
	return false
