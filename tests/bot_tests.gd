extends SceneTree

const Scenario = preload("res://tests/fixtures/scenario.gd")

const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const DT = 1.0 / 120
var errors = 0


func check(ok, label):
	if not ok:
		push_error(label)
		errors += 1


func _initialize():
	run.call_deferred()


func check_tactics():
	var sim = Sim.new()
	for stage in Sim.TRAINING:
		sim.start(2, 34, stage)
		var bot = Brain.new(27 + stage)
		bot.level = 0
		var p = sim.players[1]
		var closest = p.pos.x
		for i in 240:
			sim.tick([0, bot.controls(sim, p, DT)], DT)
			closest = minf(closest, p.pos.x)
		check(
			closest >= p.home.x - 4 and sim.shots.is_empty()
			and (p.gun < 0 if stage == Sim.Arenas.FREIGHT else p.gun >= 0),
			"Chill waits for local gear without rushing on %d" % stage
		)
		p.gun = Sim.Combat.BLADE
		p.ammo = 8
		bot.age = 3
		check(bot.decide(sim, p) & Sim.LEFT, "Chill closes in with melee after opening")
	sim.start(2, 17, 0)
	var guard = sim.players[1]
	var rival = sim.players[0]
	rival.gun = 0
	guard.gun = Sim.Combat.BAT
	guard.ammo = 8
	var bullet = sim.combat.projectile(sim, rival, Vector2(1150, 0), 1.0)
	bullet.pos = guard.pos - Vector2(124, 22)
	var fierce = Brain.new(22)
	fierce.delay = 0
	for tick in 9:
		sim.tick([0, fierce.controls(sim, guard, DT)], DT)
	check(bullet.owner == guard.id and bullet.v.x < 0, "Fierce times a bat return")
	sim.start(2, 18, 0)
	guard = sim.players[1]
	rival = sim.players[0]
	rival.gun = 2
	var bomb = sim.combat.projectile(sim, rival, Vector2.ZERO, 0.34)
	bomb.pos = guard.pos - Vector2(64, 22)
	check(Brain.new(28).decide(sim, guard) == (Sim.JUMP | Sim.RIGHT), "Fierce clears a live bomb")
	sim.shots.clear()
	guard.gun = 3
	guard.ammo = 4
	fierce = Brain.new(42)
	fierce.age = 1.5
	check(not fierce.decide(sim, guard) & Sim.FIRE, "Save short-range ammo at long range")
	guard.gun = 0
	guard.pos = Vector2(1050, 506)
	rival.pos = Vector2(850, 506)
	check(fierce.decide(sim, guard) & Sim.FIRE, "Ranged attack")
	check(fierce.decide(sim, guard) & Sim.RIGHT, "Step away during cooldown")
	guard.pos.x = 1200
	rival.pos.x = 1000
	check(not fierce.decide(sim, guard) & Sim.RIGHT, "Do not retreat off the edge")


func check_wall_drop():
	var sim = Sim.new()
	sim.start(2, 795, Sim.Arenas.SNOW)
	sim.loot.clear()
	sim.combat.loose(sim, Vector2(1268, 608), 2, 1)
	var p = sim.players[1]
	p.pos = Vector2(1248, 484)
	var bot = Brain.new(796)
	bot.delay = 0
	for tick in 110:
		sim.tick([0, bot.controls(sim, p, DT)], DT)
		if p.gun >= 0:
			break
	check(p.gun == 2, "Drop straight down to collect a weapon near the arena wall")


func check_dodges():
	var sim = Sim.new()
	for level in 3:
		sim.start(2, 42, 0)
		var bot = Brain.new(8)
		bot.level = level
		bot.delay = 0
		var p = sim.players[1]
		var shooter = sim.players[0]
		shooter.gun = 0
		var bullet = sim.combat.projectile(sim, shooter, Vector2(-1100, 0), 1.0)
		bullet.pos = p.pos - Vector2(110, 22)
		check(bot.defend(sim, p) == 0, "Ignore departing shots")
		bullet.v.x = 1100
		bullet.pos.y -= 55
		check(bot.defend(sim, p) == 0, "Ignore overhead shots")
		bullet.pos.y += 55
		var first = bot.controls(sim, p, DT)
		check(first == Sim.JUMP and bot.defend(sim, p) == 0, "Dodge once per cooldown")
		sim.tick([0, first], DT)
		for frame in 20:
			sim.tick([0, bot.controls(sim, p, DT)], DT)
		check(p.alive and bullet.pos.x > p.pos.x, "Clear the incoming bullet at level %d" % level)
	sim.start(2, 43, 0)
	var guard = sim.players[0]
	guard.pos = Vector2(740, 622)
	guard.v.x = -470
	var bank = sim.combat.projectile(sim, guard, Vector2(1100, 0), 1.0)
	bank.gun = Sim.Combat.RICO
	bank.pos = guard.pos - Vector2(150, 22)
	var fierce = Brain.new(15)
	check(fierce.defend(sim, guard) == 0, "Own outbound shot is harmless")
	bank.banks = 1
	check(fierce.decide(sim, guard) == (Sim.LEFT | Sim.DOWN), "Slide under an incoming bank shot")


