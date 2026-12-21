extends SceneTree
const Sim = preload("res://code/gameplay/match.gd")
const Brain = preload("res://code/gameplay/bot.gd")
const Framing = preload("res://code/rendering/framing.gd")
var failures = 0


func check(ok, msg):
	if not ok:
		if failures < 10:
			push_error(msg)
		failures += 1


func _initialize():
	run.call_deferred()


func run():
	var sim = Sim.new()
	var cam = Framing.new()
	sim.practice = true
	for map in Sim.MAPS.size():
		sim.start(4, map)
		sim.next(map)
		var brains = []
		for i in 4:
			brains.append(Brain.new(7 + i))
		cam.fresh = true
		var low = 10.0
		var high = 0.0
		for step in 1800:
			var bits = []
			for p in sim.players:
				bits.append(brains[p.id].controls(sim, p, 1.0 / 120))
			sim.tick(bits, 1.0 / 120)
			cam.update(sim, 1.0 / 120, 4, false)
			low = minf(low, cam.zoom)
			high = maxf(high, cam.zoom)
			for p in sim.players:
				# The sky is open, so the top of a high jump may leave the stage.
				# The camera stays inside the stage and frames everything below.
				if not p.alive or p.pos.y > sim.bounds.y * 0.87 or p.pos.y < sim.bounds.y * 0.17:
					continue
				var pos = cam.offset + p.pos * 0.25 * cam.zoom
				check(
					pos.x >= 0 and pos.x <= 320 and pos.y <= 164 and pos.y - 16 * cam.zoom >= 13,
					"Clipping on %d: %s" % [map, pos]
				)
		print(Sim.NAMES[map], " zoom ", low, " to ", high)
		check(high - low > 0.04, "camera never moves")
		cam.dynamic = false
		cam.update(sim, 0.1, 4, false)
		check(
			cam.offset == Vector2.ZERO and is_equal_approx(cam.zoom, 1280.0 / sim.bounds.x),
			"fixed full-stage view"
		)
		cam.dynamic = true

	# On a high-refresh display the camera and cat use the same sub-tick sample.
	sim.start(1, 21, Sim.LARGE)
	var cat = sim.players[0]
	cat.pos = Vector2(1300, 720)
	cat.last_pos = cat.pos - Vector2(12, 0)
	for alpha in [0.0, 0.25, 0.5, 0.75, 1.0]:
		cam.fresh = true
		cam.update(sim, 1.0 / 144, 4, false, alpha)
		check(
			is_equal_approx(cam.center.x, 322.0 + 3 * alpha), "Camera follows interpolated fighter"
		)
	# Oscillate around the 125% switching point without forcing a zoom-out.
	sim.start(2, 42)
	sim.next(0)
	cam.fresh = true
	for frame in 120:
		var spread = 397 if frame % 2 == 0 else 402
		for p in sim.players:
			p.pos = Vector2(640 + spread * (2 * p.id - 1), 394)
		cam.update(sim, 1.0 / 60, 4, false)
		check(cam.zoom == 1.25, "zoom oscillated near cap")
	# The same close-up lands on whole display pixels at every window scale.
	for p in sim.players:
		p.pos = Vector2(640 + 380 * (2 * p.id - 1), 394)
	# Resize a running window without resetting the camera between scales.
	for scale in [4, 5, 6, 8, 12, 5, 4]:
		cam.update(sim, 1.0 / 60, scale, false)
		var pixels = cam.zoom * scale
		check(
			is_equal_approx(pixels, floorf(scale * 1.25)) and cam.zoom == cam.goal,
			"Crisp close-up at %dx, zoom %.3f" % [scale, cam.zoom]
		)

	sim.start(2, 23)
	sim.next(Sim.LARGE)
	sim.players[0].pos = Vector2(140, 600)
	sim.players[1].pos = Vector2(2400, 600)
	cam.update(sim, 0.1, 4, false)
	var wide = cam.zoom
	sim.kill(sim.players[1])
	for i in 120:
		cam.update(sim, 1.0 / 60, 4, false)
	check(cam.zoom > wide and cam.center.x < 160, "ignore eliminated player")
	sim.players[1].alive = true
	cam.update(sim, 1.0 / 60, 4, false)
	check(cam.zoom < 0.56, "emergency zoom out on respawn")
	var a = load("res://scenes/arena.tscn").instantiate()
	root.add_child(a)
	a.roster.title = false
	a.toggle_device(-2)
	a.toggle_device(-1)
	a.muted = true
	a.set_debug(true)
	click(a, 113, 9)
	check(a.camera_page, "camera tab")
	click(a, 88, 121)
	check(a.sim.map == Sim.LARGE, "large map selector")
	click(a, 88, 88)
	a.update_view(0.1)
	check(not a.camera.dynamic and a.camera.zoom == 0.5, "fixed in menu")
	click(a, 20, 121)
	click(a, 20, 88)
	click(a, 72, 74)
	a.update_view(0.1)
	check(
		a.camera.dynamic and a.sim.map == Sim.MEDIUM and a.camera.tuning["Parallax %"] == 0,
		"medium and parallax controls"
	)
	a.sky.scroll(Vector2(100, 20))
	check(abs(a.sky.layer_offset(0.3).x) > abs(a.sky.layer_offset(0.09).x), "layer separation")
	print("Camera checks: ", failures, " failures")
	quit(failures)


func click(a, x, y):
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(x + 3, y + 3)
	a._input(e)
