extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
var g
var failures = 0


func _initialize():
	run.call_deferred()


func snap(label):
	await process_frame
	g.paused = false
	g._process(0.0)
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image()
	if Capture.save(frame, "pick-" + label) != OK:
		failures += 1
	return frame


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	Capture.manual_frames(g)
	g.muted = true
	for rule in ["Win fuse", "Long rest"]:
		g.sim.duel.toggle(rule)
	g.crt.visible = false
	g.camera.dynamic = false
	g.toggle_device(-2)
	g.roster.home.party = true
	g.roster.home.go(g, "games", 1)
	await snap("games")
	g.roster.home.select(g, -2)
	g.toggle_device(-1)
	g.bots(1)
	g.bots(1)
	g.roster.rotation = [0]
	await snap("lobby")
	g.launch()
	g.mode = "play"
	for i in [0, 3, 1]:
		g.sim.kill(g.sim.players[i])
	for tick in 170:
		g.step_game(1.0 / 120)
	var h = g.sim.pick
	var first = await snap("opening")
	if g.mode != "pick" or first.get_pixel(20, 100).r < 0.8:
		push_error("Missing gold focus on Moon Cats")
		failures += 1
	var e = InputEventKey.new()
	e.keycode = KEY_D
	e.pressed = true
	g._input(e)
	g.step_game(1.0 / 120)
	var second = await snap("focus")
	if second.get_pixel(118, 100).r < 0.8 or second.get_pixel(20, 100).r > 0.8:
		push_error("Focus failed to move")
		failures += 1
	h.ticks = 65
	g.toggle_crt()
	await snap("crt")
	g.toggle_crt()
	e.keycode = KEY_SPACE
	g._input(e)
	g.step_game(1.0 / 120)
	await snap("locked")
	for i in 36:
		g.step_game(1.0 / 120)
	await snap("ready")
	g.mode = "play"
	await snap("play")
	g.sim.party.pool = [2, 3, 6]
	for i in [1, 0, 2]:
		g.sim.kill(g.sim.players[i])
	for tick in 170:
		g.step_game(1.0 / 120)
	await snap("alternates")
	print("Loser's Pick render ", failures, " failures")
	quit(failures)
