extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
var s = Sim.new()
var errors = 0


func check(ok, msg):
	if not ok:
		push_error(msg)
		errors += 1


func _initialize():
	run.call_deferred()


func step(p, keys, n = 1):
	for i in n:
		s.move_player(p, keys, DT)


func player():
	s.movement.reset()
	s.next(Sim.TRAINING)
	return s.players[0]


func key(a, code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	a._input(e)


func pad(a, button):
	var e = InputEventJoypadButton.new()
	e.button_index = button
	e.pressed = true
	a._input(e)


func click(a, x, y):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = Vector2(x, y)
	e.pressed = true
	a._input(e)
	e.pressed = false
	a._input(e)


func run():
	s.start(2, 7)
	var p = player()
	step(p, Sim.JUMP | Sim.RIGHT, 12)
	var start = p.pos
	step(p, Sim.DASH | Sim.RIGHT)
	check(p.dash > 0 and p.spent and p.v.y == 0, "Air dash")
	step(p, Sim.RIGHT, 14)
	check(
		p.dash == 0 and p.pos.x - start.x > 140 and p.v.x <= s.tune.Speed,
		"Dash distance and release"
	)
	step(p, Sim.DASH)
	check(p.dash == 0, "No second dash")
	step(p, 0, 90)
	check(p.ground and not p.spent, "Dash refresh on landing")
	s.movement.toggle("Dash")
	step(p, Sim.JUMP | Sim.DASH)
	check(not p.spent, "Disable dash")
	p = player()
	p.pos = Vector2(16, 310)
	p.ground = false
	step(p, Sim.LEFT)
	check(p.clinging and p.v.y == 55, "Grip")
	step(p, Sim.LEFT, 40)
	check(not p.clinging and p.v.y > 55, "Grip expiry")
	step(p, Sim.LEFT | Sim.JUMP)
	check(p.v.x > 600 and p.v.y < -700 and p.face == 1, "Wall launch")
	p = player()
	p.pos = Vector2(1264, 300)
	p.ground = false
	s.movement.toggle("Wall jump")
	s.movement.toggle("Cling")
	step(p, Sim.RIGHT | Sim.JUMP)
	check(not p.clinging and p.v.y > 0, "Disable wall mechanics")
	p = player()
	step(p, Sim.RIGHT, 8)
	step(p, Sim.RIGHT | Sim.DOWN)
	check(
		p.slide > 0 and p.v.x > s.tune.Speed and not s.hurtbox(p).has_point(p.pos - Vector2(0, 22)),
		"Low slide"
	)
	var bullet = {life = 1.0, gun = 0, pos = p.pos - Vector2(0, 22), v = Vector2.ZERO, owner = 1}
	check(not s.projectile(bullet, DT) and p.alive, "Dodge a level shot")
	step(p, Sim.RIGHT | Sim.DOWN | Sim.JUMP, 8)
	check(p.v.x > 750 and p.v.y < 0 and p.slide == 0, "Slide jump carry")
	p = player()
	p.pos = Vector2(640, 216)
	var peak = p.pos.y
	for i in 120:
		step(p, Sim.JUMP)
		peak = minf(peak, p.pos.y)
	check(216 - peak > 180 and p.ground, "Full jump from the highest ledge")
	p = player()
	p.pos = Vector2(100, 632)
	step(p, Sim.RIGHT, 8)
	step(p, Sim.RIGHT | Sim.DOWN)
	step(p, Sim.RIGHT, 10)
	var remaining = p.slide
	step(p, Sim.RIGHT | Sim.DOWN)
	check(p.slide > 0 and p.slide < remaining, "Down cannot refresh a slide")
	step(p, Sim.RIGHT | Sim.DOWN, 30)
	check(p.slide < 0 and p.v.x <= s.tune.Speed, "Holding Down ends the slide")
	step(p, Sim.RIGHT)
	step(p, Sim.RIGHT | Sim.DOWN)
	check(p.slide <= 0, "Rest before the next slide")
	step(p, Sim.RIGHT, 40)
	step(p, Sim.RIGHT | Sim.DOWN)
	check(p.slide > 0, "Slide again after the rest")
	var sliding = 0
	for i in 600:
		step(p, Sim.RIGHT | (Sim.DOWN if i % 4 < 2 else 0))
		if p.pos.x >= s.bounds.x - 17:
			p.pos.x = 100
		sliding += int(p.slide > 0)
	check(sliding < 300, "Tapping Down cannot glide forever")
	p = player()
	s.movement.toggle("Momentum")
	step(p, Sim.RIGHT, 8)
	step(p, Sim.RIGHT | Sim.DOWN)
	step(p, Sim.RIGHT | Sim.JUMP)
	check(p.v.x == s.tune.Speed, "No carry")
	p = player()
	p.ground = false
	p.pos = Vector2(610, 280)
	step(p, Sim.DOWN)
	check(p.diving and p.v.y == 1550, "Fast fall")
	step(p, Sim.DOWN, 28)
	check(p.land > 0 and p.ground and p.land_pos == p.pos, "Landing")
	p = player()
	p.gun = 3
	p.ammo = 1
	var guest = p.duplicate(true)
	step(p, Sim.FIRE)
	s.move_player(guest, Sim.FIRE, DT, true)
	check(
		(
			p.v.x < -500
			and guest.v == p.v
			and s.shots.size() == 5
			and guest.gun == 3
			and guest.ammo == 0
		),
		"Predict recoil without duplicate shots"
	)
	p = player()
	s.movement.toggle("Recoil")
	p.gun = 3
	p.ammo = 1
	step(p, Sim.FIRE)
	check(p.v == Vector2.ZERO, "No recoil")
	var a = load("res://scenes/arena.tscn").instantiate()
	a.bindings.path = "user://movement-%d.cfg" % OS.get_process_id()
	root.add_child(a)
	a.roster.title = false
	a.toggle_device(-2)
	a.toggle_device(-1)
	a.set_physics_process(false)
	a.muted = true
	a.train()
	var inputs = []
	for code in [KEY_SPACE, KEY_SHIFT, KEY_CTRL, KEY_L]:
		var input = InputEventKey.new()
		input.physical_keycode = code
		input.pressed = true
		inputs.append(input)
		Input.parse_input_event(input)
	Input.flush_buffered_events()
	a.step_game(DT)
	check(a.sim.players[0].strafe and a.sim.players[1].strafe, "Both keyboards walk backwards")
	check(not a.sim.players[0].spent, "No air dash in the lab")
	for input in inputs:
		var release = input.duplicate()
		release.pressed = false
		Input.parse_input_event(release)
	Input.flush_buffered_events()
	a.lobby()
	key(a, KEY_2)
	key(a, KEY_T)
	check(a.sim.practice and a.sim.map == Sim.TRAINING and a.devices == [-2], "Solo training")
	p = a.sim.players[0]
	p.spent = true
	p.slide = 0.1
	a.sim.kill(p)
	a.step_game(DT)
	check(
		p.alive and p.pos == p.home and not p.spent and not p.slide and not a.sim.done,
		"Next tick respawn"
	)
	a.sim.combat.preview = false
	key(a, KEY_F5)
	var m = a.sim.movement
	check(a.movement_panel.opened, "Movement editor")
	for i in a.movement_panel.row_count(m, false):
		var row = m.ROWS.values()[i]
		click(a, 14, 32 + i * 10)
		check(not m.enabled(row[4]), "Toggle " + row[4])
		click(a, 14, 32 + i * 10)
		click(a, 129, 32 + i * 10)
		check(m.values.values()[i] == row[2], "Tune " + row[4])
	click(a, 42, 165)
	check(m.values["Dash speed"] == 1350 and m.disabled.is_empty(), "Defaults")
	key(a, KEY_ESCAPE)
	pad(a, JOY_BUTTON_BACK)
	pad(a, JOY_BUTTON_Y)
	pad(a, JOY_BUTTON_DPAD_RIGHT)
	check(m.values["Squash ms"] == 75, "Controller tuning")
	pad(a, JOY_BUTTON_A)
	check(not m.enabled("Squash"), "Controller toggle")
	pad(a, JOY_BUTTON_B)
	check(not a.debug, "Controller back")
	a.sim.combat.preview = true
	key(a, KEY_F5)
	var n = a.movement_panel.row_count(m, true)
	for i in range(n - 4, n):
		var y = roundi(29 + (i + 0.5) * 130 / n)
		var row = m.ROWS.values()[i]
		click(a, 14, y)
		check(not m.enabled(row[4]), "Preview switch " + row[4])
		click(a, 14, y)
		click(a, 129, y)
		check(m.values.values()[i] == row[2], "Preview tuning " + row[4])
	m.reset()
	key(a, KEY_ESCAPE)
	a.sim.combat.preview = false
	a.lobby()
	a.bots(1)
	a.bots(1)
	a.bots(1)
	pad(a, JOY_BUTTON_X)
	for i in range(1, 4):
		a.brains[i] = Brain.new(17 + i)
	var slides = 0
	var kos = 0
	for i in 1800:
		a.step_game(DT)
		for cat in a.sim.players:
			if cat.slide > 0:
				slides += 1
		for event in a.sim.events:
			if event[0] == "ko":
				kos += 1
	check(
		a.mode == "play" and a.sim.scores == [0, 0, 0, 0] and kos > 0 and slides > 0,
		"Continuous training with bots"
	)
	var bot = a.sim.players[1]
	bot.alive = true
	bot.pos = Vector2(100, 250)
	bot.v = Vector2.ZERO
	bot.spent = false
	bot.ground = false
	bot.lock = 0.0
	bot.gun = 0
	bot.ammo = Sim.LOAD[0]
	for cat in a.sim.players:
		if cat != bot:
			cat.alive = true
			cat.pos = Vector2(800, 360)
	check(not Brain.new(1).decide(a.sim, bot) & Sim.DASH, "Bots know that the dash is gone")
	a.sim.duel.active = false
	check(Brain.new(1).decide(a.sim, bot) & Sim.DASH, "Bot gap traversal")
	a.sim.duel.active = true
	a.lobby()
	a.launch()
	check(a.sim.map != Sim.TRAINING and not a.sim.practice, "Return to normal rotation")
	a.free()
	print(
		"Movement checks: ",
		errors,
		" failures, ",
		kos,
		" training KOs, ",
		slides,
		" bot slide frames"
	)
	quit(errors)
