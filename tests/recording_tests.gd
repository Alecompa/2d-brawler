extends "res://tests/fixtures/scene_suite.gd"

const DT = 1.0 / 120
const Tape = preload("res://code/replay/tape.gd")
const Reader = preload("res://code/headless/replay_reader.gd")
var g
var truth = {}


func key(code, pressed = true):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	g._input(e)
	return e


func codec():
	var writer = Tape.Codec.new()
	var frames = [
		[Vector2(3, -4), 7, true, 0.5, "ko", PackedInt32Array([1, 2]), []],
		[Vector2(3, -4), 7, false, 0.25, "ko", PackedInt32Array([1, 900000]), []],
		[Vector2(-300, 12), -7, false, 0.0, "stomp", PackedInt32Array(), [[1, 2], [3]]],
		[Vector2(-300, 12), 1 << 29, false, 0.0, "stomp", PackedInt32Array(), [[1, 2], {4: "pad"}]],
	]
	for frame in frames:
		writer.add(frame)
	var reader = Tape.Codec.Reader.new(writer.data, writer.count)
	check(not reader.failed and reader.frames.size() == 4, "Every frame is read")
	for i in 4:
		var got = reader.value(i)
		got[2] = got[2] != 0
		check(got == frames[i], "Frame %d survives packing" % i)
	var still = writer.data.size()
	writer.add(frames[3])
	check(writer.data.size() - still == 2, "A still moment costs two bytes")
	for cut in [1, 9, writer.data.size() / 2, writer.data.size() - 1]:
		var broken = Tape.Codec.Reader.new(writer.data.slice(0, cut), writer.count)
		check(broken.failed, "A cut stream is noticed")


# Two fierce bots and a scripted seat play real rounds through the scene.
func play_match():
	g.devices = [-2, g.BOT, g.BOT]
	g.sim.tune.Wins = 2
	g.roster.rotation = [0, 5, 14]
	g.launch()
	var guard = 0
	var pieces = 0
	var current = null
	while g.mode != "over" and guard < 60000:
		guard += 1
		var wave = guard / 40 % 4
		g.scripted = {0: [g.Sim.RIGHT, g.Sim.JUMP, g.Sim.LEFT | g.Sim.FIRE, g.Sim.GRAB][wave]}
		g.step_game(DT)
		g.tape.step(g)
		var part = g.tape.part
		if part != null and part != current:
			pieces += 1
			current = part
		if part != null and (g.tape.ticks - 1) % Tape.STRIDE == 0 and guard % 11 == 0:
			truth[[pieces - 1, g.tape.ticks - 1]] = [
				g.sim.players.duplicate(true), g.bits.duplicate(), g.sim.shots.size(), g.sim.loot.size()
			]
	check(g.mode == "over", "The match ends")