func check_landings():
	var sim = Sim.new()
	for level in 3:
		sim.start(2, 44, 1)
		var bot = Brain.new(77)
		bot.level = level
		bot.age = 4
		bot.delay = 0
		var p = sim.players[0]
		p.gun = Sim.Combat.BAT
		p.ammo = 5
		p.pos = Vector2(551, 622)
		sim.players[1].pos = Vector2(1020, 622)
		# Remove the landing on the far side. A fighter at the lip should brake.
		sim.machines.timers[8] = 2.0
		sim.machines.timers[3] = 2.0
		sim.machines.rebuild(sim)
		check(not bot.decide(sim, p) & (Sim.RIGHT | Sim.JUMP), "Avoid an unsupported gap")
		sim.machines.timers.clear()
		sim.machines.rebuild(sim)
		check(bot.decide(sim, p) & Sim.JUMP, "Jump to a reachable floor")
		var crossed = false
		for frame in 150:
			sim.tick([bot.controls(sim, p, DT), 0], DT)
			if p.ground and p.pos.x > 696:
				crossed = true
				break
		check(crossed and p.alive, "Cross Split Summit at level %d" % level)
	sim.start(2, 45, 1)
	var falling = sim.players[0]
	falling.pos = Vector2(640, 606)
	falling.v = Vector2(0, 510)
	falling.ground = false
	var rescuer = Brain.new(86)
	rescuer.delay = 0
	var save = rescuer.controls(sim, falling, DT)
	check(save & Sim.DASH, "Use a remaining dash when steering alone cannot reach land")
	sim.tick([save, 0], DT)
	for i in 40:
		sim.tick([rescuer.controls(sim, falling, DT), 0], DT)
		if falling.ground:
			break
	check(falling.ground and falling.alive, "Recovery dash lands")


func run():
	check_tactics()
	check_wall_drop()
	check_dodges()
	check_landings()
	var a = load("res://scenes/arena.tscn").instantiate()
	a.bindings.path = "user://bots-%d.cfg" % OS.get_process_id()
	root.add_child(a)
	check(a.bindings.bot_level == 1, "Normal by default")
	a.ui.open("Rules")
	a.ui.act(a, "Bot level", -1, -2)
	var saved = preload("res://code/ui/bindings.gd").new()
	saved.path = a.bindings.path
	saved.setup(a.KEYS)
	check(saved.bot_level == 0, "Saved Chill")
	a.ui.open("")
	a.roster.title = false
	a.toggle_device(-2)
	a.muted = true
	for i in 4:
		a.bots(1)
	check(a.devices == [-2, -3, -3, -3], "solo + 3 bots")
	for i in 3:
		a.bots(-1)
	check(a.devices == [-2], "no implicit keyboard")
	a.toggle_device(-1)
	a.connection(0, true)
	a.toggle_device(0)
	a.bots(1)
	check(a.devices == [-2, -1, 0, -3], "mixed lobby")
	a.toggle_device(0)
	a.roster.rotation = [0]
	a.launch()
	# The nearest weapon is about three bodies away under the duel rules.
	var armed = false
	for i in 420:
		a._physics_process(DT)
		armed = armed or a.sim.players[2].gun >= 0
	check(armed, "bot input in game")
	check(a.brains[2].level == 0, "Live difficulty")
	a.ui.act(a, "Bot level", -1, -2)
	a.step_game(DT)
	check(a.brains[2].level == 2, "Wrap to Fierce")
	a.queue_free()
	var sim = Sim.new()
	sim.start(2, 22, 0)
	var shooter = sim.players[0]
	shooter.gun = 0
	shooter.ammo = Sim.LOAD[0]
	var attacks = []
	for level in 3:
		var b = Brain.new(42)
		b.level = level
		var shots = 0
		var prev = 0
		for i in 1200:
			var mask = b.controls(sim, shooter, DT)
			if mask & Sim.FIRE and not prev & Sim.FIRE:
				shots += 1
			prev = mask
		attacks.append(shots)
	print("Blaster attack presses in 10s: ", attacks)
	check(
		attacks[0] > 0 and attacks[0] < attacks[1] and attacks[1] < attacks[2],
		"Distinct bot pressure"
	)
	for map in Scenario.stages(Sim.MAPS.size()):
		var counts = {"jump": 0, "grab": 0, "fire": 0, "ko": 0}
		var finished = 0
		for trial in 12:
			sim.start(2 if trial < 6 else 4, trial)
			sim.round_no = trial % 4
			sim.next(map)
			var brains = Scenario.bots(sim.players.size(), 17 + trial * 4)
			for frame in 120 * 25:
				Scenario.step(sim, brains)
				for event in sim.events:
					if counts.has(event[0]):
						counts[event[0]] += 1
				if sim.done:
					finished += 1
					break
		print(map, ": ", finished, "/12 ", counts)
		for k in counts:
			check(counts[k] > 0, k)
		check(finished >= 10, "bots should finish rounds")
	print("Bot tests: ", errors, " failures")
	quit(errors)
