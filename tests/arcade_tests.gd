extends SceneTree

const D = preload("res://tests/fixtures/delivery.gd")
const PAD = 6
var g
var failures = 0
var held = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func key(code):
	D.key(g, code)


func pad(code):
	D.pad(g, code)


func click_choice(i):
	D.click(g, g.arcade.ticket.rects(g, g.arcade)[i].get_center())


# Send a reproducible pilot's actions through the actual remapped device and
# arena input path. No simulated winners or position edits on clean runs.
func drive(bits):
	var id = g.arcade.human
	var layout = g.bindings.maps[2 if id >= 0 else id + 2]
	for i in 10:
		if not ((held ^ bits) & (1 << i)):
			continue
		var event
		if id >= 0:
			event = InputEventJoypadButton.new()
			event.device = id
			event.button_index = layout[i]
		else:
			event = InputEventKey.new()
			event.keycode = layout[i]
			event.physical_keycode = layout[i]
		event.pressed = bool(bits & (1 << i))
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	held = bits


func play_fight(stride, offset = 0):
	D.settle(g)
	var brain = g.Brain.new(g.arcade.run_seed + offset)
	var locks = 0
	var trace = []
	for i in 3600:
		if g.mode != "play":
			break
		var bits
		if g.sim.roof:
			bits = D.roof_keys(g.sim)
		elif g.sim.crane:
			bits = D.crane_keys(g.sim)
			if g.sim.crane.phase == "warn" and g.sim.crane.age == 0:
				locks += 1
		else:
			bits = brain.controls(g.sim, g.sim.players[0], D.DT)
		drive(bits)
		g.step_game(D.DT)
		if bits != g.bits[0]:
			check(false, "Mapped input %d became %d" % [bits, g.bits[0]])
			break
		if i % stride == 0:
			g._process(stride * D.DT)
		if g.sim.roof:
			trace.append([bits, g.sim.players[0].pos, g.sim.roof.phase, g.sim.roof.hits, g.sim.roof.fallen])
		elif g.sim.crane:
			trace.append([bits, g.sim.players[0].pos, g.sim.crane.phase, g.sim.crane.broken])
		else:
			trace.append([bits, g.sim.players[1].pos, g.bits[1]])
	drive(0)
	check(g.mode == "result" and g.arcade.outcome == 0, "Win " + g.arcade.stop)
	D.settle(g)
	if locks:
		check(locks == (4 if g.arcade.hard else 3), "Clamp locks on each slam")
	return hash(trace)


func finish(winner):
	D.settle(g)
	for p in g.sim.players:
		if p.id != winner:
			g.sim.kill(p)
	g.step_game(D.DT)
	check(g.mode == "result", "Verdict after all hits")
	D.settle(g)


func returned():
	check(g.arcade == null and g.mode == "lobby" and not g.paused, "Back in lobby")
	check(g.roster.home.screen == "solo" and g.roster.home.cursor_index == 3, "Arcade focus")
	check(g.roster.home.reserved.is_empty(), "No reserved seats")


