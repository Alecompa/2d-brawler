extends SceneTree

var game
var failures = 0


func _initialize():
	run.call_deferred()


func capture(name):
	game._process(0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	image.resize(960, 540, Image.INTERPOLATE_NEAREST)
	if image.save_png("user://lab-" + str(name) + ".png") != OK:
		failures += 1
	return image


func run():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://lab-render-%d.cfg" % OS.get_process_id()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.muted = true
	game.roster.title = false
	game.toggle_device(-2)
	await capture("lobby")
	var gallery = Image.create(1280, 1800, false, Image.FORMAT_RGBA8)
	for i in game.sim.TRAINING:
		game.open_lab(i)
		game.clock_time = 17.1 if i == game.sim.MEDIUM else 5.1
		if i == game.sim.Arenas.SHRINE:
			var s = game.sim
			for tick in 220:
				var keys = s.JUMP if tick != 100 else 0
				if tick < 44 or tick >= 168:
					keys |= s.RIGHT
				s.tick([keys], 1.0 / 120)
			s.events.clear()
			if s.players[0].pos.y != 224:
				push_error("Missed gate")
				failures += 1
		var frame = await capture(i)
		game._process(0.18)
		var next = await capture("motion")
		if frame.get_data() == next.get_data():
			push_error("Static scene " + str(i))
			failures += 1
		frame.resize(640, 360, Image.INTERPOLATE_NEAREST)
		frame.convert(Image.FORMAT_RGBA8)
		gallery.blit_rect(frame, Rect2i(0, 0, 640, 360), Vector2i(i % 2 * 640, i / 2 * 360))
		var target = 2 if i in [0, 8, 9] else 0
		game.sim.scenery.smash(game.sim, target, 0)
		if i == 0:
			game.sim.scenery.smash(game.sim, 4, 0)
		for event in game.sim.events:
			game.effect(event)
		for step in 13:
			game._process(1.0 / 120)
		if game.sparks.is_empty():
			push_error("Missing debris")
			failures += 1
		await capture("broken-" + str(i))
		for step in 60:
			game._process(1.0 / 60)
		if not game.sparks.is_empty():
			push_error("Debris failed to clear")
			failures += 1
	if gallery.save_png("user://lab-gallery.png") != OK:
		failures += 1
	game.paused = true
	await capture("pause")
	print("Map Lab render checks: ", failures, " failures")
	quit(failures)
