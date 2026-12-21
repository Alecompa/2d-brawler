extends SceneTree

const F = preload("res://tests/fixtures/precision.gd")
const S = F.S
const A = preload("res://code/gameplay/challenges/attempt.gd")
const P = A.Precision
const Records = preload("res://code/ui/challenges/records.gd")
var failures = 0
var checks = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func play(s, a, path):
	for mask in F.Sprint.inputs(path):
		a.step(s, mask)


func simulations():
	var s = S.new()
	for i in 3:
		var room = P.ROOMS[i]
		var a = A.new(room)
		var folder = "user://precision-%d" % OS.get_process_id()
		var db = Records.new(room)
		db.folder = folder
		for sample in F.CASES[i]:
			var masks = F.Sprint.inputs(sample[1])
			var ref
			for fps in [30, 60, 120]:
				a.reset(s, 0)
				var stride = int(120.0 / fps)
				for start in range(0, masks.size(), stride):
					for at in range(start, mini(start + stride, masks.size())):
						a.step(s, masks[at])
				check(a.ticks == sample[2] and a.verdict == sample[3] and not a.practice,
					"%s at %d fps got %d %s" % [sample[0], fps, a.ticks, a.verdict])
				check(ref == null or ref == a.recording.data, "Identical track")
				ref = a.recording.data
				db.submit(0, a)
				check(not s.done and s.winner == -1, "No competitive result")
			var reload = Records.new(room)
			reload.folder = folder
			check(reload.times(0) == db.times(0) and reload.playable(0), "Reload " + sample[0])
			check(reload.best(1) == 0, "Other profile untouched")
		var ranks = [[161,312],[1920,1106],[192,240,334]][i]
		check(db.times(0) == ranks and db.best(0) == ranks[0], "Ties, misses and order")
		a.reset(s, S.FIRE)
		a.step(s, S.FIRE)
		check(not a.ticks and s.shots.is_empty(), "Held trigger filtered")
		for retry in 10:
			play(s, a, [[S.DOWN,146]])
			a.reset(s, 0)
			check(not a.ticks and not a.crossings and not a.precision.cue and not a.precision.missile
				and s.shots.is_empty() and not s.players[0].swing, "Clean retry")


func guardrails():
	var s = S.new()
	var a = A.new(P.Arrow)
	a.reset(s, 0)
	play(s, a, [[S.DOWN,209]])
	check(a.precision.lined_up, "Predict the future arc")
	play(s, a, [[S.FIRE | S.THROW,38]])
	check(s.shots.size() == 1 and a.passed == 1 and s.players[0].ammo == 0, "One arrow")
	s.shots.clear()
	a.step(s, S.FIRE)
	check(a.verdict == "Arrow lost", "Cannot replace lost shot")
	a.reset(s, 0)
	play(s, a, [[S.DOWN,P.Arrow.LIMIT]])
	check(a.verdict == "Time up", "No infinite hold")
	a = A.new(P.Ballet)
	a.reset(s, 0)
	play(s, a, [[S.FIRE | S.THROW | S.GRAB,90]])
	check(not s.shots and s.players[0].gun == -1 and not s.players[0].swing, "Attacks locked")
	check(A.time_text(959, P.Ballet) == "7.99" and A.time_text(960, P.Ballet) == "8.00", "No early bronze")
	check(P.Ballet.wave(35) == -1 and P.Ballet.wave(36) == 0, "Visible before the beat")
	for tick in [959,960,1439,1440,1919,1920]:
		a.reset(s, 0)
		for mask in F.Sprint.inputs(F.DANCE).slice(0,tick):
			a.step(s, mask)
		if not a.verdict:
			a.precision.finish_phrase(a)
		check((a.verdict == "Clear") == (tick >= 960) and a.crossings.back() == tick, "Survival cutoff")
		check(a.crossings.size() == ceili(float(tick) / 480), "No duplicate bar")
	a = A.new(P.Sender)
	a.reset(s, 0)
	play(s, a, [[S.FIRE,260]])
	check(a.verdict == "Shot lost" and s.party.stats[0][3] == 0, "Holding does not return")
	for field in ["owner", "returned", "substitution", "direct"]:
		a.reset(s, 0)
		play(s, a, [[S.RIGHT,37],[F.Sprint.RJ,68],[0,75],[S.FIRE,1],[0,10]])
		check(a.passed == 2, "Bat took ownership")
		if field == "direct":
			s.kill(s.players[1], 0, "melee")
		elif field == "substitution":
			s.shots[0] = s.shots[0].duplicate()
		else:
			s.shots[0][field] = 1 if field == "owner" else false
		play(s, a, [[0,400]])
		check(a.verdict and a.verdict != "Clear", "Reject " + field)


func scene():
	var g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://precision-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.bots(1, 0)
	g.toggle_device(-2)
	g.collection.bind_seat(g, 1, 2)
	var couch = g.sim
	var roster = g.devices.duplicate()
	g.roster.home.go(g, "challenges")
	var sprint = g.sprint
	sprint.records.folder = "user://precision-scene-%d" % OS.get_process_id()
	for i in 3:
		sprint.switch_room(g, 3 if i == 0 else 1)
		sprint.enter(g)
		var a = sprint.run
		for mask in F.Sprint.inputs(F.CASES[i][1][1]).slice(0, 144):
			sprint.step(g, mask)
		sprint.pause(g)
		sprint.step(g, S.FIRE)
		check(a.ticks == 144 and g.paused, "Paused countdown")
		sprint.retry(g)
		for mask in F.Sprint.inputs(F.CASES[i][1][1]):
			sprint.step(g, mask)
		check(sprint.records.best(2) == F.CASES[i][1][2], "Profile credited")
		sprint.retry(g)
		check(sprint.rival.ticks == F.CASES[i][1][2], "Rival loaded")
		sprint.rooms(g)
		check(g.sim == couch and g.devices == roster and sprint.room_index == i + 3, "Seat restoration")
	sprint.switch_room(g, sprint.Routes.ROOMS.size() - sprint.room_index)
	check(sprint.room_index == 0, "Rooms wrap")
	g.free()


func run():
	simulations()
	guardrails()
	scene()
	print("Precision: %d checks, %d failures" % [checks,failures])
	quit(failures)