func clean_route(is_pad, stride):
	var accept = func():
		if is_pad:
			pad(g.ui.OKAY)
		else:
			key(KEY_ENTER)
	g.roster.home.go(g, "home", 2)
	accept.call()
	if is_pad:
		pad(g.ui.UP)
	else:
		key(KEY_UP)
	accept.call()
	var r = g.arcade
	r.run_seed = D.MARKET if is_pad else D.FREIGHT
	var start = r.run_seed
	check(r.human == (PAD if is_pad else -2), "Correct device")
	accept.call()
	check(g.sim.map == 3 and g.sim.machines.movers.has(6), "Switchyard shuttle")
	var trace = [play_fight(stride)]
	check(r.page == "fork" and r.stamps == 1, "First stamp")
	if is_pad:
		pad(g.ui.RIGHT)
	accept.call()
	check(g.sim.map == (g.Sim.MEDIUM if is_pad else g.Sim.Arenas.FREIGHT), "Route")
	check(g.devices.size() == (2 if is_pad else 3), "Opponent count")
	check(g.sim.loot.any(func(item): return item.gun == g.Sim.Combat.BOX), "Box supply")
	trace.append(play_fight(stride, 0 if is_pad else 3))
	check(r.page == "duel" and r.stamps == 2, "Route stamp")
	accept.call()
	var first = r.high_path
	for i in 2:
		var kit = 1 if is_pad else g.Sim.Combat.BAT
		check(g.sim.map == g.Sim.Arenas.TRAIN and g.sim.machines.enabled, "Live sign")
		check(g.sim.players[0].gun == kit and g.sim.players[0].ammo == g.Sim.LOAD[kit], "Kit")
		check(r.high_path == (first if i == 0 else not first), "Zip alternates openings")
		trace.append(play_fight(stride))
	check(r.page == "fork" and r.stamps == 3 and r.points == [2, 0], "Two clean exchanges")
	var power = "storm" if is_pad else "orbit"
	if r.fork().front() != power:
		if is_pad:
			pad(g.ui.RIGHT)
		else:
			key(KEY_RIGHT)
	accept.call()
	check(r.stop == power, "Selected power district")
	trace.append(play_fight(stride))
	check(r.page == "boss" and r.stamps == 4, "Crane ticket")
	accept.call()
	check(g.sim.players[0].gun == r.stops[power].reward, "Crane starting kit")
	trace.append(play_fight(stride))
	check(r.page == "fork" and r.stamps == 5, "Upper City")
	var upper = "concert" if is_pad else "canyon"
	if r.fork().front() != upper:
		if is_pad:
			pad(g.ui.RIGHT)
		else:
			key(KEY_RIGHT)
	accept.call()
	check(r.stop == upper, "Upper City selection")
	trace.append(play_fight(stride))
	check(r.page == "rematch", "Summit")
	accept.call()
	check(g.sim.players[0].gun == r.stops[upper].reward, "Rematch kit")
	trace.append(play_fight(stride, 2 if is_pad else 0))
	check(r.page == "finale", "Final ticket")
	accept.call()
	trace.append(play_fight(stride))
	check(r.page == "ending" and r.stamps == 8 and r.punches == 2, "Sunrise")
	accept.call()
	check(r.page == "results" and r.score() == 11000 and r.rank_name() == "S", "Clean score")
	accept.call()
	check(r.page == "intro" and r.run_seed == start and not r.ticks, "Same ticket")
	accept.call()
	finish(0)
	check(r.page == "boarding", "Replay can save before its locked branch")
	accept.call()
	check(r.stop == ("market" if is_pad else "freight"), "Replay remembers branch")
	# Skip to a second result to test drawing a fresh ticket.
	r.punches = 0
	finish(1)
	check(r.page == "results" and r.stamps == 1, "Loss results")
	click_choice(1)
	check(r.page == "intro" and not r.route and r.punches == 2 and r.stamps == 0, "New run")
	check(r.run_seed != start, "New ticket number")
	key(KEY_ENTER)
	finish(0)
	click_choice(r.stops.yard.exits.find("freight" if is_pad else "market"))
	check(r.stop == ("freight" if is_pad else "market"), "Route can change")
	leave()
	return trace


