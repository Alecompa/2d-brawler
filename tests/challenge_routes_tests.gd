extends SceneTree

const A = preload("res://code/gameplay/challenges/attempt.gd")
const F = preload("res://tests/fixtures/routes.gd")
const Routes = A.Routes
const Records = preload("res://code/ui/challenges/records.gd")
var g
var checks = 0
var failures = 0


func _initialize():
	test.call_deferred()


func check(ok, label):
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	g._input(e)


func play(path, limit = 9999):
	for mask in F.Sprint.inputs(path).slice(0, limit):
		g.sprint.step(g, mask)


func simulations():
	var s = F.S.new()
	for room in Routes.ROOMS:
		check(Routes.valid(room), room.TITLE + " metadata")
		for i in 3:
			check(A.medal(room.TARGETS[i], room) == room.MEDALS[i], "Inclusive medal")
			check(A.medal(room.TARGETS[i] + (-1 if room == Routes.Precision.Ballet else 1), room) != room.MEDALS[i], "Strict cutoff")
	for i in F.CASES.size():
		var pair = F.CASES[i]
		var room = Routes.Lava if i < 3 else Routes.Delivery
		var a = A.new(room)
		var track
		for hz in [30, 60, 120]:
			a.reset(s, 0)
			var masks = F.Sprint.inputs(pair[1])
			var stride = int(120.0 / hz)
			for j in range(0, masks.size(), stride):
				for k in range(j, mini(j + stride, masks.size())):
					a.step(s, masks[k])
			check(a.ticks == pair[2] and a.verdict == pair[3] and not a.practice,
				"%s at %d Hz got %d %s" % [pair[0], hz, a.ticks, a.verdict])
			check(track == null or track == a.recording.data, "Identical track")
			track = a.recording.data
			check(s.loot.is_empty() and s.shots.is_empty() and s.players.size() == 1, "No competitive items")
	var delivery = A.new(Routes.Delivery)
	for late in 2:
		delivery.reset(s, 0)
		for j in Routes.Delivery.LIMIT - 294 + late:
			delivery.step(s, F.S.UP)
		for mask in F.Sprint.inputs(F.GAP):
			delivery.step(s, mask)
		check(delivery.ticks == Routes.Delivery.LIMIT and delivery.verdict == ("Fuse out" if late else "Clear"),
			"Accept exactly the deadline")


func test():
	simulations()
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://routes-%d.cfg" % OS.get_process_id()
	var sprint = g.sprint
	sprint.records.folder = "user://routes-%d" % OS.get_process_id()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	var home = g.roster.home
	g.bots(1, 0)
	g.toggle_device(-2)
	g.collection.bind_seat(g, 1, 2)
	var couch = g.sim
	var roster = g.devices.duplicate()
	home.go(g, "challenges")
	key(KEY_ENTER)
	play(F.Sprint.WALL)
	key(KEY_ESCAPE)
	key(KEY_DOWN)
	check(sprint.room == Routes.Lava and not sprint.records.best(2), "New Lava board")
	key(KEY_ENTER)
	var a = sprint.run
	var reference = g.sim.MAPS[a.room.ARENA].duplicate(true)
	play(F.LIFT, 125)
	var p = g.sim.players[0]
	check(p.ground and p.pos.y == g.sim.floors[1][1] and p.pos.y < 360, "Lift carries the runner")
	var y = p.pos.y
	key(KEY_ESCAPE)
	play(F.BURN)
	check(p.pos.y == y and a.ticks == 125, "Paused lift")
	key(KEY_R)
	check(not a.ticks and g.sim.machines.previous.is_empty() and g.sim.floors[1][1] == 500, "Restart resets lift")
	play(F.LIFT)
	check(a.crossings == [197,341,491,615] and sprint.records.best(2) == 615, "Lift splits")
	key(KEY_R)
	play(F.SKIP)
	check(sprint.rival.ticks == 615 and a.crossings == [98,215,337,442], "Shortcut and old ghost")
	key(KEY_R)
	play(F.BURN)
	check(a.verdict == "Lava!" and sprint.records.times(2) == [442,615], "Burn never ranks")
	check(g.sim.MAPS[a.room.ARENA] == reference, "Unchanged Cinder Pit")
	key(KEY_ESCAPE)
	check(sprint.room == Routes.Lava and g.sim == couch and g.devices == roster, "Restore seats and room")
	key(KEY_BRACKETRIGHT)
	check(sprint.room == Routes.Delivery and not sprint.records.best(2), "New Delivery board")
	key(KEY_ENTER)
	a = sprint.run
	play(F.DROP, 94)
	check(not a.route.carrying and a.route.drops == 1 and a.route.recover_at == 184, "Drop lockout")
	key(KEY_ESCAPE)
	play(F.BELT)
	check(a.ticks == 94, "Paused fuse")
	key(KEY_R)
	check(not a.ticks and not a.route.drops and not a.route.recover_at and not a.route.carrying, "Fresh parcel")
	play(F.BELT)
	check(a.crossings == [30,179,256,336], "Belt route")
	key(KEY_R)
	play(F.GAP)
	check(a.crossings == [30,174,241,294], "Gap route")
	key(KEY_R)
	play(F.DROP)
	check(a.route.drops == 1 and a.verdict == "Clear" and a.ticks == 387, "Drop and recover")
	key(KEY_R)
	play(F.EXPIRE)
	check(a.verdict == "Fuse out" and sprint.records.times(2) == [294,336,387], "Fuse failure excluded")
	key(KEY_ESCAPE)
	for i in range(2, Routes.ROOMS.size()):
		key(KEY_DOWN)
	check(sprint.room == Routes.Sprint and g.sim == couch and g.devices == roster, "Wrap and restore")
	for i in 3:
		var db = Records.new(Routes.ROOMS[i])
		db.folder = sprint.records.folder
		check(db.best(2) == [436,442,294][i] and db.playable(2), "Distinct reloaded ghost")
		check(db.best(1) == 0, "Separate profiles")
	print("Challenge routes: %d checks, %d failures" % [checks, failures])
	g.free()
	quit(failures)
