extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
const Routes = preload("res://tests/fixtures/sprint.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func frame(name, dt = 0.0, paused = false):
	await process_frame
	# Manual frames may lose window focus to the test runner.
	g.paused = paused
	g._process(dt)
	await RenderingServer.frame_post_draw
	if name.is_empty():
		return
	var image = root.get_texture().get_image()
	check(Capture.save(image, "sprint-" + name) == OK, "Save " + name)
	return image


func movie(label, route):
	var serial = 0
	var masks = Routes.inputs(route)
	for i in range(-24, masks.size() + 96, 4):
		for j in 4:
			if i + j >= 0 and i + j < masks.size():
				g.sprint.step(g, masks[i + j])
		await frame("%s-%03d" % [label, serial], 1.0 / 30)
		serial += 1


func click_at(point):
	var event = InputEventMouseButton.new()
	event.position = point
	event.button_index = MOUSE_BUTTON_LEFT
	g.set_process_input(true)
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)
	g.set_process_input(false)


func compare_ghost():
	var sprint = g.sprint
	sprint.rooms(g)
	var home = g.roster.home
	await frame("ghost-card")
	click_at(Vector2(251, 146))
	await frame("ghost-off")
	click_at(Vector2(251, 146))
	click_at(Vector2(292, 12))
	check(home.screen == "solo" and home.cursor_index == 2, "Back with ghost available")
	click_at(Vector2(65, 110))
	click_at(Vector2(160, 146))
	var rival = sprint.rival
	check(rival.get("ticks") == Routes.SAFE_TICKS, "Ghost follows saved safe run")
	var masks = Routes.inputs(Routes.WALL)
	for i in 156:
		sprint.step(g, masks[i])
		if i == 54:
			# Freeze interpolation across the two readbacks as well as simulation.
			var player = g.sim.players[0]
			var last = player.last_pos
			player.last_pos = player.pos
			var overlap = await frame("overlap")
			check(sprint.art.split(sprint.run, rival) == "EVEN", "Even first gate")
			sprint.rival = {}
			var solo = await frame("overlap-solo")
			var foot = g.screen_pos(g.sim.players[0])
			var body = Rect2i(Vector2i(foot) - Vector2i(7, 16), Vector2i(14, 16))
			check(overlap.get_region(body).get_data() == solo.get_region(body).get_data(),
				"Ghost never paints over the live cat")
			player.last_pos = last
			sprint.rival = rival
	var ahead = await frame("ahead")
	check(sprint.art.split(sprint.run, rival) == "-0.13", "Ahead of saved gate two")
	sprint.rival = {}
	var off = await frame("alone")
	var foot = sprint.Attempt.Recording.sample(rival.track, 156, 1.0).pos
	var area = Rect2i(Vector2i(foot) - Vector2i(7, 16), Vector2i(14, 16))
	check(ahead.get_region(area).get_data() != off.get_region(area).get_data(), "Visible ghost")
	check(sprint.art.split(sprint.run, {}) == "", "Hide split with ghost")
	sprint.rival = rival
	sprint.pause(g)
	for i in 30:
		sprint.step(g, masks[156])
	check(sprint.run.ticks == 156 and sprint.run.recording.data.size() == 156 * sprint.Attempt.Recording.STRIDE,
		"Pause freezes both recordings")
	sprint.retry(g)


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://sprint-%d.cfg" % OS.get_process_id()
	g.sprint.records.folder = "user://sprint-render-%d" % OS.get_process_id()
	root.add_child(g)
	Capture.manual_frames(g)
	g.set_process_input(false)
	g.ui.pad_input = false
	g.muted = true
	var home = g.roster.home
	home.go(g, "home", 2)
	await frame("home")
	home.select(g, -2)
	home.cursor_index = 2
	await frame("solo")
	home.select(g, -2)
	var card = await frame("card")
	check(card.get_size() == Vector2i(320,180), "Native room card")
	click_at(Vector2(292, 12))
	check(home.screen == "solo", "Top Back on fresh card")
	click_at(Vector2(292, 12))
	check(home.screen == "home", "Top Back from Solo")
	click_at(Vector2(260, 100))
	click_at(Vector2(47, 110))
	click_at(Vector2(160, 146))
	var start = await frame("start")
	check(start.get_data() != card.get_data(), "Room opens")
	var film = Capture.enabled() and OS.get_environment("FUSE_SPRINT_FILM") == "1"
	for pair in [["safe", Routes.SAFE], ["wall", Routes.WALL], ["recovery", Routes.RECOVER], ["fall", Routes.FALL]]:
		if g.sprint.run.verdict:
			var retry = InputEventKey.new()
			retry.keycode = KEY_ENTER
			retry.pressed = true
			g._input(retry)
			check(not g.sprint.run.ticks and not g.paused, "Immediate retry")
		if film:
			await movie(pair[0], pair[1])
		else:
			var masks = Routes.inputs(pair[1])
			for i in masks.size():
				g.sprint.step(g, masks[i])
				if i in [55, 121, 199, 251, 321, 411]:
					await frame("%s-%03d" % [pair[0], i], 0.1)
		var result = await frame(pair[0] + "-result")
		check(result.get_data() != start.get_data(), "Result overlay")
		check(g.sprint.run.verdict == ("Fell off" if pair[0] == "fall" else "Clear"), pair[0])
		click_at(Vector2(222, 15))
		var times = await frame(pair[0] + "-times")
		check(g.sprint.tab == 1 and times.get_data() != result.get_data(), "My times")
		if pair[0] == "safe":
			await compare_ghost()
	g.sprint.retry(g)
	await frame("retry")
	var reference = g.sprint.records.lookup(g.sprint.profile).track
	for hz in [30, 60, 120]:
		g.sprint.retry(g)
		var masks = Routes.inputs(Routes.WALL)
		@warning_ignore("integer_division")
		var stride = 120 / hz
		for i in range(0, masks.size(), stride):
			for j in range(i, mini(i + stride, masks.size())):
				g.sprint.step(g, masks[j])
			await frame("", 1.0 / hz)
		check(g.sprint.run.recording.data == reference, "Exact playback at %d" % hz)
		check(g.sprint.run.ticks == Routes.WALL_TICKS and g.sprint.run.verdict == "Clear", "Wall at %d" % hz)
	g.sprint.hidden[g.sprint.profile] = true
	g.sprint.retry(g)
	for mask in Routes.inputs(Routes.WALL):
		g.sprint.step(g, mask)
	check(g.sprint.rival.is_empty() and g.sprint.run.recording.data == reference, "Identical with ghost off")
	g.sprint.retry(g)
	g.sprint.pause(g)
	await frame("pause", 0, true)
	g.paused = false
	g.crt.visible = true
	await frame("crt")
	check(g.camera.zoom == 1 and g.camera.offset == Vector2.ZERO, "Full course in frame")
	g.sprint.rooms(g)
	print("Sprint renders: ", failures, " failures")
	quit(failures)