# A second full route after unlocking Night Shift. Zip takes the other
# ticket. All controls, including combat, use the remapped pad layout.
func night_route(stride):
	g.roster.home.go(g,"solo",3)
	pad(g.ui.OKAY)
	var r = g.arcade
	r.run_seed = 3
	check(r.ledger.unlocked(), "Standard victory persists")
	pad(g.ui.UP)
	pad(g.ui.OKAY)
	check(r.hard and r.punches == 1, "Night Shift")
	pad(g.ui.RIGHT)
	pad(g.ui.OKAY)
	check(r.ledger.uniform, "Select courier outfit")
	pad(g.ui.LEFT)
	pad(g.ui.DOWN)
	pad(g.ui.OKAY)
	var trace = [play_fight(stride)]
	if r.fork().front() != "market":
		pad(g.ui.RIGHT)
	pad(g.ui.OKAY)
	trace.append(play_fight(stride,3))
	pad(g.ui.OKAY)
	check(g.sim.players[1].gun == g.Sim.Combat.BAT, "Zip got Freight")
	trace.append(play_fight(stride))
	trace.append(play_fight(stride,4))
	check(r.fork() == ["harbour","storm"], "Alternate power branch")
	pad(g.ui.OKAY)
	trace.append(play_fight(stride,1))
	pad(g.ui.OKAY)
	check(g.sim.crane.hard and g.sim.players[0].gun == 4, "Hard Clamp and double")
	trace.append(play_fight(stride))
	check(r.fork() == ["petal","concert"], "Alternate Upper City")
	pad(g.ui.OKAY)
	trace.append(play_fight(stride,1))
	pad(g.ui.OKAY)
	check(g.sim.players[1].gun == 3 and g.sim.players[0].gun == 6, "Rival takes scatter")
	trace.append(play_fight(stride))
	pad(g.ui.OKAY)
	check(g.sim.roof.hard, "Night rooftop")
	trace.append(play_fight(stride))
	check(r.page == "ending" and r.score() == 10500 and r.rank_name() == "S", "Night clear")
	pad(g.ui.OKAY)
	click_choice(2)
	pad(g.ui.OKAY)
	r = g.arcade
	check(r.ledger.uniform and r.ledger.leaders(true)[0].score == 10500, "Persist outfit and record")
	pad(JOY_BUTTON_X)
	check(r.page == "scores" and not r.board_hard, "Record screen")
	pad(g.ui.OKAY)
	check(r.board_hard and r.ledger.leaders(true)[0].route == "market/harbour/petal", "Hard board")
	pad(JOY_BUTTON_BACK)
	check(r.page == "intro", "Close records with controller Back")
	D.click(g, r.ticket.SETTINGS.get_center())
	check(r.page == "scores", "Open records by pointer")
	D.click(g, r.ticket.BACK.get_center())
	check(r.page == "intro", "Return to ticket by pointer")
	click_choice(5)
	pad(g.ui.CANCEL)
	return trace


func leave():
	if g.mode != "ticket":
		key(KEY_ESCAPE)
		click_choice(g.arcade.ticket.options(g, g.arcade).size() - 1)
	else:
		key(KEY_ESCAPE)
	check(g.arcade.confirming, "Confirm leave")
	key(KEY_ESCAPE)
	check(not g.arcade.confirming, "Keep playing")
	if g.paused:
		click_choice(g.arcade.ticket.options(g, g.arcade).size() - 1)
	else:
		key(KEY_ESCAPE)
	click_choice(1)
	returned()


func couch_state():
	return [g.devices, g.sim.party.skins, g.sim.party.colors, g.sim.party.bot_levels,
		g.collection.looks, g.collection.seats, g.collection.ticks, g.collection.token,
		g.collection.profiles, g.roster.rotation, g.sim.party.rules, g.sim.tune, g.series.snapshot(),
		g.highlights.finish, g.camera.dynamic, g.bindings.maps, g.COLORS].duplicate(true)


# A low opening must commit to the drop until Zip reaches the running board.
func sign_dodge():
	g.roster.home.start_arcade(g)
	var r = g.arcade
	r.run_seed = 12
	r.route = "freight"
	r.stamps = 2
	r.start_stop(g, "train")
	D.settle(g)
	var s = g.sim
	for i in 570:
		var bits = 0
		if i in [138, 253, 369]:
			bits = s.DOWN | s.JUMP
		elif (i >= 183 and i < 245) or (i >= 297 and i < 359):
			bits = s.JUMP
		r.fight(g, bits, D.DT)
		if i == 430:
			check(s.players[0].pos.y == 884, "Player ducks under the sign")
		if i == 525:
			check(s.players[1].warp <= 0 and s.players[1].pos.y > 800, "Zip drops to the running board")
	check(g.mode == "play" and s.players[0].alive, "Both survive the pass")
	r.leave(g)
	g.toggle_device(-2)


