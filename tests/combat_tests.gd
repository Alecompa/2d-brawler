extends SceneTree

const Sim = preload("res://code/gameplay/match.gd")
const C = Sim.Combat
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
var s = Sim.new()
var a
var b
var errors = 0


func check(ok, msg):
	if not ok:
		errors += 1
		push_error(msg)


func _initialize():
	run.call_deferred()


func setup(g, x = 480, distance = 300):
	s.starter = g
	s.practice = true
	s.start(2, 7)
	s.next(Sim.TRAINING)
	a = s.players[0]
	b = s.players[1]
	a.pos = Vector2(x, 632)
	b.pos = Vector2(x + distance, 632)
	a.face = 1
	b.face = -1


func frames(n):
	for i in n:
		s.tick([0, 0], DT)


func run():
	setup(C.DOUBLE)
	var predicted = a.duplicate(true)
	s.move_player(predicted, Sim.FIRE, DT, true)
	s.tick([Sim.FIRE, 0], DT)
	check(
		a.v.x <= -900 and a.v == predicted.v and a.ammo == 1 and s.shots.size() == 7,
		"Double recoil and pellets"
	)
	frames(26)
	s.tick([Sim.FIRE, 0], DT)
	check(a.gun == C.DOUBLE and a.ammo == 0, "Empty Double stays in hand")
	check(s.events.any(func(e): return e[0] == "empty"), "Last shot signals depletion")
	frames(29)
	var fired = s.party.stats[0][0]
	s.tick([Sim.FIRE, 0], DT)
	check(s.events.any(func(e): return e[0] == "dry"), "Dry trigger cue")
	s.tick([Sim.FIRE, 0], DT)
	check(not s.events.any(func(e): return e[0] == "dry"), "Holding fire stays quiet")
	check(a.ammo == 0 and s.party.stats[0][0] == fired, "No phantom shots")
	check(Brain.new(1).plan(s, a) & Sim.THROW, "Bot discards empty gun")
	s.tick([Sim.THROW, 0], DT)
	check(a.gun < 0 and s.shots.back().thrown and s.shots.back().ammo == 0, "Toss empty gun")
	setup(0)
	a.ammo = 0
	s.loot[0].pos = a.pos - Vector2(0, 18)
	s.tick([Sim.GRAB, 0], DT)
	check(a.ammo > 0, "Swap empty weapon for fresh pickup")
	setup(C.RICO, 1130, -500)
	s.tick([Sim.FIRE, 0], DT)
	frames(17)
	check(s.shots[0].banks == 1 and s.shots[0].v.x < 0, "Bank at wall")
	var self_hit = false
	for i in 25:
		frames(1)
		if not a.alive:
			self_hit = true
	check(self_hit, "Can bank into shooter")
	setup(C.BLADE, 400, 72)
	s.tick([Sim.FIRE, 0], DT)
	check(not b.alive and a.v.x > 800, "Lunge and cut")
	setup(C.BLADE)
	b.gun = 0
	var bullet = s.combat.projectile(s, b, Vector2(-800, 0), 1.0)
	bullet.pos = a.pos + Vector2(70, -22)
	s.tick([Sim.FIRE, 0], DT)
	check(s.shots.is_empty() and a.alive, "Slice bullet")
	setup(C.BAT, 1100, 65)
	s.tick([Sim.FIRE, 0], DT)
	check(b.slam > 0 and b.v.x > 1300, "Bat launch")
	frames(8)
	check(not b.alive, "Bat wall impact")
	for gun in [0, 2, C.STICKY]:
		setup(C.BAT)
		b.gun = gun
		bullet = s.combat.projectile(s, b, Vector2(-800, 0), 1.0)
		bullet.pos = a.pos + Vector2(70, -22)
		s.tick([Sim.FIRE, 0], DT)
		check(bullet.owner == 0 and bullet.v.x > 0, "Bat return " + str(gun))
	setup(C.STICKY, 410, 62)
	s.tick([Sim.FIRE, 0], DT)
	frames(8)
	var grenade = s.shots[0]
	check(grenade.stuck == 1, "Sticky on cat")
	b.pos.x += 190
	frames(1)
	check(grenade.pos.x == b.pos.x, "Follow attached cat")
	grenade.life = DT
	frames(1)
	check(not b.alive and a.alive, "Attached blast")
	setup(C.STICKY, 1100, -200)
	s.tick([Sim.FIRE, 0], DT)
	frames(40)
	check(s.shots[0].stuck >= s.players.size(), "Sticky wall")
	setup(C.STICKY, 410, 450)
	var pickup = s.loot[7]
	grenade = s.combat.projectile(s, a, Vector2.ZERO, 1.0)
	grenade.pos = pickup.pos
	frames(1)
	check(grenade.has("pickup"), "Sticky attaches to item")
	b.pos = pickup.pos + Vector2(0, 16)
	s.tick([0, Sim.GRAB], DT)
	check(grenade.stuck == b.id and not grenade.has("pickup"), "Sticky follows picked-up weapon")
	setup(C.HOOK, 310)
	s.tick([Sim.UP | Sim.FIRE, 0], DT)
	check(a.hook > 0 and a.pulling, "Latch ledge")
	for i in 12:
		s.tick([Sim.UP | Sim.FIRE, 0], DT)
	check(a.pos.y < 530, "Reel toward anchor")
	frames(1)
	check(a.hook == 0, "Release grapple")
	setup(C.HOOK, 400)
	s.tick([Sim.FIRE, 0], DT)
	check(
		a.hook > 0 and not a.pulling and not s.loot.back().fixed and s.loot.back().pos.x == 400,
		"Retrieve weapon"
	)
	setup(C.DOUBLE, 400, 40)
	a.gun = -1
	s.tick([Sim.GRAB, Sim.GRAB], DT)
	check(a.gun == C.DOUBLE and b.gun < 0, "Steal with protection")
	setup(C.RICO, 400, 190)
	b.gun = -1
	a.ammo = 3
	s.tick([Sim.THROW, 0], DT)
	check(a.gun < 0 and s.shots[0].thrown, "Toss")
	frames(6)
	s.tick([0, Sim.GRAB], DT)
	frames(12)
	check(b.alive and b.gun == C.RICO and b.ammo == 3, "Timed catch preserves ammo")
	setup(C.STICKY, 400, 150)
	s.tick([Sim.THROW, 0], DT)
	var hit = false
	for i in 18:
		frames(1)
		if not b.alive:
			hit = true
	check(hit and not s.loot.back().fixed and s.loot.back().gun == C.STICKY, "Impact and recovery")
	setup(C.DOUBLE)
	s.practice = false
	s.kill(b)
	frames(1)
	var pos = a.pos
	a.v.x = 500
	s.finish_frame(DT)
	check(s.slow > 0 and a.pos.x > pos.x and a.pos.x - pos.x < 2, "Slow motion")
	for i in 100:
		s.finish_frame(DT)
	check(s.slow == 0 and s.scores == [1, 0], "Freeze outcome")
	var game = load("res://scenes/arena.tscn").instantiate()
	root.add_child(game)
	game.roster.title = false
	game.toggle_device(-2)
	game.toggle_device(-1)
	game.set_physics_process(false)
	game.muted = true
	game.sim.combat.preview = true
	game.train()
	var e = InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_V
	game._input(e)
	check(game.movement_panel.opened and game.movement_panel.combat, "Open combat tuning")
	for gun in Sim.GUNS.size():
		check(game.sim.loot.any(func(item): return item.gun == gun), "Lab pickup " + str(gun))
	e.keycode = KEY_K
	for gun in Sim.GUNS.size():
		game._input(e)
		check(game.sim.players[0].gun == gun and game.sim.practice, "Equip " + Sim.GUNS[gun])
	e.keycode = KEY_V
	game._input(e)
	var btn = InputEventJoypadButton.new()
	btn.device = 7
	btn.pressed = true
	btn.button_index = JOY_BUTTON_BACK
	game._input(btn)
	btn.button_index = JOY_BUTTON_RIGHT_SHOULDER
	game._input(btn)
	check(game.movement_panel.combat, "Open controller combat page")
	for i in game.sim.combat.ROWS.size():
		var row = game.sim.combat.ROWS.values()[i]
		btn.button_index = JOY_BUTTON_A
		game._input(btn)
		check(not game.sim.combat.enabled(row[4]), "Toggle " + row[4])
		game._input(btn)
		btn.button_index = JOY_BUTTON_DPAD_RIGHT
		game._input(btn)
		check(game.sim.combat.values.values()[i] == row[0] + row[3], "Adjust " + row[4])
		btn.button_index = JOY_BUTTON_DPAD_DOWN
		game._input(btn)
	game.effect(["shell", Vector2(200, 490), 0, 1])
	game._process(0.02)
	check(game.sparks[0].p.x < 200, "Directional casing")
	game.free()
	for gun in range(C.DOUBLE, C.HOOK + 1):
		setup(gun)
		var bots = [Brain.new(1), Brain.new(2)]
		var acted = false
		for i in 540:
			s.tick([bots[0].controls(s, a, DT), bots[1].controls(s, b, DT)], DT)
			for ev in s.events:
				if ev[0] in ["fire", "swing", "slash", "hook", "toss"]:
					acted = true
		check(acted, "Bot uses " + Sim.GUNS[gun])
	print("Combat checks: ", errors, " failures")
	quit(errors)
