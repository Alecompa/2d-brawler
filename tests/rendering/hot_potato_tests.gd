extends SceneTree

const Capture = preload("res://tests/rendering/capture.gd")
const Scenario = preload("res://tests/fixtures/scenario.gd")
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
	if Capture.save(frame, "hot-" + label) != OK:
		failures += 1
	return frame


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	g.bindings.path = "user://party-view-%d.cfg" % OS.get_process_id()
	root.add_child(g)
	Capture.manual_frames(g)
	g.muted = true
	g.crt.visible = false
	g.camera.dynamic = false
	g.toggle_device(-2)
	g.roster.home.party = true
	g.roster.home.go(g, "games")
	await snap("picker")
	g.roster.home.select(g, -2)
	# Changing game without changing arenas must refresh the box art.
	g.ui.open("Arena")
	g.ui.index = g.sim.Arenas.FREIGHT + 1
	await snap("freight")
	var chase = g.ui.picker.view.get_texture().get_image()
	g.roster.home.game_type = 1
	await snap("freight-pick")
	var armed = g.ui.picker.view.get_texture().get_image()
	if chase.get_data() == armed.get_data():
		push_error("Prize boxes must only appear in the armed preview")
		failures += 1
	g.ui.open("")
	g.roster.home.game_type = 0
	g.toggle_device(-1)
	g.bots(1)
	g.bots(1)
	g.sim.party.skins.fill(1)
	g.collection.looks.fill(g.Closet.preset(6))
	await snap("cards")
	g.launch()
	var s = g.sim
	var ready = await snap("ready")
	if ready.get_pixel(53, 3).g < 0.7:
		push_error("Missing gold carrier card")
		failures += 1
	g.mode = "play"
	var brains = Scenario.bots(4, 0, 0)
	for tick in 810:
		Scenario.step(s, brains)
	var handoff = await snap("pass")
	if s.potato.ticks != 30 or s.potato.passes == 0 or handoff.get_pixel(150, 174).r > 0.5:
		push_error("Short fuse after pass")
		failures += 1
	for tick in 10:
		Scenario.step(s, brains)
	var motion = await snap("motion")
	if handoff.get_data() == motion.get_data():
		push_error("Static chase")
		failures += 1
	var p = s.players[s.potato.carrier]
	p.pos = Vector2(1264, 100)
	p.last_pos = p.pos
	var edge = await snap("edge")
	if edge.get_pixel(282, 20).r < 0.6:
		# A spark or a brightly coloured rim must survive in the corner.
		var pink = false
		for x in range(270, 320):
			for y in range(17, 35):
				pink = pink or edge.get_pixel(x, y).is_equal_approx(g.PINK)
		if not pink:
			push_error("Edge marker lost")
			failures += 1
	g.toggle_crt()
	await snap("crt")
	g.toggle_crt()
	var frame = g.highlights.record(g)
	g.highlights.view.load_frame(g, frame, Vector2.ZERO, 0)
	g.highlights.showing = true
	g.update_view(0.0)
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	Capture.save(root.get_texture().get_image(), "hot-replay")
	print("Hot Potato render ", failures, " failures")
	quit(failures)
