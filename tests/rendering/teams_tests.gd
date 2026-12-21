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
	if Capture.save(frame, "teams-" + label) != OK:
		failures += 1
	return frame


func check(ok, label):
	if not ok:
		push_error(label)
		failures += 1


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	Capture.manual_frames(g)
	g.muted = true
	g.crt.visible = false
	g.camera.dynamic = false
	g.bindings.auto_replay = false
	g.toggle_device(-2)
	g.roster.home.party = true
	g.roster.home.go(g, "games", 2)
	await snap("games")
	g.roster.home.select(g, -2)
	var lobby = await snap("lobby")
	check(lobby.get_pixel(72, 47).r > 0.9 and lobby.get_pixel(148, 47).g > 0.9, "Seat emblems")
	g.toggle_device(-1)
	g.bots(1)
	g.bots(1)
	g.roster.activate(g, "Sides", 1)
	await snap("pairs")
	g.ui.open("Rules")
	g.ui.index = 2
	await snap("rules")
	g.ui.open("")
	g.sim.tune.Wins = 1
	g.launch()
	await snap("ready")
	g.mode = "play"
	for i in 12:
		g.step_game(1.0 / 120)
	var clip = g.highlights.record(g)
	g.highlights.view.load_frame(g, clip, Vector2.ZERO, 0)
	check(g.highlights.view.seat_tag(2) == "B3", "Bot marker in replay")
	var frame = await snap("play")
	check(frame.get_pixel(101, 168).r > 0.9 and frame.get_pixel(219, 168).g > 0.9, "Both scores")
	g.toggle_crt()
	await snap("crt")
	g.toggle_crt()
	for i in [0, 1]:
		g.sim.kill(g.sim.players[i])
	for tick in 95:
		g.step_game(1.0 / 120)
	await snap("result")
	for tick in 90:
		g.step_game(1.0 / 120)
	g.ui.podium.update(g, 0)
	g.ui.podium.update(g, 0.52)
	var podium = await snap("podium")
	check(g.mode == "over" and podium.get_pixel(80, 90).g > 0.9, "Moon winners together")
	check(podium.get_pixel(230, 99).r > 0.9, "Sun runners up")
	# Raising the target for a rematch must not move the crowns to the other pair.
	g.sim.scores = [1, 1, 0, 0]
	g.sim.tune.Wins = 5
	var retuned = await snap("retuned")
	check(retuned.get_pixel(80, 90).is_equal_approx(g.GOLD), "Keep Sun on top after retuning")
	print("Team art ", failures, " failures")
	quit(int(failures > 0))
