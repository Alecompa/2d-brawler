extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
# Run with a graphics driver. Capture only the virtual game viewport.
var failures = 0


func check(ok, description):
	if not ok:
		failures += 1
		push_error(description)


func _initialize():
	run.call_deferred()


func run():
	var a = load("res://scenes/arena.tscn").instantiate()
	a.bindings.path = "user://render_tests-%d.cfg" % OS.get_process_id()
	root.add_child(a)
	check(a.letters.size() == a.FONT.size() and a.letters.has("A"), "Menu font loaded")
	Capture.manual_frames(a)
	a.muted = true
	for i in 38:
		if i == 1:
			a.roster.title = false
			a.devices = [-2, -1, 2, 3]
			a.sim.start(4, 22)
			a.mode = "play"
		if i in range(1, 8):
			a.sim.next(i - 1)
			a.reset_view()
			for p in a.sim.players:
				p.gun = p.id
				p.ammo = 3
		if i == 8:
			a.set_debug(true)
		if i == 9:
			a.set_debug(false)
			a.mode = "over"
			a.highlights.best = [[[], [], [], a.sim.machines.surfaces.duplicate(true)]]
			a.sim.winner = 2
			a.sim.scores = [3, 4, a.sim.tune.Wins, 1]
			a.series.record([5, 1, 3, 2], 0)
			a.series.record([3, 4, 5, 0], 2)
			a.series.record(a.sim.scores, 2)
			a.sim.party.stats[2][4] = 4
			a.sim.party.stats[1][5] = 9
			a.sim.party.stats[0][1] = 7
		if i == 10:
			a.highlights.reset()
			a.devices = [-2, -1, a.BOT, a.BOT]
			a.train()
			check(a.sim.map == a.sim.TRAINING and a.mode == "play", "Claw Lab rendered")
			a.sim.players[0].slide = 0.15
			a.sim.players[1].face = 1
			a.sim.players[1].clinging = true
			a.sim.players[1].pos = Vector2(1264, 400)
			a.sim.players[1].last_pos = a.sim.players[1].pos
			a.sim.players[2].dash = 0.05
			a.sim.players[2].dash_start = a.sim.players[2].pos - Vector2(160, 0)
			a.sim.players[3].diving = true
		if i == 11:
			a.set_debug(true)
			a.movement_panel.opened = true
		if i == 13:
			a.lobby()
			a.connection(9, true)
			check(a.has_pad(), "Controller connected")
		if i == 14:
			a.train()
			for j in 4:
				var p = a.sim.players[j]
				p.gun = [6, 7, 8, 9][j]
				p.ammo = 3
				p.aim = Vector2(p.face, 0)
				a.sim.combat.fire(a.sim, p)
			a.sim.players[0].swing = 0.07
			a.sim.players[1].swing = 0.11
			a.sim.players[2].guard = 0.21
			a.sim.players[3].hook = 0.2
			a.sim.players[3].anchor = Vector2(640, 216)
			a.effect(["bonk", Vector2(900, 480), 1])
			a.effect(["ko", Vector2(630, 374), 0])
			a._process(0.035)
		if i == 15:
			a.set_debug(true)
			a.movement_panel.opened = true
			a.movement_panel.combat = true
		if i in range(16, 23):
			a.set_debug(false)
			a.ui.open(
				["Settings", "Controller guide", "Button mapping", "Display", "Party", "Arena", ""][
					i - 16
				]
			)
			if i == 22:
				a.sim.players[0].boost = 1.5
				a.sim.players[2].alive = false
				a.sim.practice = false
				a.sim.players[3].voice = 0.5
		if i == 23:
			a.ui.open("Glitch pool")
		if i == 24:
			a.highlights.sample(a, 0.1)
			a.sim.kill(a.sim.players[0])
			a.highlights.sample(a, 0.1)
			a.mode = "over"
			a.ui.sync(a)
			a.ui.open("Replay")
		if i in range(25, 28):
			a.ui.open("")
			a.mode = "play"
			a.sim.next(i - 25 + a.sim.Arenas.SHRINE)
			a.reset_view()
		if i == 28:
			a.connection(0, true)
			a.devices = [0]
			a.lobby()
		if i == 29:
			a.toggle_device(-2)
			a.bots(1)
			a.sim.party.skins = [4, 5, 7, 3]
			a.change_color(1, 1)
			a.roster.rotation = [a.sim.Arenas.SHRINE]
		if i == 30:
			a.ui.open("Arena")
			a.roster.rotation.append_array([3, 9])
		a.ui.index = a.roster.arena_index()
		if i == 31:
			a.ui.open("Rules")
			a.sim.party.variant = a.sim.party.Variant.ARMS_RACE
			a.sim.party.fixed_rounds = true
			a.ui.index = 1
		if i == 32:
			a.ui.open("Exit game?")
		if i == 33:
			a.ui.open("")
			a.roster.rotation = [9]
			a.launch()
			a.mode = "play"
		if i == 34:
			a.lobby()
			a.sim.party.bot_levels[2] = 0
			a.ui.sync(a)
			a.ui.open_bots(a)
		if i == 35:
			a.ui.open("")
			a.bots(1, 2)
			a.roster.rotation = [0]
			a.launch()
			a.mode = "play"
			for j in 4:
				var p = a.sim.players[j]
				p.gun = [0, 4, 6, 9][j]
				p.ammo = 3
				p.aim = Vector2(p.face, 0)
				a.sim.combat.fire(a.sim, p)
			for tick in 32:
				a.sim.tick(
					[a.sim.RIGHT | a.sim.JUMP, a.sim.LEFT, a.sim.RIGHT, a.sim.LEFT | a.sim.JUMP],
					1.0 / 120
				)
				for event in a.sim.events:
					a.effect(event)
		if i == 36:
			for k in a.diagnostics.flags:
				a.diagnostics.flags[k] = true
		if i == 37:
			a.ui.open("Debug text")
		if i == 12:
			a.set_debug(false)
			a.paused = true
		else:
			a.paused = false
		a._process(0.25)
		a.queue_redraw()
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		check(
			frame.get_size() == (Vector2i(320, 180) if a.mode == "lobby" else root.size),
			"native frame size"
		)
		if i == 31:
			# Check actual glyph pixels in the rules list, away from tab icons.
			var white = 0
			for y in range(26, 154):
				for x in range(65, 123):
					if frame.get_pixel(x, y).r > 0.9 and frame.get_pixel(x, y).b > 0.9:
						white += 1
			check(white > 100, "Rules labels are visible")
		if Capture.enabled():
			frame.resize(1280, 720, Image.INTERPOLATE_NEAREST)
			Capture.save(frame, "preview-%d" % i)
		await process_frame
	a.set_debug(false)
	a.lobby()
	a.ui.sync(a)
	a.ui.open("Arena")
	var original_map = a.sim.map
	var original_seed = a.sim.rng.state
	var thumbnails = []
	for id in a.sim.TRAINING:
		a.ui.index = id + 1
		a._process(0.0)
		await RenderingServer.frame_post_draw
		var picker = a.ui.picker
		var preview = picker.view.get_texture().get_image()
		check(preview.get_size() == Vector2i(160, 90), "Native arena preview")
		check(
			picker.scene.sample.map == id and picker.scene.sample.machines.base == a.sim.MAPS[id],
			"Preview geometry"
		)
		check(
			a.sim.map == original_map and a.sim.rng.state == original_seed,
			"Browsing leaves simulation alone"
		)
		var fingerprint = hash(preview.get_data())
		check(fingerprint not in thumbnails, "Different stages have distinct artwork")
		thumbnails.append(fingerprint)
		Capture.save(preview, "mini-%d" % id)
		if id >= a.sim.Arenas.TRAIN:
			a.sim.party.rules["Arena toys"] = false
			a._process(0.0)
			await RenderingServer.frame_post_draw
			check(not picker.scene.sample.machines.enabled, "Static preview " + str(id))
			a.sim.party.rules["Arena toys"] = true
			a._process(0.0)
			await RenderingServer.frame_post_draw
			check(picker.scene.sample.machines.enabled, "Active preview " + str(id))
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	check(a.ui.pointer[0].size == Vector2.ZERO, "Hidden rows cannot intercept clicks")
	click.position = a.ui.pointer.back().get_center()
	a._input(click)
	check(a.roster.rotation.has(a.sim.Arenas.FREIGHT), "Last visible row selects Lucky Freight")
	click.position = a.ui.picker.PREV.get_center()
	a._input(click)
	check(a.ui.picker.first == a.sim.TRAINING - a.ui.picker.VISIBLE, "Scroll arrow")
	click.button_index = MOUSE_BUTTON_WHEEL_UP
	for step in a.sim.TRAINING:
		a._input(click)
	a._process(0.0)
	await RenderingServer.frame_post_draw
	check(a.ui.picker.first == 0, "Wheel returns to shuffle")
	click.button_index = MOUSE_BUTTON_LEFT
	for row in [0, 8, 2, 8]:
		click.position = a.ui.pointer[row].get_center()
		a._input(click)
	click.position = a.ui.picker.DONE.get_center()
	a._input(click)
	check(a.ui.page == "" and a.roster.rotation == [1], "Click to build and finish a rotation")
	a.devices = [-2, -1, a.BOT, a.BOT]
	a.lobby()
	a.connection(0, false)
	a.connection(9, false)
	check(not a.pads.has(9), "Controller removed")
	for size in [Vector2i(1280, 720), Vector2i(1024, 630), Vector2i(720, 450), Vector2i(640, 360)]:
		root.size = size
		await process_frame
		await process_frame
		var scale_factor = floor(minf(root.size.x / 320.0, root.size.y / 180.0))
		check(root.get_final_transform().get_scale() == Vector2.ONE * scale_factor, "integer scale")
		var point = root.get_final_transform() * Vector2(129, 22)
		a.set_debug(true)
		var event = InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = true
		a.sim.tune.Speed = 300
		root.push_input(event, false)
		check(a.sim.tune.Speed == 820, "slider in scaled viewport")
	a.set_debug(false)
	a.sim.tune.Speed = 470
	a.sim.next(0)
	a.reset_view()
	a.mode = "play"
	a.paused = false
	var fighter = a.sim.players[0]
	var last_x = a.screen_pos(fighter).x
	# Includes the run-up before full speed.
	for step in 52:
		a.sim.tick([2, 0, 0, 0], 1.0 / 120)
		var pos = a.screen_pos(fighter)
		check(
			pos == pos.round() and pos.x >= last_x and pos.x <= last_x + 1,
			"smooth horizontal movement"
		)
		last_x = pos.x
	check(last_x > 85, "fighter moved")
	# Normal previews advance 250 ms, longer than the contact flash lasts.
	a.effect(["bank", fighter.pos, 0, Vector2.LEFT])
	a._process(0.01)
	a.world.queue_redraw()
	await RenderingServer.frame_post_draw
	check(a.world.is_visible_in_tree() and not a.rings.is_empty(), "Live contact drawn")
	print("Render checks finished with ", failures, " failures")
	quit(failures)