func exits():
	g.bots(1, 2)
	g.toggle_device(-1)
	g.bots(1, 0)
	g.toggle_device(-2)
	g.sim.party.skins[1] = 7
	g.collection.looks[1] = [1, 2, 0, 2, 1, 4, 0]
	g.collection.seats[1] = -1
	g.sim.party.rules["Arena toys"] = false
	g.roster.rotation = [4, 2, 4]
	g.sim.tune.Speed = 500
	g.series.record([0, 5, 0, 1], 1)
	g.highlights.finish = ["keep"]
	g.collection.token = "versus"
	g.camera.dynamic = false
	var saved = couch_state()
	var original = g.sim
	for place in ["intro", "ready", "play", "result", "fork", "retry", "duel", "train", "end"]:
		g.roster.home.go(g, "solo", 3)
		D.click(g, Vector2(63, 135))
		var r = g.arcade
		check(r.human == -1 and r.profile == -1 and g.collection.looks[0] == saved[4][1], "Guest")
		check(g.sim.party.skins[0] == 7 and g.sim.party.colors[0] == saved[2][1], "Human look")
		if place == "intro":
			key(KEY_ESCAPE)
		elif place == "end":
			click_choice(0)
			r.punches = 0
			finish(1)
			click_choice(2)
		else:
			if place == "play":
				g.connection(PAD, true)
				pad(g.ui.OKAY)
				check(g.devices[0] == -1 and r.human == -1, "Keep borrowed Guest controls")
				g.connection(PAD, false)
			else:
				click_choice(0)
			if place == "play":
				D.settle(g)
			elif place == "result":
				D.settle(g)
				g.sim.kill(g.sim.players[0])
				g.step_game(D.DT)
			elif place != "ready":
				finish(1 if place == "retry" else 0)
				if place in ["duel", "train"]:
					click_choice(1)
					finish(0)
					if place == "train":
						click_choice(0)
			leave()
		returned()
		check(g.sim == original and saved == couch_state(), "Restore couch from " + place)
	g.launch()
	check(g.mode == "ready" and g.sim.map == 4 and g.sim.players.size() == 4, "Versus after exit")


func retries():
	g.roster.home.go(g, "solo", 3)
	key(KEY_ENTER)
	var r = g.arcade
	key(KEY_ENTER)
	D.settle(g)
	for i in 24:
		g.step_game(D.DT)
	g._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var elapsed = g.sim.elapsed
	for i in 30:
		g.step_game(D.DT)
	check(g.paused and elapsed == g.sim.elapsed and r.ticks == 24, "Pause freezes ticks")
	click_choice(0)
	# A shot still in flight cannot reverse the verdict or follow us to Freight.
	g.sim.players[0].gun = 0
	g.sim.players[0].ammo = 2
	g.sim.combat.fire(g.sim, g.sim.players[0])
	check(not g.sim.shots.is_empty(), "Live projectile at verdict")
	finish(0)
	click_choice(r.stops.yard.exits.find("freight"))
	check(g.sim.shots.is_empty() and not g.sim.players[0].ammo, "Clean arrival")
	D.settle(g)
	g.sim.kill(g.sim.players[0])
	g.step_game(D.DT)
	check(g.mode == "result" and not g.sim.done, "Two survivors end Freight on human KO")
	D.settle(g)
	var before = r.ticks
	key(KEY_ENTER)
	check(r.punches == 1 and r.stamps == 1 and r.ticks == before, "Retry costs one")
	finish(0)
	key(KEY_ENTER)
	var drops = g.sim.loot.duplicate(true)
	var state = g.brains[1].rng.state
	var high = r.high_path
	finish(1)
	check(r.punches == 1 and r.points == [0, 1], "Losing one point is free")
	finish(-1)
	check(r.punches == 1 and r.points == [0, 1], "Draw costs nothing")
	finish(1)
	check(r.page == "retry" and r.punches == 1, "Duel loss waits for consent")
	key(KEY_ENTER)
	check(r.punches == 0 and r.points == [0, 0] and r.high_path == high, "Full duel retry")
	check(g.sim.loot == drops and g.brains[1].rng.state == state, "Drops and bot restored")
	check(g.sim.players[0].gun == g.Sim.Combat.BAT and not g.sim.machines.time, "Fresh kit")
	finish(1)
	finish(1)
	check(r.page == "results" and r.stamps == 2, "Last punch spent")
	key(KEY_ESCAPE)
	returned()


