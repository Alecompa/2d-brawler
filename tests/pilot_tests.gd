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


func retry_finals():
	# Retry after a meaningful transition, including each new squad, safe or shield.
	var s = S.new()
	for stage in A.Routes.FINALS.size():
		var room = A.Routes.FINALS[stage]
		var sample = Pilot.gold(sets[2][stage], room)
		var a = A.new(room)
		var masks = Pilot.Sprint.inputs(sample[1])
		a.reset(s, 0)
		for mask in masks:
			a.step(s, mask)
		var reference = a.recording.data
		var splits = a.crossings.duplicate()
		a.reset(s, 0)
		for i in splits[-2]:
			a.step(s, masks[i])
		check(not a.verdict and a.passed == splits.size() - 1, "Penultimate split " + room.ID)
		if a.kind == A.Rivals.Nine:
			check(a.rivals.wave_start > 0 and a.rivals.ammo < 9, "Second wave retains ammo")
		if a.kind == A.Precision.Sender:
			check(a.precision.shields_broken == 2, "Two shields broken")
		a.reset(s, S.FIRE)
		a.step(s, S.FIRE)
		check(not a.ticks and not a.passed and not s.shots and not a.crossings, "Held fire after restart")
		a.step(s, 0)
		for mask in masks:
			a.step(s, mask)
		check(a.recording.data == reference and a.crossings == splits and a.verdict == "Clear",
			"Replay after late restart " + room.ID)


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
	g.bots(1, 1)
	g.toggle_device(-1)
	g.collection.bind_seat(g, 1, 2)
	g.roster.rotation = [4, 2]
	menu.go(g, "home", 1)
	press(KEY_ENTER)
	press(KEY_ENTER)
	press(KEY_SPACE)
	check(g.mode == "ready" and g.sim.potato.active, "Hot Potato before Solo")
	for i in 145:
		g.step_game(1.0 / 120)
	check(g.mode == "play", "Four-seat party started")
	g.lobby()
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	check(menu.screen == "home" and not g.sim.potato.active and g.roster.rotation == [4, 2], "Party exit")
	press(KEY_RIGHT)
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(menu.screen == "challenges", "Party to Solo")
	var couch = g.sim
	var roster = g.devices.duplicate()
	var seats = g.collection.seats.duplicate()
	var looks = g.collection.looks.duplicate(true)
	press(KEY_TAB)
	check(s.level == 2, "Tab previews a locked level")
	press(KEY_TAB)
	s.enter(g)
	check(s.level == 3 and g.mode == "lobby" and g.sim == couch, "Level 3 needs Level 2 gold")
	press(KEY_ENTER)
	check(s.level == 2, "Locked preview points to previous level")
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
			if row == 1 and stage == 3:
				play(sets[row][stage][1])
				check(s.medal_rank(2, stage, 2) == 1 and not s.unlocked(2, stage, 3), "Silver keeps final locked")
				press(KEY_R)
			s.step(g, S.UP)
			s.pause(g)
			s.step(g, S.RIGHT)
			check(s.run.ticks == 1, "Pause")
			press(KEY_R)
			check(not s.run.ticks and not g.sim.shots and not s.run.passed, "Fresh restart")
			play(sample)
			check(s.run.verdict == "Clear" and s.medal_rank(2, stage, row + 1) == 0, "Gold " + s.room.ID)
			check(s.unlocked_now == (row < s.LEVELS.size() - 1), "Unlock only the next level")
			check(s.unlocked(2, stage, 2) and not s.unlocked(1, stage, 2), "Per profile")
			check(s.unlocked(2, stage, 3) == (row > 0) and not s.unlocked(1, stage, 3), "Only Level 2 gold opens Level 3")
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
		check(fresh.unlocked(2, stage, 3) and not fresh.unlocked(-1, stage, 3), "Reload third level")
		check(not fresh.unlocked(2, stage, 4), "No unimplemented levels")
	s.select_level(g, 0, 1)
	var pad = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_Y
	pad.pressed = true
	g._input(pad)
	check(s.level == 2, "Pad level toggle")
	g._input(pad)
	check(s.level == 3, "Pad reaches Level 3")
	g._input(pad)
	check(s.level == 1, "Pad wraps to first level")
	press(KEY_ESCAPE)
	check(menu.screen == "solo" and menu.cursor_index == 2, "Solo return")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.arcade != null and g.mode == "ticket", "Arcade still opens after all stages")
	press(KEY_ENTER)
	preload("res://tests/fixtures/delivery.gd").settle(g)
	check(g.mode == "play", "Arcade fight after Challenges")
	press(KEY_ESCAPE)
	press(KEY_DOWN)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	check(g.arcade != null and g.arcade.confirming, "Confirm leaving Arcade")
	press(KEY_RIGHT)
	press(KEY_ENTER)
	check(g.arcade == null and g.mode == "lobby" and menu.screen == "solo" and menu.cursor_index == 3, "Arcade returns to Solo")
	check(s.unlocked(2, 0, 3) and g.devices == roster, "Arcade preserves challenge progress and seats")
	for i in 3:
		press(KEY_UP)
	press(KEY_ENTER)
	check(g.sim.dojo.active and g.devices == [-2], "Claw Lab after Arcade")
	g.lobby()
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_ENTER)
	check(g.sim.lab and g.devices == [-2], "Map Lab after Claw Lab")
	g.lobby()
	check(g.collection.seats == seats and g.collection.looks == looks and g.roster.rotation == [4, 2],
		"Profiles, equipment and rotation survive both Solo modes and both labs")
	press(KEY_ESCAPE)
	press(KEY_RIGHT)
	press(KEY_ENTER)
	press(KEY_SPACE)
	check(g.mode == "ready" and g.sim.players.size() == 4 and g.devices == roster and not g.sim.potato.active,
		"Back to four-seat Classic")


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
	retry_finals()
	Pilot.Rivals.verify(check)
	progression()
	g.free()
	g = load("res://scenes/arena.tscn").instantiate()
	g.sprint.records.folder = "user://guest-%d" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.roster.home.go(g, "home", 2)
	g.roster.home.select(g, null)
	check(g.roster.home.screen == "input", "Choosing Solo with a mouse asks for input")
	press(KEY_ENTER)
	press(KEY_DOWN)
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(g.roster.home.screen == "challenges" and g.devices.size() == 1, "Solo opens the picker")
	g.collection.bind_seat(g, 0, -1)
	for row in 2:
		g.sprint.select_level(g, 0, row + 1)
		press(KEY_ENTER)
		play(Pilot.gold(sets[row][0], g.sprint.room))
		check(g.sprint.unlocked(-1, 0, row + 2), "Guest session progression")
		press(KEY_ESCAPE)
	var fresh = load("res://code/ui/challenges/sprint.gd").new()
	fresh.records.folder = g.sprint.records.folder
	check(not fresh.unlocked(-1, 0, 3), "Guest gate disappears on quit")
	print("Pilot: %d checks, %d failures" % [checks, failures])
	g.free()
	quit(failures)
