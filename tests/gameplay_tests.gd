extends SceneTree

const Scenario = preload("res://tests/fixtures/scenario.gd")

const Sim = preload("res://code/gameplay/match.gd")
const DT = 1.0 / 120
var sim = Sim.new()
var errors = 0


func check(ok, label):
	if not ok:
		push_error(label)
		errors += 1


func _initialize():
	run.call_deferred()


func run():
	var stages = [7, 2, 9]
	sim.start(4, 43, -1, stages)
	stages.clear()
	for i in 10:
		check(sim.map == [7, 2, 9][i % 3], "Loop only selected arenas")
		sim.next()
	sim.start(4, 43)
	for cycle in (1 if Scenario.sampled() else 6):
		var seen = []
		for i in Sim.TRAINING:
			var prev = sim.map
			check(prev != Sim.TRAINING, "training excluded")
			check(not seen.has(prev), "map repeated within bag")
			seen.append(prev)
			if prev == Sim.Arenas.FREIGHT:
				sim.tick([32, 32, 32, 32], DT)
				check(sim.players.all(func(p): return p.gun == -1), "Boxes before backup gear")
				for step in 480:
					sim.tick([0, 0, 0, 0], DT)
			sim.tick([32, 32, 32, 32], DT)
			for p in sim.players:
				check(p.gun >= 0, "spawn pickup")
			sim.next()
			check(sim.map != prev, "immediate repeat")
	sim.start(2, 44)
	sim.next(0)
	var p = sim.players[0]
	sim.tick([16, 0], DT)
	sim.tick([0, 0], DT)
	check(p.v.y > -340 and not p.ground, "short hop")
	for i in 60:
		sim.tick([0, 0], DT)
	check(p.ground, "land")
	sim.tick([24, 0], DT)
	check(not p.ground and p.pos.y > 506, "drop through")
	for i in 60:
		sim.tick([0, 0], DT)
	check(p.pos.y == 622, "land on base")
	for g in [0, 1, 3]:
		sim.starter = g
		sim.start(2, 88)
		sim.next(0)
		sim.players[1].pos = Vector2(309, 506)
		sim.tick([64, 0], DT)
		for i in 45:
			sim.tick([0, 0], DT)
		check(sim.done and sim.scores == [1, 0], "single KO and scoring for " + str(g))
	sim.starter = 2
	sim.start(2, 7)
	sim.next(0)
	sim.players[1].pos = sim.players[0].pos
	sim.tick([68, 0], DT)
	check(sim.shots.size() == 1, "bomb spawned")
	sim.shots[0].life = DT
	sim.tick([0, 0], DT)
	check(sim.done and sim.winner == -1 and sim.scores == [0, 0], "blast draw")
	sim.practice = true
	sim.next()
	sim.kill(sim.players[0])
	for i in 100:
		sim.tick([0, 0], DT)
	check(sim.players[0].alive and not sim.done, "practice respawn")
	sim.start(4, 81)
	var fuzz = RandomNumberGenerator.new()
	fuzz.seed = 81
	for map in Scenario.stages(Sim.MAPS.size()):
		sim.next(map)
		for i in 1200:
			sim.tick([fuzz.randi() % 256, fuzz.randi() % 256, fuzz.randi() % 256, fuzz.randi() % 256], DT)
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.bindings.path = "user://gameplay_tests-%d.cfg" % OS.get_process_id()
	root.add_child(scene)
	scene.roster.title = false
	scene.toggle_device(-2)
	scene.toggle_device(-1)
	scene.set_physics_process(false)
	scene.muted = true
	scene.connection(10, true)
	scene.connection(11, true)
	scene.launch()
	scene.mode = "play"
	for id in [-2, -1]:
		for index in 9:
			var key = InputEventKey.new()
			key.physical_keycode = scene.KEYS[id + 2][index]
			key.pressed = true
			Input.parse_input_event(key)
			Input.flush_buffered_events()
			check(scene.controls(id) == 1 << index, "keyboard action " + str(index))
			key = key.duplicate()
			key.pressed = false
			Input.parse_input_event(key)
			Input.flush_buffered_events()
	for index in 9:
		var btn = InputEventJoypadButton.new()
		btn.device = 10
		btn.button_index = [
			JOY_BUTTON_DPAD_LEFT,
			JOY_BUTTON_DPAD_RIGHT,
			JOY_BUTTON_DPAD_UP,
			JOY_BUTTON_DPAD_DOWN,
			JOY_BUTTON_A,
			JOY_BUTTON_Y,
			JOY_BUTTON_X,
			JOY_BUTTON_LEFT_SHOULDER,
			JOY_BUTTON_RIGHT_SHOULDER
		][index]
		btn.pressed = true
		Input.parse_input_event(btn)
		Input.flush_buffered_events()
		check(scene.controls(10) == 1 << index, "pad action " + str(index))
		btn = btn.duplicate()
		btn.pressed = false
		Input.parse_input_event(btn)
		Input.flush_buffered_events()
	scene.lobby()
	scene.toggle_device(10)
	scene.toggle_device(11)
	check(scene.sim.players.size() == 4, "four seats")
	scene.toggle_device(10)
	scene.toggle_device(11)
	scene.sim.tune.Wins = 1
	scene.sim.duel.toggle("Win fuse")
	scene.sim.duel.toggle("Long rest")
	scene.launch()
	for i in 150:
		scene._physics_process(DT)
	scene.sim.kill(scene.sim.players[0])
	for i in 200:
		scene._physics_process(DT)
	check(scene.mode == "over", "match win")
	scene.launch()
	check(scene.sim.scores == [0, 0], "rematch reset")
	scene.queue_free()
	await process_frame
	print("Fuse Cats checks finished with ", errors, " failures")
	quit(errors)
