extends "res://tests/fixtures/scene_suite.gd"

# The duel rules and the recording viewer as the player sees them.
const Capture = preload("res://tests/rendering/capture.gd")
const Tape = preload("res://code/replay/tape.gd")
var g


class Still:
	var level = 0

	func controls(_sim, _p, _dt):
		return 0


func snap(label):
	await process_frame
	g._process(0.0)
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image()
	check(Capture.save(frame, "duel-" + label) == OK, "Save " + label)
	return frame


func colours(frame):
	var seen = {}
	for y in range(0, frame.get_height(), 8):
		for x in range(0, frame.get_width(), 8):
			seen[frame.get_pixel(x, y).to_rgba32()] = true
	return seen.size()


func differs(a, b):
	var count = 0
	var step = maxi(1, a.get_width() / 320)
	for y in range(0, a.get_height(), step):
		for x in range(0, a.get_width(), step):
			count += int(a.get_pixel(x, y) != b.get_pixel(x, y))
	return count


func place(p, at, face = 1):
	p.pos = at
	p.last_pos = at
	p.v = Vector2.ZERO
	p.face = face
	p.ground = true
	p.guard = 0.0


func run():
	g = load("res://scenes/arena.tscn").instantiate()
	root.add_child(g)
	Capture.manual_frames(g)
	g.muted = true
	g.crt.visible = false
	g.camera.dynamic = false
	g.tape.folder = "user://duel-render-%d" % OS.get_process_id()
	g.toggle_device(-2)
	g.toggle_device(-1)
	g.bots(1)
	g.roster.rotation = [0]
	g.launch()
	g.step_game(2)
	g.mode = "play"
	var s = g.sim
	check(s.duel.active, "Versus uses the duel rules")
	await snap("arena")
	var a = s.players[0]
	var b = s.players[1]
	var c = s.players[2]
	for i in g.brains.size():
		if g.brains[i]:
			g.brains[i] = Still.new()
	place(a, Vector2(420, 622))
	place(b, Vector2(640, 622), -1)
	place(c, Vector2(860, 622), -1)
	a.gun = 0
	a.ammo = 8
	b.gun = 0
	b.ammo = 8
	a.pos.y = 480
	a.ground = false
	a.glide = 0.37
	a.v = Vector2(0, 165)
	a.aim = Vector2.UP
	b.crouch = true
	b.aim = Vector2.LEFT
	s.duel.floor_cat(s, c)
	c.flop = 0.4
	var poses = await snap("poses")
	a.glide = 0.0
	b.crouch = false
	c.limp = false
	c.flop = 0.0
	var plain = await snap("plain")
	check(differs(poses, plain) > 40, "Glide, crouch and knock-out have their own look")
	# The last cat has to outlive the burning word.
	for i in 40:
		g._physics_process(1.0 / 120)
	s.kill(b)
	s.kill(c)
	for i in 60:
		g._physics_process(1.0 / 120)
	check(g.mode == "play" and s.fuse > 0, "The word burns while the round goes on")
	var early = await snap("fuse-early")
	for i in 90:
		g._physics_process(1.0 / 120)
	var late = await snap("fuse-late")
	check(differs(early, late) > 20, "It gets shorter")
	s.kill(a)
	for i in 90:
		g._physics_process(1.0 / 120)
	check(g.mode == "result" and s.winner == -1, "Nobody scores")
	await snap("nobody")
	g.tape.cut()
	g.lobby()
	g.set_debug(true)
	g.ui.switch_tab(g, -1, 0)
	check(g.movement_panel.duel, "Open the duel sheet")
	await snap("sheet")
	g.movement_panel.opened = false
	g.set_debug(false)
	var files = Tape.list(g.tape.folder)
	check(files.size() == 1, "One recording")
	g.theater.open(g, files[0])
	g.theater.seek(g, 30)
	g.theater.playing = false
	var viewer = await snap("viewer")
	check(colours(viewer) > 20, "The viewer draws the arena")
	g.theater.seek(g, 150)
	g.theater.mark(g)
	await snap("viewer-fuse")
	g.theater.close(g)
	g.ui.replays.enter(g, true)
	await snap("list")
	g.ui.open("")
	g.roster.home.go(g, "home", 3)
	await snap("home")
	for path in files:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.tape.folder))
	quit(failures)
