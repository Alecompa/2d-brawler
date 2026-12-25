extends "res://tests/fixtures/scene_suite.gd"

var g
const STEP = 1.0 / 120


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	g._input(e)


func pad(button):
	var e = InputEventJoypadButton.new()
	e.device = 5
	e.button_index = button
	e.pressed = true
	g._input(e)


func advance(mask, frames):
	for i in frames:
		g.sim.tick([mask], STEP)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://lab-test-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	g.roster.home.go(g, "home", 2)
	key(KEY_SPACE)
	key(KEY_DOWN)
	key(KEY_ENTER)
	key(KEY_ENTER)
	var s = g.sim
	var sc = s.scenery
	check(
		(
			s.lab
			and s.practice
			and s.players.size() == 1
			and g.mode == "play"
			and not g.camera.dynamic
		),
		"Enter full-map practice through Solo"
	)
	for m in s.TRAINING:
		# Freight keeps just four breakable corner lights so the two prizes stand out.
		var stocked = sc.props.size() == 4 if m == s.Arenas.FREIGHT else sc.props.size() >= 7
		check(s.map == m and sc.broken == 0 and stocked, "Fresh arena %d" % m)
		for i in sc.props.size():
			var prop = sc.props[i]
			var f = s.floors[sc.SOCKETS[m][i][0]]
			check(
				(
					prop.rect.position.x >= f[0]
					and prop.rect.end.x <= f[2]
					and prop.rect.end.y == f[1]
				),
				"Arena %d prop %d outside ledge" % [m, i]
			)
			sc.blast(s, prop.rect.get_center(), 0)
			check(not sc.intact(i), "Destruction %d/%d" % [m, i])
		key(KEY_F7)
	check(s.map == 0, "Wrap to city")
	key(KEY_F6)
	check(s.map == s.TRAINING - 1, "Wrap backwards")
	key(KEY_F7)
	advance(s.JUMP, 100)
	check(s.players[0].pos.y == 366, "Jump from motel hall to balcony")
	advance(0, 1)
	advance(s.JUMP, 100)
	check(s.players[0].pos.y == 222, "Jump onto motel roof")
	key(KEY_F8)
	advance(s.LEFT | s.FIRE, 1)
	advance(0, 20)
	check(not sc.intact(0) and s.players[0].ammo == s.LOAD[0], "Fire blaster into crate, free ammo")
	check(s.loot.size() == s.fixed_count + 1 and s.loot.back().vy < 0, "Crate launches a pickup")
	sc.smash(s, 0, 0)
	check(s.loot.size() == s.fixed_count + 1, "One drop per crate")
	key(KEY_F8)
	check(
		sc.broken == 0 and s.loot.size() == s.fixed_count and g.sparks.is_empty(),
		"Rebuild scenery and clean up"
	)
	var pane = sc.props[2].rect.get_center()
	var shot = {pos = pane - Vector2(120, 0), owner = 0}
	check(sc.strike(s, shot, pane + Vector2(120, 0)) and not sc.intact(2), "Swept shot hits glass")
	check(not sc.strike(s, shot, pane + Vector2(120, 0)), "Second shot passes")
	key(KEY_F8)
	shot.thrown = true
	check(
		not sc.strike(s, shot, pane + Vector2(120, 0)) and not sc.intact(2),
		"Thrown weapon punches through"
	)
	key(KEY_F8)
	var p = s.players[0]
	p.pos = Vector2(310, 352)
	p.ground = false
	s.duel.toggle("Walk back")
	advance(s.DASH | s.RIGHT, 9)
	check(not sc.intact(2), "Air dash through glass")
	key(KEY_F8)
	p = s.players[0]
	p.pos = Vector2(240, 352)
	p.v.x = 300
	p.ground = false
	advance(s.DOWN | s.RIGHT, 30)
	check(not sc.intact(2), "Slide through glass")
	key(KEY_F8)
	p = s.players[0]
	p.pos = Vector2(325, 366)
	p.gun = s.combat.BAT
	advance(s.FIRE, 2)
	check(not sc.intact(2), "Bat swing through glass")
	key(KEY_F8)
	p = s.players[0]
	p.gun = 2
	var bomb = s.combat.projectile(s, p, Vector2.ZERO, 0.001)
	bomb.pos = sc.props[4].rect.get_center()
	advance(0, 1)
	check(not sc.intact(4) and p.charge == 35, "Bomb blast breaks cell and grants charge")
	check(not sc.powered(s, 4), "Cell cuts marquee power")
	key(KEY_F9)
	check(s.lab_weapon == 1 and p.gun == 1, "Quick weapon switch")
	s.kill(p)
	advance(0, 44)
	check(p.alive and p.pos == p.home and p.gun == 1 and not s.done, "Quick respawn keeps kit")
	s.party.rules["Arena toys"] = false
	key(KEY_F8)
	sc.blast(s, pane, 0)
	sc.strike(s, shot, pane + Vector2(120, 0))
	check(sc.broken == 0 and sc.powered(s, 4), "Arena toys switch")
	s.party.rules["Arena toys"] = true
	g.lobby()
	check(
		not s.lab and not s.practice and g.camera.dynamic == g.bindings.dynamic,
		"Lab settings restored"
	)
	g.roster.rotation = [s.Arenas.SHRINE]
	key(KEY_SPACE)
	check(g.ui.page == "Lab arena", "Solo opens the map picker")
	key(KEY_ENTER)
	check(s.map == s.Arenas.SHRINE and s.lab, "Lab follows lobby arena choice")
	p = s.players[0]
	advance(s.RIGHT | s.JUMP, 44)
	advance(s.JUMP, 55)
	check(p.pos.y == 344, "Jump onto torii crossbeam")
	advance(0, 1)
	advance(s.JUMP, 100)
	advance(s.RIGHT, 125)
	check(p.pos.y == 224 and p.pos.x > 800 and p.ground, "Run across the torii")
	g.lobby()
	g.remove_seat(0)
	g.connection(5, true)
	pad(JOY_BUTTON_A)
	pad(JOY_BUTTON_A)
	check(s.lab and g.devices == [5], "Controller-only lab entry")
	pad(JOY_BUTTON_START)
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_A)
	check(g.paused and g.ui.page == "Lab arena", "Controller opens arena picker")
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_A)
	check(
		s.map == s.Arenas.CALDERA and not g.paused and g.ui.page == "",
		"Controller selects next arena"
	)
	print("Map Lab and scenery: ", failures, " failures")
	quit(failures)
