extends "res://tests/fixtures/suite.gd"

const Records = preload("res://code/ui/challenges/records.gd")
const Attempt = preload("res://code/gameplay/challenges/attempt.gd")
const Routes = preload("res://tests/fixtures/sprint.gd")
const Recording = Attempt.Recording
const Room = Attempt.Room
var folder = "user://records-%d" % OS.get_process_id()


func store():
	var db = Records.new()
	db.folder = folder
	return db


func finish(route):
	var sim = Routes.S.new()
	var a = Attempt.new()
	a.reset(sim, 0)
	a.step(sim, 0)
	check(a.recording.data.is_empty(), "No idle ticks")
	var exact = true
	for mask in Routes.inputs(route):
		a.step(sim, mask)
		var track = a.recording.data
		var p = sim.players[0]
		var at = a.ticks
		exact = exact and Recording.position(track, at) == p.pos
		exact = exact and track.decode_u16((at - 1) * Recording.STRIDE + 8) == mask
		var frame = Recording.sample(track, at, 0.4)
		exact = exact and frame.pos == (p.last_pos.lerp(p.pos, 0.4) * 0.25).round()
		exact = exact and frame.face == p.face and frame.pose == Recording.pose(p)
		if a.verdict:
			break
	a.step(sim, 0)
	check(exact and not a.practice, "Position, facing, pose and inputs match every tick")
	check(Recording.valid(a.recording.data, a.ticks), "Exactly one sample per active tick")
	check(Recording.sample(a.recording.data, 0, 0).is_empty(), "No ghost before start")
	check(Recording.sample(a.recording.data, a.ticks + 1, 0).is_empty(), "Ghost disappears after finish")
	return a


func put(path, bytes):
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()


func saves(safe, wall):
	var db = store()
	check(db.best(0) == 0, "Empty folder")
	db.submit(-1, wall)
	check(db.best(-1) == wall.ticks and not FileAccess.file_exists(db.path(-1)), "Guest in memory")
	db.submit(0, safe)
	db.submit(1, wall)
	check(db.unsaved.is_empty(), "Profile writes verified")
	var fresh = store()
	check(fresh.best(-1) == 0 and fresh.best(0) == safe.ticks and fresh.best(1) == wall.ticks, "Restart with two profiles")
	check(fresh.lookup(0).get("track") == safe.recording.data, "Reload exact recording")
	check(fresh.lookup(0).get("splits") == safe.crossings, "Reload exact gate times")
	if not fresh.best(0):
		return
	var file = db.path(0)
	var bytes = FileAccess.get_file_as_bytes(file)
	put(file + ".tmp", bytes.slice(0, 10))
	check(store().best(0) == safe.ticks, "Interrupted write ignored")
	fresh.submit(0, wall)
	check(FileAccess.get_file_as_bytes(file + ".bak") == bytes, "Previous run archived")
	bytes = FileAccess.get_file_as_bytes(file)
	fresh.submit(0, safe)
	fresh.submit(0, wall)
	check(FileAccess.get_file_as_bytes(file) == bytes and store().best(0) == wall.ticks, "Tie and loss preserve bytes")
	check(store().read_run(file, 1).is_empty(), "Wrong profile")
	put(file, bytes.slice(0, bytes.size() - 3))
	var salvaged = store().lookup(0)
	check(salvaged.ticks == wall.ticks and salvaged.track.is_empty(), "Truncated ghost retains better time")
	var broken = bytes.duplicate()
	broken[-3] ^= 16
	put(file, broken)
	check(not store().playable(0), "Damaged ghost suppressed")
	put(file, bytes.slice(0, 5))
	check(store().best(0) == safe.ticks, "Bad header restores last good backup")
	for field in ["v1", "-r2", "-s1", "-9031"]:
		var stale = bytes.duplicate()
		var index = db.identity(0).find(field)
		stale[index + 1] = 57 if stale[index + 1] != 57 else 48
		put(file, stale)
		check(db.read_run(file, 0).is_empty(), "Incompatible " + field)
	put(file, bytes)
	db.submit(2, safe)
	var original = FileAccess.get_file_as_bytes(db.path(2))
	DirAccess.make_dir_absolute(db.path(2) + ".tmp")
	db.submit(2, wall)
	check(db.best(2) == wall.ticks and db.label_for(2) == "Not saved", "Write failure visible")
	check(FileAccess.get_file_as_bytes(db.path(2)) == original and store().best(2) == safe.ticks,
		"Failed update preserves existing file")


