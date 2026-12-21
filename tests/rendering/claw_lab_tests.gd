extends SceneTree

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
	if image.save_png("user://claw-" + label + ".png") != OK:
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
	for layout in 2:
		game.claw_layout = layout
		game.train()
		game.camera.dynamic = false
		var s = game.sim
		for i in 45:
			s.tick([0], 1.0 / 120)
		var full = await snap(str(layout))
		for i in 35:
			s.tick([0], 1.0 / 120)
		var next = await snap(str(layout) + "-motion")
		if full.get_data() == next.get_data():
			push_error("Claw Lab machinery did not animate")
			failures += 1
		game.camera.dynamic = true
		game.camera.fresh = true
		await snap(str(layout) + "-spawn")
		await snap(str(layout) + "-pause", true)
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = game.ui.pointer[1].get_center()
		click.pressed = true
		game._input(click)
		if s.dojo.layout != 1 - layout or not game.paused:
			push_error("Mouse did not switch course")
			failures += 1
		game.claw_layout = layout
		game.sim.dojo.partner = 2
		game.train()
		await snap(str(layout) + "-partner")
		game.sim.dojo.partner = 0
	game.lobby()
	await snap("exit")
	print("Claw Lab renders: ", failures, " failures")
	quit(failures)
