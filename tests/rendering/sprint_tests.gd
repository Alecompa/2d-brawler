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


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://sprint-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	Capture.manual_frames(g)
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
	home.select(g, -2)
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
	g.sprint.retry(g)
	await frame("retry")
	for hz in [30, 60, 120]:
		g.sprint.retry(g)
		var masks = Routes.inputs(Routes.WALL)
		@warning_ignore("integer_division")
		var stride = 120 / hz
		for i in range(0, masks.size(), stride):
			for j in range(i, mini(i + stride, masks.size())):
				g.sprint.step(g, masks[j])
			await frame("", 1.0 / hz)
		check(g.sprint.run.ticks == Routes.WALL_TICKS and g.sprint.run.verdict == "Clear", "Wall at %d" % hz)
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
