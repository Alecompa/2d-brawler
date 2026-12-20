extends SceneTree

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


func run():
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
	a.launch()
	for i in 200:
		a._physics_process(DT)
	check(a.sim.players[2].gun >= 0, "bot input in game")
	check(a.brains[2].level == 0, "Live difficulty")
	a.ui.act(a, "Bot level", -1, -2)
	a.step_game(DT)
	check(a.brains[2].level == 2, "Wrap to Fierce")
	a.queue_free()
	var sim = Sim.new()
	sim.start(2, 22, 0)
	var shooter = sim.players[0]
	shooter.gun = 0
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
	for map in Sim.MAPS.size():
		var counts = {"jump": 0, "grab": 0, "fire": 0, "ko": 0}
		var finished = 0
		for trial in 12:
			sim.start(2 if trial < 6 else 4, trial)
			sim.round_no = trial % 4
			sim.next(map)
			var brains = []
			for p in sim.players:
				brains.append(Brain.new(17 + trial * 4 + p.id))
			for frame in 120 * 25:
				var keys = []
				for p in sim.players:
					keys.append(brains[p.id].controls(sim, p, DT))
				sim.tick(keys, DT)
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
