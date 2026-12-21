extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
const F = preload("res://tests/fixtures/routes.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func check(ok, label):
	if not ok:
		failures += 1
		push_error(label)


func prefix():
	return "routes-"


func frame(name, dt = 0.0, pause = false):
	await process_frame
	g.paused = pause
	g._process(dt)
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	check(image.get_size() == Vector2i(320,180), "Native grid")
	check(Capture.save(image, prefix() + name) == OK, "Save " + name)
	return image


func click(x, y):
	var e = InputEventMouseButton.new()
	e.position = Vector2(x, y)
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	g._input(e)


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.pressed = true
	g._input(e)


func movie(pair, film):
	var masks = F.Sprint.inputs(pair[1])
	var sprint = g.sprint
	var name = pair[0]
	var serial = 0
	for i in range(-20, pair[2] + 68, 4):
		if i >= 0:
			g.paused = false
			for j in range(i, mini(i + 4, pair[2])):
				sprint.step(g, masks[j])
		if film:
			await frame("%s-%03d" % [name, serial], 1.0 / 30)
		elif i in [0, 40, 100, 148, 220, 280, 400, 900] and i < pair[2]:
			await frame("%s-%03d" % [name, serial], 1.0 / 30)
		serial += 1
	check(sprint.run.ticks == pair[2] and sprint.run.verdict == pair[3], "Finish " + name)
	var splits = await frame(name + "-result")
	click(225, 13)
	var times = await frame(name + "-times")
	check(sprint.tab == 1 and splits.get_data() != times.get_data(), "Tabs " + name)


func run():
	await capture_rooms(1, ["lava", "delivery"], [F.CASES.slice(0, 3), F.CASES.slice(3)], "FUSE_ROUTES_FILM")


func capture_rooms(first, slugs, groups, flag):
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://routes-%d.cfg" % OS.get_process_id()
	g.sprint.records.folder = "user://routes-render-%d" % OS.get_process_id()
	root.add_child(g)
	Capture.manual_frames(g)
	g.set_process_input(false)
	g.muted = true
	var home = g.roster.home
	home.go(g, "home", 2)
	home.select(g, -2)
	home.cursor_index = 2
	home.select(g, -2)
	var film = Capture.enabled() and OS.get_environment(flag) == "1"
	for i in first - 1:
		click(297, 39)
	for n in groups.size():
		var index = first + n
		var slug = slugs[n]
		click(297, 39)
		check(g.sprint.room_index == index, "Pointer room")
		await frame(slug + "-card")
		click(160, 146)
		await frame(slug + "-start")
		for pair in groups[n]:
			if g.sprint.run.verdict:
				key(KEY_ENTER)
				check(g.sprint.tab == 0 and not g.sprint.run.ticks, "Restart from leaderboard")
			await movie(pair, film)
		key(KEY_R)
		g.sprint.pause(g)
		await frame(slug + "-pause", 0, true)
		click(160, 131)
		check(home.screen == "challenges" and g.sprint.room_index == index, "Return to correct room")
		await frame(slug + "-on")
		click(250, 146)
		await frame(slug + "-off")
		click(250, 146)
	click(21, 39)
	check(g.sprint.room_index == first + groups.size() - 2, "Previous room")
	click(292, 12)
	check(home.screen == "solo", "Back to Solo")
	print("Route renders: ", failures, " failures")
	g.free()
	quit(failures)