func settings_flow():
	g.roster.home.go(g, "solo", 3)
	key(KEY_ENTER)
	var r = g.arcade
	var options = r.settings
	var lines = r.ticket.Art.speech(r)
	check(r.ticket.Art.revealed(r, lines) == ["", ""], "No words before doors open")
	g.step_game(0.6)
	var part = r.ticket.Art.revealed(r, lines)
	check(part[0].length() > 0 and part[0] != lines[0], "Partial typed line")
	key(KEY_RIGHT)
	key(KEY_ENTER)
	check(options.page == "Settings", "Intro settings")
	var frozen = r.age
	g.step_game(2.0)
	check(r.age == frozen, "Settings suspend the dialogue clock")
	key(KEY_ENTER)
	check(g.audio_panel.opened, "Audio mixer")
	var old_music = g.mixer.levels.Music
	pad(g.ui.LEFT)
	check(g.mixer.levels.Music < old_music, "Pad adjusts music")
	pad(g.ui.RIGHT)
	pad(g.ui.CANCEL)
	check(options.page == "Settings" and options.index == 0, "Mixer returns to Audio")
	key(KEY_DOWN)
	key(KEY_ENTER)
	check(options.page == "Display" and not "Party" in options.tabs(g), "Solo display tabs")
	key(KEY_ENTER)
	check(g.crt.visible, "CRT on")
	key(KEY_ENTER)
	key(KEY_BRACKETRIGHT)
	check(options.page == "Button mapping", "Bindings tab")
	key(KEY_BRACKETRIGHT)
	check(options.page == "Controller guide", "Guide tab")
	key(KEY_BRACKETRIGHT)
	check(options.page == "Display", "Skip Party tab")
	key(KEY_ESCAPE)
	for i in 3:
		key(KEY_DOWN)
	key(KEY_ENTER)
	check(options.instant and r.ticket.Art.revealed(r, lines) == lines, "Instant text option")
	key(KEY_ESCAPE)
	check(r.focus == 1 and not options.active(g), "Restore ticket focus")
	key(KEY_LEFT)
	key(KEY_ENTER)
	key(KEY_F4)
	check(g.paused and g.audio_panel.opened, "F4 from countdown")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	check(g.paused and not options.active(g), "Keep countdown paused")
	key(KEY_ESCAPE)
	D.settle(g)
	key(KEY_F10)
	check(g.paused and options.page == "Settings", "F10 pauses gameplay")
	key(KEY_F10)
	pad(g.ui.DOWN)
	pad(g.ui.OKAY)
	check(options.page == "Settings" and r.human == -2, "Pad settings keep keyboard control")
	pad(g.ui.CANCEL)
	pad(JOY_BUTTON_START)
	check(not g.paused and r.punches == 2, "Back to fight for free")
	finish(0)
	key(KEY_RIGHT)
	D.click(g, r.ticket.SETTINGS.get_center())
	key(KEY_ESCAPE)
	check(r.page == "fork" and r.focus == 1, "Restore fork selection")
	leave()
	g.toggle_device(-2)


