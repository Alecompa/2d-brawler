extends "res://tests/fixtures/scene_suite.gd"

var g


func pad(button, device = 6):
	var e = InputEventJoypadButton.new()
	e.device = device
	e.button_index = button
	e.pressed = true
	g._input(e)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://release-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	g.connection(6, true)
	var m = g.ui
	var s = g.sim
	var rb = JOY_BUTTON_RIGHT_SHOULDER
	var lb = JOY_BUTTON_LEFT_SHOULDER
	pad(m.OKAY)
	pad(rb)
	check(g.roster.focus and g.devices.size() == 1, "Shoulders navigate without changing seats")
	pad(m.OKAY)
	check(m.page == "Bots", "Open bot setup")
	pad(m.LEFT)
	for i in 3:
		if i > 0:
			pad(m.RIGHT)
		pad(m.OKAY)
	check(g.devices.size() == 4 and s.party.bot_levels == [-1, 0, 1, 2], "Mixed bot levels")
	check("Add bot" not in m.choices(g, m.page), "Full roster")
	pad(m.RIGHT)
	check(g.bot_level(1) == 1 and g.bot_level(3) == 2, "Only selected bot changes")
	pad(m.DOWN)
	pad(m.OKAY)
	check(
		g.devices.size() == 3 and s.party.bot_levels == [-1, 1, 2, -1],
		"Remove one bot and keep levels with seats"
	)
	pad(rb)
	check(m.page == "Arena", "Shoulder to arenas")
	check(s.TRAINING == s.NAMES.size() - 1 and s.NAMES.back() == "Claw Lab", "Lab stays last")
	for row in [s.TRAINING, 0, 10, 19, 3]:
		m.picker.reveal(row, s.TRAINING + 1)
		check(row >= m.picker.first and row < m.picker.first + m.picker.VISIBLE, "Scroll through all arenas")
	for stage in s.TRAINING:
		m.index = stage + 1
		pad(m.OKAY)
		check(
			m.page == "Arena" and g.roster.rotation == range(stage + 1), "Append arena %d" % stage
		)
	m.index = 4
	pad(m.OKAY)
	pad(m.OKAY)
	var reordered = range(s.TRAINING)
	reordered.erase(3)
	reordered.append(3)
	check(g.roster.rotation == reordered, "Remove and append to reorder")
	m.index = 0
	pad(m.CANCEL)
	check(g.roster.rotation.size() == s.TRAINING, "Browsing does not change order")
	g.roster.activate(g, "Arena", 1)
	check(m.index == 1, "Restore first selection")
	pad(m.UP)
	pad(m.OKAY)
	check(g.roster.rotation.is_empty(), "Restore shuffle")
	var shortcut = InputEventKey.new()
	shortcut.pressed = true
	shortcut.keycode = KEY_BRACKETRIGHT
	g._input(shortcut)
	check(m.page == "Rules", "Next keyboard sheet")
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(110, 13)
	g._input(click)
	check(m.page == "Arena", "Click arena sheet")
	pad(rb)
	check(m.page == "Rules", "Shoulder to rules")
	pad(lb)
	pad(lb)
	check(m.page == "Bots", "Return to bots")
	pad(m.CANCEL)
	pad(JOY_BUTTON_START)
	g.step_game(2)
	g.step_game(1.0 / 120)
	check(g.brains[1].level == 1 and g.brains[2].level == 2, "Bot profiles reach the simulation")
	pad(JOY_BUTTON_BACK)
	pad(rb)
	check(g.movement_panel.opened and g.movement_panel.combat, "Combat tab")
	pad(lb, 7)
	check(g.movement_panel.opened and g.movement_panel.combat, "Other player can dash while tuning")
	pad(rb)
	check(g.movement_panel.opened and not g.movement_panel.combat, "Movement tab")
	pad(rb)
	check(g.camera_page, "Camera tab")
	pad(rb)
	check(g.movement_panel.opened and g.movement_panel.duel and not g.camera_page, "Duel tab")
	pad(rb)
	check(g.debug and not g.camera_page and not g.movement_panel.opened, "Tuning tab")
	check(not g.diagnostics.flags.values().has(true), "Debug text off by default")
	for i in 5:
		pad(m.UP)
	pad(m.OKAY)
	check(m.page == "Debug text", "Selectable diagnostics")
	pad(m.OKAY)
	pad(m.DOWN)
	pad(m.OKAY)
	check(g.diagnostics.flags.values() == [true, true, false, false], "Independent counters")
	pad(m.CANCEL)
	check(g.debug and not m.page, "Return to tuning")
	pad(m.CANCEL)
	g.net.panel = true
	pad(rb)
	pad(m.RIGHT)
	check(g.net.loss == 5 and g.net.lag == 0, "Network controls")
	pad(rb)
	pad(m.OKAY)
	pad(m.CANCEL)
	check(g.net.loss == 0 and not g.net.panel, "Reset and close network panel")
	s.combat.preview = false
	s.duel.active = false  # The duel suite covers its own weapon places.
	for stage in s.TRAINING:
		s.next(stage)
		check(s.fixed_count >= 5 and s.fixed_count <= 8, "Sparse weapon count")
		check(s.loot.filter(func(item): return item.gold).size() == 1, "One contested pickup")
		for i in 4:
			check(s.stations.has(i) and not s.stations[i].gold, "Regular starter")
		var prize = s.stations[s.Arenas.EXTRA[stage][0]]
		var freight = stage == s.Arenas.FREIGHT
		check(prize.gun == s.Combat.BOX if freight else prize.gun in s.Arenas.PRIZES[stage], "Curated weapon")
		s.combat.take(s, s.players[0], prize)
		s.combat.take(s, s.players[1], s.stations[0])
		check(prize.wait == (15.0 if freight else 12.0) and s.stations[0].wait == 8.0, "Staggered refill")
	s.combat.preview = true
	s.next(s.TRAINING)
	check(s.refill_delay(s.loot[0]) == 4.0, "Training rack unchanged")
	g.lobby()
	s.tune.Wins = 1
	for winner in [1, 1, 2]:
		g.launch()
		g.step_game(2)
		for p in s.players:
			if p.id != winner:
				s.kill(p)
		g.step_game(1.0 / 120)
		g.step_game(2)
		check(g.mode == "over", "Match ends on podium")
		if g.series.games == 2:
			check(g.series.streak == 2, "Two consecutive wins")
	check(
		(
			g.series.games == 3
			and g.series.wins == [0, 2, 1, 0]
			and g.series.points == [0, 2, 1, 0]
			and g.series.streak == 1
		),
		"Rematch series"
	)
	pad(rb)
	check(m.index == 1, "Podium horizontal focus")
	g.lobby()
	check(g.series.games == 0 and g.series.points == [0, 0, 0, 0], "Roster change ends series")
	g.free()
	print("Lobby, gear, diagnostics and rematches: ", failures, " failures")
	quit(failures)