func press(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e


func compare():
	var files = Tape.list(g.tape.folder)
	check(files.size() == 1, "One file per match")
	var info = Tape.scan(files[0], true)
	check(info.number == 1 and info.marks == 0 and info.rounds == info.parts.size(), "The header counts rounds and marks")
	# A round longer than two minutes continues in another part.
	var numbers = {}
	for part in info.parts:
		numbers[part.round] = true
	check(numbers.size() == g.sim.round_no, "Every round is stored")
	var size = FileAccess.get_file_as_bytes(files[0]).size()
	print("Recording: %d bytes for %.1f s, %.0f bytes a second" % [size, info.ticks / 120.0, size * 120.0 / info.ticks])
	check(size * 120.0 / info.ticks < 1800, "Under 1.8 KB a second")
	var seen = 0
	for n in info.parts.size():
		var part = info.parts[n]
		check(g.theater.view.open(g, part), "Round %d opens" % part.round)
		for spot in truth:
			if spot[0] != n or spot[1] >= part.ticks:
				continue
			seen += 1
			g.theater.view.show_frame(g, spot[1] / part.stride)
			var sim = g.theater.view.sim
			var real = truth[spot]
			for i in 3:
				var a = real[0][i]
				var b = sim.players[i]
				check(
					a.pos.distance_to(b.pos) < 1 and a.gun == b.gun and a.alive == b.alive and a.face == b.face
					and a.aim.distance_to(b.aim) < 0.02 and absf(a.cd - b.cd) < 0.01,
					"Cat %d at %s" % [i, spot]
				)
				check(Tape.bits_at(part, i, spot[1]) == real[1][i], "Buttons of cat %d at %s" % [i, spot])
			check(sim.shots.size() == real[2] and sim.loot.size() == real[3], "Shots and weapons at %s" % [spot])
	check(seen > 20, "Compared %d moments" % seen)


func watch():
	var home = g.roster.home
	home.go(g, "home")
	home.cursor_index = 0
	for step in [[JOY_BUTTON_DPAD_DOWN, 3], [JOY_BUTTON_DPAD_RIGHT, 4], [JOY_BUTTON_DPAD_RIGHT, 5],
			[JOY_BUTTON_DPAD_RIGHT, 3], [JOY_BUTTON_DPAD_UP, 0], [JOY_BUTTON_DPAD_DOWN, 3]]:
		home.handle(g, press(0), step[0], 0)
		check(home.cursor_index == step[1], "Home focus reaches %d" % step[1])
	home.select(g, -2)
	check(g.ui.page == "Replays", "Home opens the replays")
	var rows = g.ui.choices(g, "Replays")
	check(rows.size() == 4 and rows[0] == "Load file" and rows[1].begins_with("1   "), "The list names the recording")
	g.ui.act(g, rows[1], 1, -2)
	var t = g.theater
	check(t.showing and t.index == 0 and t.tick == 0, "It opens at the start")
	g._process(0.1)
	check(is_equal_approx(t.tick, 12), "Plays at full speed")
	key(KEY_DOWN)
	key(KEY_DOWN)
	g._process(0.1)
	check(is_equal_approx(t.tick, 15), "A quarter of the speed")
	key(KEY_SPACE)
	key(KEY_RIGHT)
	key(KEY_RIGHT, false)
	check(t.tick == 16, "One tick forward")
	key(KEY_LEFT)
	key(KEY_LEFT, false)
	key(KEY_LEFT)
	key(KEY_LEFT, false)
	check(t.tick == 14, "Two ticks back")
	# Marks are made while watching. They keep their number and stay in the file.
	key(KEY_SPACE)
	key(KEY_M)
	check(not t.playing and t.notice.begins_with("MARK 1   ROUND 1   0:00.1"), "A mark stops at the moment: " + t.notice)
	key(KEY_M)
	check(t.info.spots.size() == 1, "The same moment is not marked twice")
	key(KEY_BRACKETRIGHT)
	check(t.index == 1 and t.tick == 0, "Next round")
	t.seek(g, 200)
	key(KEY_M)
	t.select(g, 0, 90)
	key(KEY_M)
	check(t.notice.begins_with("MARK 3"), "Numbers follow the order of marking")
	t.seek(g, 0)
	key(KEY_X)
	check(t.index == 0 and t.tick == 14, "First mark in the match")
	key(KEY_X)
	check(t.index == 0 and t.tick == 90, "Then the next one")
	key(KEY_X)
	check(t.index == 1 and t.tick == 200 and not t.playing, "Then the next round's")
	key(KEY_X)
	check(t.index == 0 and t.tick == 14, "And round again")
	g._process(0.01)
	check(g.world.game == t.view, "The recording is on the stage")
	key(KEY_ESCAPE)
	g._process(0.01)
	check(not t.showing and g.world.game == g and g.ui.page == "Replays", "Back to the list")
	g.ui.replays.refresh(g)
	check("3 MARKS" in g.ui.value(g, rows[1]), "The list counts the marks: " + g.ui.value(g, rows[1]))
	g.ui.back(g)
	check(g.ui.page == "" and home.screen == "home", "Back to the home screen")
	g.ui.open("Settings")
	g.ui.act(g, "Replays", 1, -2)
	g.ui.back(g)
	check(g.ui.page == "Settings", "Or back to the settings")


# A file from somebody else, dropped on the window or named at the start.
func load_file():
	var own = Tape.list(g.tape.folder)[0]
	var path = ProjectSettings.globalize_path(g.tape.folder) + "/from a friend.fuse"
	DirAccess.copy_absolute(ProjectSettings.globalize_path(own), path)
	var r = g.ui.replays
	r.dropped(g, PackedStringArray(["/tmp/photo.png"]))
	check(not g.theater.showing, "Other files are ignored")
	g.mode = "play"
	r.dropped(g, PackedStringArray([path]))
	check(not g.theater.showing, "Nothing opens in the middle of a round")
	g.mode = "lobby"
	r.dropped(g, PackedStringArray([path]))
	check(g.theater.showing and g.theater.info.spots.size() == 3, "A dropped file opens with its marks")
	check(g.theater.title(g) == "from a friend", "It goes by its name: " + g.theater.title(g))
	g.theater.close(g)
	r.start(g, PackedStringArray(["--watch", "1", "--round", "2", "--at", "1.5"]))
	var t = g.theater
	check(t.showing and t.part().round == 2 and t.tick == 180 and not t.playing, "Start at a moment")
	check(t.title(g) == "REPLAY 1", "An own file goes by its number")
	t.close(g)
	r.start(g, PackedStringArray(["--watch", "77"]))
	check(not t.showing and g.ui.message != "", "A missing file is explained")
	DirAccess.remove_absolute(path)


# The headless mode follows a round as text.
func read_aloud():
	var path = Tape.list(g.tape.folder)[0]
	var number = str(Tape.number_of(path))
	check(Tape.find("latest", g.tape.folder) == path, "Find the newest recording")
	check(Tape.find(number, g.tape.folder) == path, "Find one by its number")
	check(Tape.find("9999", g.tape.folder) == "", "Miss a wrong number")
	check(Reader.pressed(1 | 16 | 64) == ["left", "jump", "fire"], "Name the buttons")
	var info = Tape.scan(path, true)
	var story = Reader.summary(info.parts[0])
	check(story.seats.size() == 3 and story.duel_rules and Reader.marks(info, 0).size() == 2, "Sum up a round")
	var reader = Tape.Codec.Reader.new(info.parts[0].frames, info.parts[0].count)
	var row = Reader.moment(info.parts[0], reader, 60)
	check(row.mode == "play" and row.cats.size() == 3 and row.cats[0].pos is Array, "Describe a moment")
	check(JSON.stringify([story, row]).length() > 200, "Write it as JSON")


func damaged():
	var path = Tape.list(g.tape.folder)[0]
	var bytes = FileAccess.get_file_as_bytes(path)
	var whole = Tape.scan(path, true)
	var f = FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(bytes.slice(0, bytes.size() - 10))
	f.close()
	var short = Tape.scan(path, true)
	check(short.parts.size() == whole.parts.size() and short.spots.size() == 2, "An unfinished part is skipped")
	check(Tape.note(path, 1, 300) == 3, "A mark replaces the unfinished part")
	short = Tape.scan(path, true)
	check(short.spots.size() == 3 and short.spots[2].tick == 300, "And can be read again")
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer("not a recording".to_utf8_buffer())
	f.close()
	check(Tape.scan(path) == null and not g.theater.open(g, path), "Other files are refused")


func run():
	codec()
	seed(11)
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://recording-%d.cfg" % OS.get_process_id()
	g.mixer.settings_path = g.bindings.path
	root.add_child(g)
	g.tape.folder = "user://recording-%d" % OS.get_process_id()
	g.set_physics_process(false)
	g.set_process(false)
	g.muted = true
	g.roster.title = false
	g.bindings.auto_replay = false
	play_match()
	compare()
	g.lobby()
	watch()
	load_file()
	read_aloud()
	damaged()
	g.free()
	print("Recording: ", failures, " failures")
	quit(failures)