func pad_disconnect():
	g.connection(PAD, true)
	g.toggle_device(PAD)
	g.roster.home.go(g, "solo", 3)
	pad(g.ui.OKAY)
	pad(g.ui.OKAY)
	pad(JOY_BUTTON_START)
	pad(g.ui.RIGHT)
	pad(g.ui.OKAY)
	check(g.arcade.punches == 1 and not g.paused, "Paid restart")
	g.connection(PAD, false)
	check(g.paused and g.arcade.menu(g) == "missing", "Lost pad")
	g.connection(PAD, true)
	pad(JOY_BUTTON_START)
	check(not g.paused, "Reconnect")
	g.connection(PAD, false)
	key(KEY_ENTER)
	click_choice(1)
	returned()
	check(g.devices.is_empty(), "Lost pad removed")


# Send stick motion from a fixed pad even if the run is polling a keyboard.
# Menu navigation alone still works when the wrong device owns the cat.
func check_pad_move(label):
	check(D.stick(g, PAD), label)


func pad_restart():
	check_pad_move("Controller movement after Start run")
	pad(JOY_BUTTON_START)
	pad(g.ui.RIGHT)
	pad(g.ui.OKAY)
	check(g.arcade.punches == 1, "Controller restarted stop")
	check_pad_move("Controller movement after Restart stop")
	finish(1)
	pad(g.ui.OKAY)
	check_pad_move("Controller movement after Retry")
	finish(1)
	pad(g.ui.RIGHT)
	pad(g.ui.OKAY)
	key(KEY_ENTER)
	check_pad_move("Controller retained when Enter confirms new run")
	leave()


func direct_launch():
	if "--arcade" not in OS.get_cmdline_user_args():
		g.roster.home.start_arcade(g)
	check(g.mode == "ticket" and g.arcade.page == "intro", "Direct Arcade entry")
	key(KEY_2)
	check(g.devices == [-1] and g.arcade.human == -1, "Arrow seat selected")
	key(KEY_1)
	check(g.devices == [-2], "Switch back to WASD")
	g.connection(PAD, true)
	pad(g.ui.OKAY)
	check(g.mode == "ready" and g.devices == [PAD, g.BOT], "Controller starts Switchyard")
	pad_restart()
	check(g.devices == [-2], "Restore original shortcut seat")
	pad(g.ui.OKAY)
	check(g.arcade.human == PAD, "Solo passes the controller to the opening ticket")
	pad(g.ui.CANCEL)
	returned()
	key(KEY_ENTER)
	pad(g.ui.OKAY)
	check_pad_move("Controller movement after Back and reopening Arcade")
	leave()
	pad(g.ui.OKAY)
	pad(g.ui.OKAY)
	check_pad_move("Controller-only re-entry from Solo")
	leave()
	key(KEY_ENTER)
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	pad(g.ui.RIGHT)
	pad(g.ui.OKAY)
	check_pad_move("Restart with a controller after a keyboard start")
	leave()
	g.connection(PAD, false)
	g.toggle_device(-2)
	print("Direct Arcade launch checked")


func run():
	preload("res://code/gameplay/arcade/ledger.gd").prefix = "user://test-arcade"
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://arcade-input-test.cfg"
	g.mixer.settings_path = "user://arcade-mix-test.cfg"
	g.muted = true
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.crt.visible = false
	direct_launch()
	g.bindings.bind(0, 5, KEY_R)
	g.bindings.bind(2, 6, JOY_BUTTON_RIGHT_STICK)
	for is_pad in [false, true]:
		if is_pad:
			g.connection(PAD, true)
		var a = clean_route(is_pad, 4)
		check(a == clean_route(is_pad, 1), "Replay identical at 30 and 120 Hz")
		if is_pad:
			var night = night_route(4)
			check(night == night_route(1), "Replay identical on Night Shift")
		else:
			retries()
		g.toggle_device(g.devices[0])
	sign_dodge()
	settings_flow()
	pad_disconnect()
	exits()
	print("Arcade: ", failures, " failures")
	quit(failures)
