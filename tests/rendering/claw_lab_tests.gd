extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")

var game
var failures = 0


func _initialize():
	run.call_deferred()


func snap(label, paused = false):
	await process_frame
	game.paused = paused
	game._process(0.0)
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	if Capture.save(image, "claw-" + label) != OK:
		failures += 1
	return image


func run():
	game = load("res://scenes/arena.tscn").instantiate()
	game.bindings.path = "user://claw-view-%d.cfg" % OS.get_process_id()
	root.add_child(game)
	game.muted = true
	game.set_process(false)
	game.set_physics_process(false)
	game.roster.title = false
	game.toggle_device(-2)
	game.train()
	game.camera.dynamic = false
	var s = game.sim
	for i in 45:
		s.tick([0], 1.0 / 120)
	var full = await snap("hybrid")
	for i in 35:
		s.tick([0], 1.0 / 120)
	var next = await snap("motion")
	if full.get_data() == next.get_data():
		push_error("Claw Lab machinery did not animate")
		failures += 1
	game.camera.dynamic = true
	game.camera.fresh = true
	await snap("spawn")
	s.tick([s.DOWN | s.JUMP], 1.0 / 120)
	for i in 200:
		s.tick([0], 1.0 / 120)
		game.camera.update(s, 1.0 / 120, 4, false)
	await snap("range")
	var cam = game.camera
	for x in [404, 924]:
		var screen_x = x * cam.zoom + cam.offset.x
		if screen_x < 5 or screen_x > 315:
			push_error("Range camera cropped a spawn or target")
			failures += 1
	game.hitboxes = true
	await snap("hitboxes")
	game.hitboxes = false
	await snap("pause", true)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = game.ui.pointer[2].get_center()
	click.pressed = true
	game._input(click)
	if game.camera.dynamic or not game.paused:
		push_error("Mouse did not switch camera")
		failures += 1
	game.camera.dynamic = true
	game.sim.dojo.partner = 2
	game.train()
	await snap("partner")
	game.lobby()
	game.roster.home.go(game, "lobby")
	game.toggle_device(-1)
	game.bots(1)
	game.bots(1)
	game.train()
	for i in 180:
		game.step_game(1.0 / 120)
		game.camera.update(s, 1.0 / 120, 4, false)
	await snap("squad")
	game.lobby()
	await snap("exit")
	print("Claw Lab renders: ", failures, " failures")
	quit(failures)
