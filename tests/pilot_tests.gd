extends SceneTree

const Pilot = preload("res://tests/fixtures/pilot.gd")
const A = Pilot.Attempt
const S = Pilot.Sprint.S
const Records = preload("res://code/ui/challenges/records.gd")
var failures = 0
var checks = 0
var g
var sets = Pilot.levels()


func _initialize():
	run.call_deferred()


func check(ok, label):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func simulate(room, cases):
	var s = S.new()
	var a = A.new(room)
	check(A.Routes.valid(room), "Metadata " + room.ID)
	check(Pilot.gold(cases, room).size() == 4, "Reachable gold " + room.ID)
	check(cases.any(func(sample): return sample[3] != "Clear"), "Failure case " + room.ID)
	var later = -1 if a.kind == A.Precision.Ballet else 1
	for i in 3:
		check(A.medal(room.TARGETS[i], room) == room.MEDALS[i], room.ID + " inclusive")
		check(A.medal(room.TARGETS[i] + later, room) != room.MEDALS[i], room.ID + " cutoff")
	for sample in cases:
		var masks = Pilot.Sprint.inputs(sample[1])
		var track
		for stride in [1, 2, 4]:
			a.reset(s, 0)
			for i in range(0, masks.size(), stride):
				for j in range(i, mini(i + stride, masks.size())):
					a.step(s, masks[j])
			check(a.ticks == sample[2] and a.verdict == sample[3] and not a.practice,
				"%s got %d %s" % [sample[0], a.ticks, a.verdict])
			check(track == null or track == a.recording.data, sample[0] + " replay")
			check(not s.done and s.winner == -1, "No competitive score")
			track = a.recording.data
		if sample[3] == "Clear":
			check(a.crossings.back() == a.ticks, "Finish split")
			check(A.Recording.valid(track, a.ticks, room), "Valid ghost " + sample[0])


func press(key):
	var event = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	g._input(event)


func play(sample):
	for mask in Pilot.Sprint.inputs(sample[1]):
		g.sprint.step(g, mask)


func progression():
	var menu = g.roster.home
	var s = g.sprint
	g.bots(1, 0)
	g.toggle_device(-2)
	g.collection.bind_seat(g, 1, 2)
	var couch = g.sim
	var roster = g.devices.duplicate()
	menu.go(g, "challenges")
	press(KEY_TAB)
	check(s.level == 2, "Tab previews a locked level")
	s.enter(g)
	check(g.mode == "lobby" and g.sim == couch, "Direct enter cannot bypass gate")
	press(KEY_ENTER)
	check(s.level == 1 and g.mode == "lobby", "Go to previous level")
	press(KEY_ENTER)
	play(sets[0][0][0])
	check(not s.unlocked(2, 0, 2) and s.medal_rank(2, 0, 1) == 1, "Silver is visible and stays locked")
	press(KEY_R)
	s.run.practice = true
	play(sets[0][0][1])
	check(not s.unlocked(2, 0, 2), "Practice cannot unlock")
	press(KEY_ESCAPE)
	for stage in s.Routes.ROOMS.size():
		check(not s.unlocked(2, stage, 2), "Gold is local to this stage")
		for row in s.LEVELS.size():
			s.select_level(g, stage, row + 1)
			var sample = Pilot.gold(sets[row][stage], s.room)
			if not sample:
				continue
			press(KEY_ENTER)
			check(g.mode == "sprint", "Enter " + s.room.ID)
			s.step(g, S.UP)
			s.pause(g)
			s.step(g, S.RIGHT)
			check(s.run.ticks == 1, "Pause")
			press(KEY_R)
			check(not s.run.ticks and not g.sim.shots and not s.run.passed, "Fresh restart")
			play(sample)
			check(s.run.verdict == "Clear" and s.medal_rank(2, stage, row + 1) == 0, "Gold " + s.room.ID)
			check(s.unlocked_now == (row == 0), "Unlock only the next level")
			check(s.unlocked(2, stage, 2) and not s.unlocked(1, stage, 2), "Per profile")
			press(KEY_RIGHT)
			check(s.tab == 1, "Leaderboard")
			press(KEY_ENTER)
			check(s.rival.get("ticks", 0) == sample[2], "Fresh ghost")
			play(sample)
			check(not s.unlocked_now and s.records.times(2).count(sample[2]) == 1, "No repeat fanfare or duplicate")
			press(KEY_ESCAPE)
			check(g.sim == couch and g.devices == roster and s.level == row + 1, "Restore couch and level")
			var reload = Records.new(s.room)
			reload.folder = s.records.folder
			check(reload.playable(2) and reload.best(2) == sample[2], "Reload " + s.room.ID)
	var fresh = load("res://code/ui/challenges/sprint.gd").new()
	fresh.records.folder = s.records.folder
	for stage in s.Routes.ROOMS.size():
		check(fresh.unlocked(2, stage, 2) and not fresh.unlocked(-1, stage, 2), "Reload gate")
		check(not fresh.unlocked(2, stage, 3), "No unimplemented levels")
	s.select_level(g, 0, 1)
	var pad = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_Y
	pad.pressed = true
	g._input(pad)
	check(s.level == 2, "Pad level toggle")
	press(KEY_ESCAPE)
	check(menu.screen == "solo" and menu.cursor_index == 2, "Solo return")


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://pilot-%d.cfg" % OS.get_process_id()
	g.sprint.records.folder = "user://pilot-%d" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	var ids = []
	for row in g.sprint.LEVELS.size():
		for stage in g.sprint.Routes.ROOMS.size():
			var room = g.sprint.LEVELS[row][stage]
			check(room.ID not in ids, "Unique ID")
			ids.append(room.ID)
			simulate(room, sets[row][stage])
	Pilot.Rivals.verify(check)
	progression()
	print("Pilot: %d checks, %d failures" % [checks, failures])
	g.free()
	quit(failures)