func leaderboard(safe, wall):
	var db = store()
	db.submit(4, safe)
	check(store().times(4) == [556], "Seed leaderboard from existing best alone")
	var file = db.path(4)
	var bytes = FileAccess.get_file_as_bytes(file)
	var sim = Routes.S.new()
	var a = Attempt.new()
	for wait in [7, 42, 3, 5, 6, 9, 3]:
		a.reset(sim, 0)
		for i in wait:
			a.step(sim, Routes.S.UP)
		for mask in Routes.inputs(Routes.SAFE):
			a.step(sim, mask)
		db.submit(4, a)
	check(store().times(4) == [556, 559, 561, 562, 563], "Top five unique times sorted and capped")
	check(FileAccess.get_file_as_bytes(file) == bytes, "Ranking slower runs never rewrites best")
	db.submit(4, wall)
	db.submit(4, wall)
	check(store().times(4) == [436, 556, 559, 561, 562], "Faster clear displaces only the slowest")
	check(store().times(5).is_empty(), "No other player's times")
	db.submit(-1, wall)
	db.submit(-1, safe)
	check(db.times(-1) == [436, 556] and store().times(-1).is_empty(), "Guest leaderboard never saved")
	var sidecar = file + ".times"
	var data = FileAccess.get_file_as_bytes(sidecar)
	check(db.read_times(5, sidecar).is_empty(), "Wrong profile leaderboard")
	put(sidecar, data.slice(0, 7))
	check(store().times(4) == [436] and store().playable(4), "Truncated list preserves best and ghost")
	put(sidecar, data)
	DirAccess.make_dir_absolute(sidecar + ".tmp")
	db.submit(4, finish([[Routes.S.UP, 2]] + Routes.WALL))
	check(db.board_unsaved.has(4) and FileAccess.get_file_as_bytes(sidecar) == data,
		"Failed leaderboard save leaves previous list intact")


func guards():
	var a = Attempt.new()
	var sim = Routes.S.new()
	var db = store()
	for edit in [
		func(): sim.tune.Speed += 1,
		func(): sim.movement.toggle("Cling"),
		func(): sim.combat.values[sim.combat.row_names[0]] += 1,
		func(): sim.party.rules.Overcharge = true,
		func(): sim.players[0].pos.x += 8,
		func(): a.passed = 2,
		func(): a.sensors[0] = Rect2()
	]:
		a.reset(sim, 0)
		edit.call()
		a.step(sim, Routes.RJ)
		check(a.practice, "Modified attempt is practice")
		a.verdict = "Clear"
		db.submit(3, a)
		check(not db.best(3), "Practice cannot set a best")
	a.reset(sim, 0)
	for i in Room.LIMIT + 3:
		a.step(sim, Routes.S.UP)
	check(not a.practice and a.recording.data.size() == Room.LIMIT * Recording.STRIDE, "Clean retry, bounded recording")
	db.submit(3, a)
	check(not db.best(3), "Timeout is never saved")


func run():
	var safe = finish(Routes.SAFE)
	var wall = finish(Routes.WALL)
	saves(safe, wall)
	leaderboard(safe, wall)
	guards()
	var bad = wall.recording.data.duplicate()
	bad.encode_float(0, NAN)
	check(not Recording.valid(bad, wall.ticks), "Reject non-finite position")
	bad = safe.recording.data.duplicate()
	bad.encode_u16(8, 1024)
	check(not Recording.valid(bad, safe.ticks), "Reject unknown input")
	bad = safe.recording.data.duplicate()
	bad[10] = 127
	check(not Recording.valid(bad, safe.ticks), "Reject unknown pose")
	print("Sprint records: %d checks, %d failures" % [checks, failures])
	return failures
